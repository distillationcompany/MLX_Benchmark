#!/usr/bin/env python3
"""MLX-VLM Benchmark 1.6 backend.

Writes newline-delimited JSON events to stdout so the SwiftUI application can
display deterministic progress and retain machine-readable results. Standard
suites keep one Python process and one resident model for every queued sample.
"""

from __future__ import annotations

import argparse
import hashlib
import io
import json
import os
import platform
import statistics
import subprocess
import sys
import threading
import time
import traceback
from datetime import datetime, timezone
from importlib.metadata import version
from pathlib import Path
from typing import Any

EMIT_LOCK = threading.Lock()
MODEL_PATTERNS = [
    "*.json",
    "*.safetensors",
    "*.py",
    "*.model",
    "*.tiktoken",
    "*.txt",
    "*.jinja",
]
MODEL_SUFFIXES = {".json", ".safetensors", ".py", ".model", ".tiktoken", ".txt", ".jinja"}


def emit(event_type: str, **values: Any) -> None:
    with EMIT_LOCK:
        print(json.dumps({"type": event_type, **values}, ensure_ascii=False), flush=True)


def status(message: str, progress: float, phase: str, **values: Any) -> None:
    emit("status", message=message, progress=progress, phase=phase, **values)


def format_bytes(value: int | float) -> str:
    amount = float(value)
    for suffix in ("B", "KB", "MB", "GB", "TB"):
        if amount < 1000 or suffix == "TB":
            return f"{amount:.1f} {suffix}" if amount < 10 else f"{amount:.0f} {suffix}"
        amount /= 1000
    return f"{amount:.1f} TB"


class NullWriter(io.TextIOBase):
    def write(self, value: str) -> int:
        return len(value)

    def flush(self) -> None:
        return None


class DownloadTracker:
    def __init__(
        self,
        total_bytes: int,
        progress_start: float = 0.08,
        progress_span: float = 0.42,
    ) -> None:
        self.total_bytes = max(total_bytes, 1)
        self.progress_start = progress_start
        self.progress_span = progress_span
        self.downloaded_bytes = 0
        self.started = time.monotonic()
        self.last_emit = 0.0
        self.lock = threading.Lock()

    def update(self, amount: int | float, force: bool = False) -> None:
        if amount <= 0 and not force:
            return
        with self.lock:
            self.downloaded_bytes = min(
                self.total_bytes,
                self.downloaded_bytes + max(0, int(amount)),
            )
            now = time.monotonic()
            if not force and now - self.last_emit < 0.50:
                return
            self.last_emit = now
            downloaded = self.downloaded_bytes
            ratio = downloaded / self.total_bytes
            elapsed = max(now - self.started, 0.001)
            speed = downloaded / elapsed
        status(
            f"Downloading model: {format_bytes(downloaded)} of {format_bytes(self.total_bytes)}",
            self.progress_start + ratio * self.progress_span,
            "Model download",
            download_progress=ratio,
            downloaded_bytes=downloaded,
            total_bytes=self.total_bytes,
            bytes_per_second=speed,
        )


def snapshot_is_complete(snapshot: Path, repository: Path) -> bool:
    if not (snapshot / "config.json").is_file():
        return False

    tree_path = repository / "trees" / f"{snapshot.name}.json"
    if tree_path.is_file():
        try:
            tree = json.loads(tree_path.read_text(encoding="utf-8"))
            required = [
                name
                for name in tree.get("files", {})
                if Path(name).suffix.lower() in MODEL_SUFFIXES
            ]
            return (
                any(name.endswith(".safetensors") for name in required)
                and all((snapshot / name).is_file() for name in required)
            )
        except (OSError, TypeError, ValueError):
            return False

    index_path = snapshot / "model.safetensors.index.json"
    if index_path.is_file():
        try:
            index = json.loads(index_path.read_text(encoding="utf-8"))
            weight_files = set(index.get("weight_map", {}).values())
            return bool(weight_files) and all(
                (snapshot / name).is_file() for name in weight_files
            )
        except (OSError, TypeError, ValueError):
            return False

    return any(snapshot.glob("*.safetensors"))


def complete_cached_snapshot(model_id: str) -> Path | None:
    hf_home = Path(os.environ.get("HF_HOME", "~/.cache/huggingface")).expanduser()
    repository = hf_home / "hub" / f"models--{model_id.replace('/', '--')}"
    snapshots = repository / "snapshots"
    candidates: list[Path] = []

    main_reference = repository / "refs" / "main"
    if main_reference.is_file():
        revision = main_reference.read_text(encoding="utf-8").strip()
        if revision:
            candidates.append(snapshots / revision)
    if snapshots.is_dir():
        candidates.extend(path for path in snapshots.iterdir() if path.is_dir())

    for candidate in candidates:
        if snapshot_is_complete(candidate, repository):
            return candidate.resolve()
    return None


