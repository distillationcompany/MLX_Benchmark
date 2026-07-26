# Acceptance Record

Acceptance was run on 2026-07-26 on an Apple M2 Max Mac with 32 GB unified
memory and macOS 26.5.2.

## Version 1.5 standard-suite and installation checks

- App version: 1.5, build 6.
- The primary Run Standard Suite / Prepare Engine control is directly below
  the model selection card.
- Default benchmark scope is Standard Suite · 10.
- The primary action reads Run Standard Suite · 10.
- A standard run queues all 5 images and all 5 spreadsheets in fixed order.
- Selecting a sample row only changes the preview and does not narrow the
  standard run.
- Single Sample remains available as an explicit diagnostic scope.
- Overall progress maps all ten samples into one 0–100% queue.
- Live logs identify the current sample and completion count.
- Completed suites show aggregate, image, and spreadsheet scores.
- All ten model interpretations remain individually inspectable.
- Suite JSON contains all ten component results and a deterministic Suite
  Profile ID.
- Main interface exposes 5 entries under Test Images.
- Main interface exposes 5 entries under Test Spreadsheets.
- Default understanding output limit is 256 tokens to preserve all five evidence
  sections.
- App Bundle contains exactly 5 PNG image sources.
- App Bundle contains exactly 5 XLSX spreadsheet sources.
- App Bundle contains exactly 5 deterministic spreadsheet dashboard previews.
- Spreadsheet selection preserves the original XLSX and resolves the matching
  PNG as the actual MLX vision input.
- Standard sample manifest test: passed.
- Custom image selection remains available.
- Runtime storage is independent of the App Bundle location.
- Models are stored under
  `~/Library/Application Support/MLX_Benchmark/model/`.
- The former `MLXVLM Benchmark` Application Support folder is migrated when the
  new folder does not yet exist.
- Absolute Python-environment symlinks are repaired during the legacy-folder
  migration, preserving the prepared engine.
- Bundled samples and backend resolve from App resources after installation in
  `/Applications`.
- DMG includes the App and a `/Applications` drag target.

## Appearance checks

- Top-right appearance menu exposes System, Light, and Dark.
- System is the default and follows the live macOS color-scheme environment.
- Light and Dark apply an app-level override and persist via app storage.
- Primary cards, controls, borders, logs, and result surfaces use adaptive
  foreground/background colors.

## MLX Understanding checks

- Result page shows the exact image raster presented to MLX-VLM.
- Result page identifies whether the original source is an image or XLSX.
- Spreadsheet pipeline is explicitly shown as:
  `Original XLSX → deterministic dashboard raster → MLX-VLM`.
- Model output is displayed verbatim in the result page.
- Evidence headings retain readable line breaks.
- Score component values remain on one line in the minimum supported window.
- Open Original and Reveal MLX Input actions are available.
- Model interpretation is labelled as inspectable evidence, not verified
  ground truth.

## Packaged offline spreadsheet inference

The packaged backend was tested with:

- Source: `01-block-puzzle-ua-30d.xlsx`
- MLX input: `01-block-puzzle-ua-30d-dashboard.png`
- Model: `mlx-community/Qwen2-VL-2B-Instruct-4bit`
- Network mode: offline
- Warm-up: enabled
- Measured passes: 3
- Maximum output tokens: 128

Observed:

- Local model was reused without a network request or duplicate download.
- MLX extracted visible dashboard values including Total Spend, Installs,
  Blended CPI, and D7 ROAS.
- Schema version: 3.
- MLX Work Index version: 1.1.
- Score: 140.59.
- Profile ID: `82bd0cf3bbbfe88c`.
- Leaderboard eligibility: eligible.
- Peak MLX memory: 2.35 GB.

## Complete 10-sample queue smoke test

The production backend was run offline against the complete fixed sample order
with the installed Qwen2-VL 2B model. This compatibility smoke used one measured
pass, an 8-token output limit, and no warm-up so it would validate the queue
without replacing the formal default profile.

- Image inputs returned valid result events: 5/5.
- Spreadsheet dashboard inputs returned valid result events: 5/5.
- Source-kind metadata matched every queued artifact: 10/10.
- Final status: `STANDARD_SUITE_SMOKE_PASS 10/10`.
- The App's formal defaults remain one warm-up, three measured passes, and 256
  output tokens per sample.

## Bundle and regression checks

- Mach-O architecture: arm64.
- Minimum deployment target: macOS 14.0.
- App property list: valid.
- Ad-hoc code signature: valid.
- Bundled uv: 0.11.32, aarch64-apple-darwin.
- Embedded Python backend syntax: passed.
- Exact operating-system version card: passed.
- Application Support model storage and complete-cache detection: passed.
- App Bundle contains no embedded model cache: passed.
- User-facing SwiftUI text: English only.
- Swift unit tests: 5 passed, 0 failed.
- Local DMG build and read-only mount verification: passed.
- App launch directly from the mounted DMG: passed.
- DMG size: approximately 33 MB before models and private engine downloads.

The local acceptance DMG is ad-hoc signed. Public Internet distribution still
requires the configured Developer ID signing and notarization steps documented
in `README.md`; no production signing identity was available for this local
build.

Performance figures are acceptance evidence for this machine and exact profile,
not promised performance on other Apple Silicon systems.
