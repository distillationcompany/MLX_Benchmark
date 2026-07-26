# MLX-VLM Benchmark 1.5 — Phase 1 Preview

MLX-VLM Benchmark is a native SwiftUI performance lab for comparing local
MLX vision-language models on Apple Silicon Macs.

## Highlights

- Fixed Standard Suite with 5 synthetic images and 5 synthetic spreadsheets
- Managed private Python 3.12 and MLX-VLM 0.6.3 environment
- Local model detection, resumable downloads, and complete-cache reuse
- Live warm-up, inference, sample, and overall suite progress
- MLX Work Index 1.1, comparable Profile IDs, and JSON results
- Inspectable source-to-raster path and verbatim model understanding
- English, Simplified Chinese, Traditional Chinese, Japanese, Korean, and
  Vietnamese documentation

## Requirements

- Apple Silicon Mac
- macOS 14.0 or later
- 16 GB unified memory or more
- Internet access for first-time engine setup and missing models

## Install

1. Download `MLX-VLM-Benchmark-1.5.dmg`.
2. Open the DMG.
3. Drag **MLX-VLM Benchmark** to **Applications**.
4. Launch the App and select **Prepare Engine**.

## Signing status

This Phase 1 preview is ad-hoc signed and is **not Apple-notarized** because
Developer ID credentials are not currently available. macOS may require
explicit approval under **System Settings > Privacy & Security**. Users who do
not want to approve an unnotarized App should build from source or wait for a
future notarized release.

## Integrity

```text
SHA-256  e62b7a59a64702a1f53508f2225bacaaeead91e2c20357414611d7e0652d01df
File     MLX-VLM-Benchmark-1.5.dmg
Size     34,495,028 bytes
```