def ensure_model_available(model_id: str, suite_mode: bool = False) -> str:
    model_ready_progress = 0.12 if suite_mode else 0.50
    model_path = Path(model_id).expanduser()
    if model_path.exists():
        emit("log", message=f"Using local model at {model_path.resolve()}")
        return str(model_path.resolve())

    cached_snapshot = complete_cached_snapshot(model_id)
    if cached_snapshot is not None:
        emit(
            "log",
            message=(
                f"Installed locally at {cached_snapshot}. "
                "No network request or duplicate download is required."
            ),
        )
        status(
            "Model is installed locally. No download required.",
            model_ready_progress,
            "Model loading",
        )
        return str(cached_snapshot)

    from huggingface_hub import snapshot_download
    from tqdm.auto import tqdm

    class ProgressTqdm(tqdm):
        tracker: DownloadTracker | None = None

        def __init__(self, *args: Any, **kwargs: Any) -> None:
            description = str(kwargs.get("desc", "")).lower()
            self._tracks_bytes = (
                kwargs.get("unit") == "B" and "reconstruct" not in description
            )
            kwargs["file"] = NullWriter()
            kwargs["mininterval"] = 0.20
            super().__init__(*args, **kwargs)
            self._reported_n = 0.0
            if self._tracks_bytes and self.tracker is not None:
                if self.n:
                    self.tracker.update(self.n)
                    self._reported_n = float(self.n)

        def update(self, n: float = 1) -> bool | None:
            result = super().update(n)
            if self._tracks_bytes and self.tracker is not None:
                delta = float(self.n) - self._reported_n
                if delta > 0:
                    self.tracker.update(delta)
                    self._reported_n = float(self.n)
            return result

    status(
        "Local model is missing or incomplete. Checking only the remaining files…",
        0.03 if suite_mode else 0.05,
        "Model download",
    )
    ProgressTqdm.tracker = None
    plan = snapshot_download(
        repo_id=model_id,
        allow_patterns=MODEL_PATTERNS,
        dry_run=True,
        tqdm_class=ProgressTqdm,
    )
    download_bytes = sum(item.file_size for item in plan if item.will_download)
    total_model_bytes = sum(item.file_size for item in plan)

    if download_bytes == 0:
        emit(
            "log",
            message=f"Model cache ready ({format_bytes(total_model_bytes)}). No download required.",
        )
        status(
            "Model files are already available locally.",
            model_ready_progress,
            "Model loading",
        )
    else:
        emit(
            "log",
            message=(
                f"Model download required: {format_bytes(download_bytes)} "
                f"of {format_bytes(total_model_bytes)} across "
                f"{sum(item.will_download for item in plan)} files."
            ),
        )
        tracker = DownloadTracker(
            download_bytes,
            progress_start=0.03 if suite_mode else 0.08,
            progress_span=0.08 if suite_mode else 0.42,
        )
        ProgressTqdm.tracker = tracker
        tracker.update(0, force=True)
        snapshot_download(
            repo_id=model_id,
            allow_patterns=MODEL_PATTERNS,
            max_workers=4,
            tqdm_class=ProgressTqdm,
        )
        tracker.update(tracker.total_bytes - tracker.downloaded_bytes, force=True)
        emit("log", message="Model download completed and verified in the local cache.")

    ProgressTqdm.tracker = None
    snapshot = Path(
        snapshot_download(
            repo_id=model_id,
            allow_patterns=MODEL_PATTERNS,
            local_files_only=True,
            tqdm_class=ProgressTqdm,
        )
    )
    repository = snapshot.parent.parent
    if not snapshot_is_complete(snapshot, repository):
        raise RuntimeError("The local model snapshot is incomplete after download.")
    return str(snapshot.resolve())


def mean(items: list[float]) -> float:
    return statistics.fmean(items) if items else 0.0


def coefficient_of_variation(items: list[float]) -> float:
    average = mean(items)
    if len(items) < 2 or average <= 0:
        return 0.0
    return statistics.pstdev(items) / average


def bounded_component(value: float) -> float:
    return min(max(value, 0.0), 250.0)


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def apple_chip_name() -> str:
    try:
        value = subprocess.check_output(
            ["/usr/sbin/sysctl", "-n", "machdep.cpu.brand_string"],
            text=True,
            stderr=subprocess.DEVNULL,
        ).strip()
        if value:
            return value
    except (OSError, subprocess.SubprocessError):
        pass
    return platform.machine()


