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
