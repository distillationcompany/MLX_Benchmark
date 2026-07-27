# MLX-VLM Benchmark 1.6

Version 1.6 removes repeated model loading from the fixed Standard Suite.

## Persistent suite worker

- One Python backend process handles all five images and five spreadsheets.
- The selected model loads into unified memory once and remains resident.
- Every sample retains its own warm-up, measured passes, score, interpretation,
  and JSON result.
- Temporary MLX caches are cleared between samples without unloading weights.
- Live events and result JSON prove one load and nine reuses.

## Result schema

- Per-sample backend schema is now version 4.
- Suite summary schema is now version 2.
- Suite Profile IDs distinguish the persistent-model protocol from the former
  multi-process protocol.
- Result filenames include the input label to avoid same-second collisions.

## Compatibility

- Apple Silicon
- macOS 14.0 or later
- 16 GB or more unified memory

## Install

1. Download `MLX-VLM-Benchmark-1.6.dmg`.
2. Open the DMG and drag **MLX-VLM Benchmark** to **Applications**.
3. Launch it from the Applications folder.

This preview is ad-hoc signed and is not Apple-notarized because the project
does not currently have Developer ID credentials. macOS may require explicit
approval under **System Settings > Privacy & Security**. Users who do not want
to approve an unnotarized App should build from source.

## Integrity

```text
File     MLX-VLM-Benchmark-1.6.dmg
Size     34,490,600 bytes
SHA-256  6ad54031b7d8844cc162ea423b16b46c2f38231539e6d7df089f64ec41618f4e
```