def build_score(
    args: argparse.Namespace,
    image_path: Path,
    source_path: Path,
    measured_runs: list[dict[str, Any]],
    mlx_version: str,
    mlx_vlm_version: str,
) -> dict[str, Any]:
    prompt_tps = mean([item["prompt_tokens_per_second"] for item in measured_runs])
    generation_values = [
        item["generation_tokens_per_second"] for item in measured_runs
    ]
    generation_tps = mean(generation_values)
    ttft = mean([item["time_to_first_token_seconds"] for item in measured_runs])
    decode_cv = coefficient_of_variation(generation_values)

    # MLX Work Index 1.1 uses a fixed 100-point reference profile and binds the
    # exact original source plus the exact raster presented to the VLM.
    # Individual throughput/latency components are capped at 250 to avoid
    # pathological single-metric results dominating a device leaderboard.
    prefill_component = bounded_component(prompt_tps / 500.0 * 100.0)
    decode_component = bounded_component(generation_tps / 50.0 * 100.0)
    ttft_component = bounded_component((1.0 / max(ttft, 0.001)) * 100.0)
    stability_component = min(max((1.0 - decode_cv / 0.15) * 100.0, 0.0), 100.0)
    total = (
        prefill_component * 0.30
        + decode_component * 0.40
        + ttft_component * 0.20
        + stability_component * 0.10
    )

    image_hash = sha256_file(image_path)
    source_hash = sha256_file(source_path)
    prompt_hash = hashlib.sha256(args.prompt.encode("utf-8")).hexdigest()
    profile = {
        "score_version": "1.1",
        "model_id": args.model,
        "source_kind": args.source_kind,
        "source_sha256": source_hash,
        "preview_sha256": image_hash,
        "prompt_sha256": prompt_hash,
        "runs": args.runs,
        "max_tokens": args.max_tokens,
        "warmup": args.warmup,
        "mlx_version": mlx_version,
        "mlx_vlm_version": mlx_vlm_version,
    }
    profile_id = hashlib.sha256(
        json.dumps(profile, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()[:16]

    return {
        "name": "MLX Work Index",
        "version": "1.1",
        "total": round(total, 2),
        "prefill_component": round(prefill_component, 2),
        "decode_component": round(decode_component, 2),
        "ttft_component": round(ttft_component, 2),
        "stability_component": round(stability_component, 2),
        "decode_coefficient_of_variation": round(decode_cv, 6),
        "profile_id": profile_id,
        "image_sha256": image_hash,
        "prompt_sha256": prompt_hash,
        "leaderboard_eligible": args.runs >= 3 and args.warmup == "true",
        "comparison_note": (
            "Compare devices only when Profile ID matches. Score weights: "
            "30% prefill, 40% decode, 20% TTFT, and 10% run stability. "
            "The exact source and MLX preview are bound to the profile. "
            "The fixed reference profile scores 100."
        ),
    }


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Benchmark an MLX vision-language model.")
    parser.add_argument("--model", required=True)
    input_group = parser.add_mutually_exclusive_group(required=True)
    input_group.add_argument("--image")
    input_group.add_argument("--suite-manifest-json")
    parser.add_argument("--source")
    parser.add_argument("--source-kind", choices=("image", "spreadsheet"), default="image")
    parser.add_argument("--input-label", default="Benchmark input")
    parser.add_argument("--prompt")
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--max-tokens", type=int, default=128)
    parser.add_argument("--warmup", choices=("true", "false"), default="true")
    return parser.parse_args()


def resolve_work_items(args: argparse.Namespace) -> list[dict[str, str]]:
    if args.suite_manifest_json:
        try:
            manifest = json.loads(args.suite_manifest_json)
        except (TypeError, ValueError) as exc:
            raise ValueError(f"Suite manifest is not valid JSON: {exc}") from exc
        if manifest.get("schema_version") != 1:
            raise ValueError("Suite manifest schema_version must be 1.")
        raw_items = manifest.get("items")
        if not isinstance(raw_items, list) or not raw_items:
            raise ValueError("Suite manifest must contain at least one item.")
        items: list[dict[str, str]] = []
        required = ("id", "image", "source", "source_kind", "input_label", "prompt")
        for index, raw in enumerate(raw_items, 1):
            if not isinstance(raw, dict) or any(not raw.get(key) for key in required):
                raise ValueError(f"Suite item {index} is missing a required field.")
            if raw["source_kind"] not in ("image", "spreadsheet"):
                raise ValueError(f"Suite item {index} has an invalid source_kind.")
            items.append({key: str(raw[key]) for key in required})
        return items

    if not args.prompt:
        raise ValueError("--prompt is required for a single input.")
    return [
        {
            "id": "single-input",
            "image": str(args.image),
            "source": str(args.source or args.image),
            "source_kind": args.source_kind,
            "input_label": args.input_label,
            "prompt": args.prompt,
        }
    ]


def validated_paths(item: dict[str, str]) -> tuple[Path, Path]:
    image_path = Path(item["image"]).expanduser().resolve()
    source_path = Path(item["source"]).expanduser().resolve()
    if not image_path.is_file():
        raise FileNotFoundError(f"Image does not exist: {image_path}")
    if not source_path.is_file():
        raise FileNotFoundError(f"Source does not exist: {source_path}")
    return image_path, source_path


def item_progress(local_progress: float, index: int, count: int) -> float:
    if count == 1:
        return 0.58 + local_progress * 0.40
    return 0.16 + ((index - 1 + local_progress) / count) * 0.83


def benchmark_item(
    args: argparse.Namespace,
    item: dict[str, str],
    index: int,
    count: int,
    model: Any,
    processor: Any,
    stream_generate: Any,
    apply_chat_template: Any,
    model_load_seconds: float,
    mlx_version: str,
    mlx_vlm_version: str,
    system_payload: dict[str, Any],
) -> dict[str, Any]:
    image_path, source_path = validated_paths(item)
    item_args = argparse.Namespace(
        model=args.model,
        prompt=item["prompt"],
        source_kind=item["source_kind"],
        runs=args.runs,
        max_tokens=args.max_tokens,
        warmup=args.warmup,
    )

    def item_status(message: str, local: float, phase: str) -> None:
        status(
            message,
            item_progress(local, index, count),
            phase,
            suite_index=index,
            suite_count=count,
        )

    emit(
        "suite_item_start",
        index=index,
        count=count,
        sample_id=item["id"],
        label=item["input_label"],
        source_kind=item["source_kind"],
    )
    item_status("Preparing prompt and visual input…", 0.05, "Input preparation")
    formatted_prompt = apply_chat_template(
        processor,
        model.config,
        item["prompt"],
        num_images=1,
    )

    def generate_once(max_tokens: int) -> dict[str, Any]:
        started = time.perf_counter()
        first_token_at: float | None = None
        parts: list[str] = []
        last = None
        for chunk in stream_generate(
            model,
            processor,
            formatted_prompt,
            image=[str(image_path)],
            max_tokens=max_tokens,
            temperature=0.0,
            skip_special_tokens=True,
            verbose=False,
        ):
            now = time.perf_counter()
            if first_token_at is None and (chunk.text or chunk.token is not None):
                first_token_at = now
            if chunk.text:
                parts.append(chunk.text)
            last = chunk

        finished = time.perf_counter()
        if last is None:
            raise RuntimeError("The model produced no generation result.")
        return {
            "duration_seconds": finished - started,
            "time_to_first_token_seconds": (first_token_at or finished) - started,
            "prompt_tokens": int(last.prompt_tokens),
            "generation_tokens": int(last.generation_tokens),
            "prompt_tokens_per_second": float(last.prompt_tps),
            "generation_tokens_per_second": float(last.generation_tps),
            "peak_memory_gb": float(last.peak_memory),
            "output": "".join(parts).strip(),
        }

    warmup_enabled = args.warmup == "true"
    if warmup_enabled:
        item_status("Running warm-up pass…", 0.18, "Warm-up")
        generate_once(min(8, args.max_tokens))
        emit("log", message="Warm-up pass completed.")

    measured_runs: list[dict[str, Any]] = []
    base = 0.30 if warmup_enabled else 0.18
    span = 0.60 if warmup_enabled else 0.72
    for run_index in range(1, args.runs + 1):
        item_status(
            f"Running measured pass {run_index} of {args.runs}…",
            base + span * ((run_index - 1) / args.runs),
            "Measured inference",
        )
        metrics = generate_once(args.max_tokens)
        measured_runs.append({"index": run_index, **metrics})
        emit(
            "log",
            message=(
                f"Pass {run_index} complete — "
                f"{metrics['prompt_tokens_per_second']:.1f} prefill tok/s, "
                f"{metrics['generation_tokens_per_second']:.1f} decode tok/s, "
                f"{metrics['peak_memory_gb']:.2f} GB peak MLX memory."
            ),
        )

    item_status("Finalizing sample report…", 0.94, "Finalizing")
    score = build_score(
        item_args,
        image_path,
        source_path,
        measured_runs,
        mlx_version,
        mlx_vlm_version,
    )
    emit(
        "log",
        message=(
            f"{score['name']} {score['total']:.2f} · "
            f"Profile ID {score['profile_id']}."
        ),
    )
    return {
        "schema_version": 4,
        "timestamp": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "model_id": args.model,
        "model_load_seconds": model_load_seconds if index == 1 else 0.0,
        "model_load_reused": index > 1,
        "suite_item_index": index if count > 1 else None,
        "suite_item_count": count if count > 1 else None,
        "warmup_enabled": warmup_enabled,
        "requested_runs": args.runs,
        "max_tokens": args.max_tokens,
        "prompt": item["prompt"],
        "image_path": str(image_path),
        "input": {
            "kind": item["source_kind"],
            "label": item["input_label"],
            "source_path": str(source_path),
            "preview_path": str(image_path),
            "source_sha256": sha256_file(source_path),
            "preview_sha256": sha256_file(image_path),
        },
        "system": system_payload,
        "averages": {
            "duration_seconds": mean([run["duration_seconds"] for run in measured_runs]),
            "time_to_first_token_seconds": mean(
                [run["time_to_first_token_seconds"] for run in measured_runs]
            ),
            "prompt_tokens_per_second": mean(
                [run["prompt_tokens_per_second"] for run in measured_runs]
            ),
            "generation_tokens_per_second": mean(
                [run["generation_tokens_per_second"] for run in measured_runs]
            ),
            "peak_memory_gb": max(
                (run["peak_memory_gb"] for run in measured_runs), default=0.0
            ),
        },
        "score": score,
        "runs": measured_runs,
    }


def run() -> int:
    args = parse_args()
    work_items = resolve_work_items(args)
    if not 1 <= args.runs <= 10:
        raise ValueError("Runs must be between 1 and 10.")
    if not 1 <= args.max_tokens <= 2048:
        raise ValueError("Max tokens must be between 1 and 2048.")
    for item in work_items:
        validated_paths(item)

    status("Loading MLX libraries…", 0.03, "Initialization")
    import mlx.core as mx
    from mlx_vlm import load, stream_generate
    from mlx_vlm.prompt_utils import apply_chat_template

    suite_mode = len(work_items) > 1
    model_path = ensure_model_available(args.model, suite_mode=suite_mode)
    status(
        "Loading model weights into unified memory…",
        0.14 if suite_mode else 0.54,
        "Model loading",
    )
    load_started = time.perf_counter()
    model, processor = load(model_path)
    mx.eval(model.parameters())
    model_load_seconds = time.perf_counter() - load_started
    emit(
        "log",
        message=f"Model loaded into unified memory in {model_load_seconds:.2f} seconds.",
    )
    mlx_version = version("mlx")
    mlx_vlm_version = version("mlx-vlm")
    system_payload = {
        "chip": apple_chip_name(),
        "macos": platform.mac_ver()[0],
        "physical_memory_gb": os.sysconf("SC_PHYS_PAGES")
        * os.sysconf("SC_PAGE_SIZE")
        / (1024**3),
        "python": platform.python_version(),
        "mlx_version": mlx_version,
        "mlx_vlm_version": mlx_vlm_version,
    }
    count = len(work_items)
    if count > 1:
        emit(
            "log",
            message=(
                f"Persistent suite worker ready. The model will remain resident "
                f"for all {count} samples."
            ),
        )

    for index, item in enumerate(work_items, 1):
        result = benchmark_item(
            args,
            item,
            index,
            count,
            model,
            processor,
            stream_generate,
            apply_chat_template,
            model_load_seconds,
            mlx_version,
            mlx_vlm_version,
            system_payload,
        )
        emit("result", payload=result, suite_index=index, suite_count=count)
        if index < count:
            mx.clear_cache()
            emit(
                "log",
                message=(
                    "Temporary MLX cache cleared; model weights remain loaded "
                    f"for sample {index + 1}."
                ),
            )

    if count > 1:
        status("Standard Suite complete.", 1.0, "Complete")
        emit(
            "suite_complete",
            sample_count=count,
            model_load_count=1,
            model_reuse_count=count - 1,
        )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(run())
    except KeyboardInterrupt:
        emit("error", message="Benchmark cancelled.")
        raise SystemExit(130)
    except Exception as exc:
        emit("error", message=f"{type(exc).__name__}: {exc}")
        traceback.print_exc(file=sys.stderr)
        raise SystemExit(1)
