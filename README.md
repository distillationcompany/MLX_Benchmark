# MLX-VLM Benchmark

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Tiếng Việt](README.vi.md)

MLX-VLM Benchmark is a native SwiftUI application for comparing the local
inference performance of MLX vision-language models on Apple Silicon Macs.
The fixed benchmark suite contains five synthetic IAA game/work screenshots and
five synthetic user-acquisition spreadsheets, giving every Mac the same ten
inputs.

Phase 1 provides the native benchmark interface, managed local MLX environment,
model download and reuse, live progress, inspectable model output, comparable
profile IDs, JSON results, and a reproducible standard suite.

Version 1.6 runs the complete Standard Suite through one persistent Python
worker. The selected model is loaded into unified memory once, reused for the
remaining nine samples, and released only after the suite finishes. Each sample
still receives its own warm-up, measured passes, score, output, and JSON result.

## Download

[Download the current prebuilt App (v1.5) for Apple Silicon Mac](https://github.com/distillationcompany/MLX_Benchmark/releases/download/v1.5/MLX-VLM-Benchmark-1.5.dmg)

The latest source is **v1.6**. Until a v1.6 DMG is published, build from source
to use the persistent-model Standard Suite described below. The existing v1.5
DMG remains available as the previous prebuilt preview.

Open the DMG, drag **MLX-VLM Benchmark** to **Applications**, and launch it from
there. This Phase 1 preview is ad-hoc signed but not yet Apple-notarized because
the project does not currently have Developer ID credentials. macOS may require
explicit approval under **System Settings > Privacy & Security**. Users who do
not want to approve an unnotarized App should build from source or wait for a
notarized release.

## Why we built this

Across the world, more companies are asking employees to document faster,
capture every working method, and deposit years of hard-earned experience into
company servers, knowledge bases, and workplace systems. The stated goal is
usually continuity: preserve knowledge before people leave, turn individual
judgment into organizational memory, and eventually distill that memory into
reusable workflows or agent skills.

Knowledge sharing is not the problem. The problem begins when knowledge only
flows in one direction—when a person's experience can be copied, structured,
and reused indefinitely, while the person who created it gradually loses
agency, context, recognition, and the ability to benefit from their own growth.
When a system remembers every result but forgets the human being who produced
it, something important has gone wrong.

Our team therefore started exploring **reverse distillation from the worker's
perspective**. We want to create tools that help people organize, understand,
and reuse the knowledge they lawfully own or are authorized to access—locally,
privately, and on hardware under their own control. The aim is not to take what
belongs to someone else. It is to make sure that, in an age when organizations
are learning how to distill people into reusable methods, working people can
also retain the ability to understand and develop their own experience.

Agent CLIs can already export authorized material from Feishu/Lark and other
workplace systems into a local workspace. But what lands on disk is rarely a
knowledge base. It is a scattered collection of screenshots, spreadsheets,
documents, dashboards, and fragments of context. Before those offline files can
be searched, connected, or turned into useful personal workflows, they need to
be understood. MLX-VLM gives Apple Silicon users a practical way to perform
that analysis locally, without sending every sensitive file to a remote model.

That led to a simple question: **before beginning any local distillation, how
well can the Mac already on your desk run the models you may depend on?**
MLX-VLM Benchmark was built to answer that question with reproducible inputs,
inspectable results, and measurements that reflect real document and visual
knowledge workloads.

This project is a benchmark, but it is also a small statement of intent: the
future of knowledge tools should not only make institutions more powerful. It
should also give individuals better memory, stronger agency, and a fairer
chance to carry their own learning forward.

> **Responsible-use boundary:** only analyze files that you own or have explicit
> authorization to use. Respect applicable law, employment agreements,
> confidentiality, privacy, copyright, and workplace access controls. This
> project does not encourage unauthorized extraction of company information or
> the bypassing of security controls.

## Core workflow

### 1. Select a local model and fixed test suite

The App detects complete local model snapshots and clearly marks when no
download is required. The default Standard Suite runs the same five images and
five spreadsheets on every Mac.

![MLX-VLM Benchmark with a local Qwen2-VL 2B model ready to run](docs/images/mlx-vlm-benchmark-overview.png)

### 2. Compare the complete 10-sample result

The suite summary reports an aggregate score, separate image and spreadsheet
scores, all ten sample scores, and a deterministic Suite Profile ID.

![Completed MLX-VLM Benchmark standard suite with all ten samples](docs/images/mlx-vlm-benchmark-results.png)

### 3. Inspect what the model actually understood

Every result keeps the exact raster presented to MLX-VLM beside the model's
verbatim output. Model interpretation remains inspectable evidence rather than
being presented as verified ground truth.

![Exact benchmark image and the verbatim MLX-VLM interpretation](docs/images/mlx-vlm-benchmark-understanding.png)

These screenshots were captured from a real Standard Suite run on 2026-07-26
using the locally installed Qwen2-VL 2B 4-bit model on an Apple M2 Max with
32 GB unified memory. The run completed all 10 samples and 30 measured passes
without downloading the model. Performance figures are illustrative; compare
devices only when the displayed Profile ID matches.

## System requirements

| Requirement | Minimum | Notes |
| --- | --- | --- |
| Mac | Apple Silicon | Intel Macs are not supported |
| macOS | macOS 14.0 | Also set as the package deployment target |
| Memory | 16 GB unified memory | Larger models require more memory |
| Xcode | **Xcode 15.0 or later** | Required by Swift tools 5.9 and the macOS 14 SDK |
| Network | Internet access | Required for the development helper, engine, and missing models |

The current source has been build-tested with **Xcode 26.6**, Apple Swift
6.3.3, and the macOS 26.5 SDK. Xcode 15.0 is the declared minimum because
`Package.swift` uses Swift tools 5.9 and targets macOS 14.

## Clone the repository

```sh
git clone https://github.com/distillationcompany/MLX_Benchmark.git
cd MLX_Benchmark
```

Do not download or commit any model manually. Models and the private Python
environment are created outside the repository at runtime.

## Build with Xcode

This project is a Swift Package, so there is no generated `.xcodeproj` file.
Xcode opens `Package.swift` directly.

1. In Terminal, install the checksum-verified development helper:

   ```sh
   ./Scripts/bootstrap_dev.sh
   ```

2. Open the package in Xcode:

   ```sh
   open -a Xcode Package.swift
   ```

3. Select the `MLXVLMWorkbench` scheme and **My Mac** as the run destination.
4. Choose **Product > Build**, or press <kbd>⌘B</kbd>.

### Run from Xcode

The source build looks for `Vendor/uv`, `Backend/`, and `samples/` relative to
the repository root. Set the working directory once before running:

1. Choose **Product > Scheme > Edit Scheme**.
2. Select **Run > Options**.
3. Enable **Use custom working directory** and choose the cloned
   `MLX_Benchmark` folder.
4. Press <kbd>⌘R</kbd>.

When the app opens, click **Prepare Engine**. The app installs a private managed
Python 3.12 environment and `mlx-vlm==0.6.3` under:

```text
~/Library/Application Support/MLX_Benchmark/
```

It does not modify the system Python or shell profile. The first benchmark run
downloads the selected model; later runs reuse a complete local snapshot.

## Run the tests

In Xcode, choose **Product > Test** or press <kbd>⌘U</kbd>. The equivalent
command-line checks are:

```sh
swift test
xcodebuild \
  -scheme MLXVLMWorkbench \
  -destination 'platform=macOS' \
  test
```

## Build a standalone App

The packaging script performs a release build, embeds the fixed samples and
Python backend, generates the icon, includes the verified `uv` helper, and
ad-hoc signs the local App:

```sh
./Scripts/build_app.sh
./Scripts/verify_bundle.sh
```

The generated bundle is:

```text
Artifacts/MLX-VLM Benchmark.app
```

`Artifacts/` is intentionally ignored by Git.

## Build a local DMG

```sh
./Scripts/build_dmg.sh
./Scripts/verify_dmg.sh
```

The generated image is:

```text
Artifacts/MLX-VLM-Benchmark-1.6.dmg
```

The default build is ad-hoc signed for local testing only. Public Internet
distribution requires an Apple Developer ID Application certificate and Apple
notarization:

```sh
DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
  ./Scripts/build_app.sh

DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
NOTARY_PROFILE="notarytool-keychain-profile" \
  ./Scripts/build_dmg.sh

REQUIRE_NOTARIZATION=1 ./Scripts/verify_dmg.sh
```

## Repository layout

```text
MLX_Benchmark/
├── AppBundle/                 # Source Info.plist for the packaged App
├── Backend/                   # Python MLX-VLM benchmark backend
├── Scripts/                   # Bootstrap, build, packaging, and verification
├── Sources/MLXVLMWorkbench/   # Native SwiftUI application
├── Tests/                     # Swift unit tests
├── Tools/                     # Icon and sample-generation tools
├── docs/images/               # Public README screenshots
├── samples/                   # Fixed synthetic benchmark suite
├── Package.swift              # Swift Package manifest
├── README.md                  # English documentation
├── README.zh-CN.md            # Simplified Chinese documentation
├── README.zh-Hant.md          # Traditional Chinese documentation
├── README.ja.md               # Japanese documentation
├── README.ko.md               # Korean documentation
└── README.vi.md               # Vietnamese documentation
```

The following local or generated content is excluded by `.gitignore`:

- `.build/`, `DerivedData/`, Xcode user state, and `.DS_Store`
- `Artifacts/`, all `.app` bundles, and all `.dmg` images
- `Vendor/` downloads and archives
- `model/` and the actual per-user model cache
- `outputs/`, Python caches, virtual environments, logs, and `node_modules/`

Before publishing, verify the candidate file list:

```sh
./Scripts/verify_repository.sh
git status --short --ignored
git ls-files
```

No model weights, Python environment, benchmark results, App bundle, or DMG
should be tracked.

## Standard benchmark and results

The default **Standard Suite · 10** runs five image inputs followed by five
spreadsheet dashboard inputs. Spreadsheet files remain the source artifacts,
while deterministic dashboard PNGs are the exact rasters presented to the
vision model.

Each sample reports model load time, prefill throughput, decode throughput, time
to first token, total measured time, MLX peak memory, and MLX Work Index 1.1.
The result view also preserves the model's verbatim interpretation as
inspectable evidence; it is not treated as verified ground truth.

In v1.6, the complete suite runs in one Python process. The first result records
the actual model load time, while samples 2–10 report **Reused** for the
resident weights. The suite JSON uses schema 2 and records one model load plus
nine model reuses. Because this execution protocol changes the Suite Profile
ID, compare devices only when their displayed Profile IDs match.

Results and models are stored outside the repository:

```text
~/Library/Application Support/MLX_Benchmark/Results/
~/Library/Application Support/MLX_Benchmark/model/
```

See [ACCEPTANCE.md](ACCEPTANCE.md) for the Phase 1 acceptance record and
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for third-party notices.

## License

A source-code license has not been selected yet. Add a `LICENSE` file before
calling the public repository open source or accepting external reuse.
