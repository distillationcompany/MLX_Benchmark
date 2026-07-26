#!/usr/bin/env python3
"""MLX-VLM Benchmark 1.5 backend.

Writes newline-delimited JSON events to stdout so the SwiftUI application can
display deterministic progress and retain a machine-readable result.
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
    def __init__(self, total_bytes: int) -> None:
        self.total_bytes = max(total_bytes, 1)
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
            0.08 + ratio * 0.42,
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


def ensure_model_available(model_id: str) -> str:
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
        status("Model is installed locally. No download required.", 0.50, "Model loading")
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
        0.05,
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
        status("Model files are already available locally.", 0.50, "Model loading")
    else:
        emit(
            "log",
            message=(
                f"Model download required: {format_bytes(download_bytes)} "
                f"of {format_bytes(total_model_bytes)} across "
                f"{sum(item.will_download for item in plan)} files."
            ),
        )
        tracker = DownloadTracker(download_bytes)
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
    parser.add_argument("--image", required=True)
    parser.add_argument("--source")
    parser.add_argument("--source-kind", choices=("image", "spreadsheet"), default="image")
    parser.add_argument("--input-label", default="Benchmark input")
    parser.add_argument("--prompt", required=True)
    parser.add_argument("--runs", type=int, default=3)
    parser.add_argument("--max-tokens", type=int, default=128)
    parser.add_argument("--warmup", choices=("true", "false"), default="true")
    return parser.parse_args()


def run() -> int:
    args = parse_args()
    image_path = Path(args.image).expanduser().resolve()
    source_path = Path(args.source or args.image).expanduser().resolve()
    if not image_path.is_file():
        raise FileNotFoundError(f"Image does not exist: {image_path}")
    if not source_path.is_file():
        raise FileNotFoundError(f"Source does not exist: {source_path}")
    if not 1 <= args.runs <= 10:
        raise ValueError("Runs must be between 1 and 10.")
    if not 1 <= args.max_tokens <= 2048:
        raise ValueError("Max tokens must be between 1 and 2048.")

    status("Loading MLX libraries…", 0.03, "Initialization")
    import mlx
    import mlx.core as mx
    import mlx_vlm
    from mlx_vlm import load, stream_generate
    from mlx_vlm.prompt_utils import apply_chat_template

    model_path = ensure_model_available(args.model)
    status("Loading model weights into unified memory…", 0.54, "Model loading")
    load_started = time.perf_counter()
    model, processor = load(model_path)
    mx.eval(model.parameters())
    model_load_seconds = time.perf_counter() - load_started
    emit(
        "log",
        message=f"Model loaded into unified memory in {model_load_seconds:.2f} seconds.",
    )

    formatted_prompt = apply_chat_template(
        processor,
        model.config,
        args.prompt,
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
        status("Running warm-up pass…", 0.62, "Warm-up")
        generate_once(min(8, args.max_tokens))
        emit("log", message="Warm-up pass completed.")

    measured_runs: list[dict[str, Any]] = []
    for index in range(1, args.runs + 1):
        base = 0.68 if warmup_enabled else 0.62
        span = 0.27 if warmup_enabled else 0.33
        status(
            f"Running measured pass {index} of {args.runs}…",
            base + span * ((index - 1) / args.runs),
            "Measured inference",
        )
        metrics = generate_once(args.max_tokens)
        measured_runs.append({"index": index, **metrics})
        emit(
            "log",
            message=(
                f"Pass {index} complete — "
                f"{metrics['prompt_tokens_per_second']:.1f} prefill tok/s, "
                f"{metrics['generation_tokens_per_second']:.1f} decode tok/s, "
                f"{metrics['peak_memory_gb']:.2f} GB peak MLX memory."
            ),
        )

    status("Finalizing benchmark report…", 0.97, "Finalizing")
    mlx_version = version("mlx")
    mlx_vlm_version = version("mlx-vlm")
    score = build_score(
        args,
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
    result = {
        "schema_version": 3,
        "timestamp": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "model_id": args.model,
        "model_load_seconds": model_load_seconds,
        "warmup_enabled": warmup_enabled,
        "requested_runs": args.runs,
        "max_tokens": args.max_tokens,
        "prompt": args.prompt,
        "image_path": str(image_path),
        "input": {
            "kind": args.source_kind,
            "label": args.input_label,
            "source_path": str(source_path),
            "preview_path": str(image_path),
            "source_sha256": sha256_file(source_path),
            "preview_sha256": sha256_file(image_path),
        },
        "system": {
            "chip": apple_chip_name(),
            "macos": platform.mac_ver()[0],
            "physical_memory_gb": os.sysconf("SC_PHYS_PAGES")
            * os.sysconf("SC_PAGE_SIZE")
            / (1024**3),
            "python": platform.python_version(),
            "mlx_version": mlx_version,
            "mlx_vlm_version": mlx_vlm_version,
        },
        "averages": {
            "duration_seconds": mean([item["duration_seconds"] for item in measured_runs]),
            "time_to_first_token_seconds": mean(
                [item["time_to_first_token_seconds"] for item in measured_runs]
            ),
            "prompt_tokens_per_second": mean(
                [item["prompt_tokens_per_second"] for item in measured_runs]
            ),
            "generation_tokens_per_second": mean(
                [item["generation_tokens_per_second"] for item in measured_runs]
            ),
            "peak_memory_gb": max(
                (item["peak_memory_gb"] for item in measured_runs), default=0.0
            ),
        },
        "score": score,
        "runs": measured_runs,
    }
    emit("result", payload=result)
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
