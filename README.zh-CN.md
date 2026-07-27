# MLX-VLM Benchmark

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Tiếng Việt](README.vi.md)

MLX-VLM Benchmark 是一款原生 SwiftUI 应用，用于比较不同 MLX
视觉语言模型在 Apple Silicon Mac 上的本地推理性能。固定测试套件包含
5 张虚构的 IAA 游戏/团队工作截图，以及 5 份虚构的用户获取数据表，
确保每台 Mac 使用相同的 10 个输入进行测试。

第一阶段已经提供原生测试界面、独立的本地 MLX 环境、模型下载与复用、
实时进度、可检查的模型输出、可比较的 Profile ID、JSON 结果，以及可复现的
标准测试套件。

版本 1.6 使用一个持续运行的 Python worker 完成整个 Standard Suite。所选模型
只会加载一次并保留在统一内存中，之后 9 个样本直接复用；直到套件结束才释放。
每个样本仍然拥有各自的预热、正式测量、得分、模型输出和 JSON 结果。

## 下载

[下载目前可用的预构建 App（v1.5，适用于 Apple Silicon Mac）](https://github.com/distillationcompany/MLX_Benchmark/releases/download/v1.5/MLX-VLM-Benchmark-1.5.dmg)

最新源码版本为 **v1.6**。在 v1.6 DMG 发布之前，如需使用下文介绍的模型常驻
Standard Suite，请从源码构建。现有 v1.5 DMG 继续作为上一版预构建预览提供。

打开 DMG，将 **MLX-VLM Benchmark** 拖入 **Applications**，然后从应用程序
文件夹启动。目前的第一阶段预览版使用 ad-hoc 签名，但由于项目暂时没有
Developer ID 凭据，尚未经过 Apple 公证。macOS 可能要求用户前往
**系统设置 > 隐私与安全性**明确批准。若不希望批准未经公证的应用，请从源码
自行构建，或等待后续公证版本。

## 为什么我们要做这个工具

在世界各地，越来越多公司开始要求员工加速写文档，把做事的方法、踩过的坑，
以及多年累积下来的判断，存进公司的服务器、知识库和办公系统。公司给出的理由
通常很合理：在人离开之前保住经验，把个人知识变成组织记忆，再进一步蒸馏成
可以重复使用的工作流、方法论，甚至 Agent Skill。

知识分享本身从来不是问题。真正令人不安的，是知识只向一个方向流动：一个人的
经验可以被复制、整理和无限复用，但创造这些经验的人，却逐渐失去对它的掌控、
语境、认可，以及从自身成长中继续受益的机会。当一个系统记住了所有成果，
却忘记了做出成果的人，我们觉得有些事情已经走偏了。

因此，我们团队开始研究一件事：**从打工人的角度进行反向蒸馏**。我们希望做出
一系列工具，让每个人都可以在合法合规的前提下，把自己拥有或获授权使用的知识，
在自己的设备上进行整理、理解和复用，尽量保留隐私，也保留对工具和数据的控制。
我们的目的不是拿走不属于自己的东西，而是希望在企业学习如何把人蒸馏成方法的
时代，打工人也有能力理解、沉淀并继续发展属于自己的经验。

通过 Agent CLI，人们已经可以把自己获授权使用的飞书/Lark 或其他办公系统内容，
导出到本地工作区。但文件落到电脑之后，并不会自动变成知识库。它们通常只是散落
各处的截图、电子表格、文档、仪表盘和上下文碎片。要让这些离线资料能够被搜索、
连接，甚至变成真正可复用的个人工作流，第一步是先理解它们。MLX-VLM 让使用
Apple Silicon Mac 的人，可以尽量在本地完成这些分析，而不必把每一份敏感文件
都交给远端模型。

于是我们想到一个很朴素的问题：**在开始任何本地蒸馏之前，你桌上这台 Mac，
究竟能不能跑得动你准备依赖的模型？** MLX-VLM Benchmark 就是为了回答这个问题
而生。它使用可复现的输入、可以逐项检查的结果，以及更贴近真实文档与视觉知识
工作的指标，帮助每个人先了解自己手上设备的能力。

这是一个 Benchmark，也是一句很小但认真的宣言：未来的知识工具，不应该只让
机构变得更强大。它也应该让普通人拥有更好的记忆、更大的自主权，以及把自己的
学习和成长继续带向未来的机会。

> **负责任使用边界：**只分析你本人拥有或已获得明确授权使用的文件，并遵守适用
> 法律、雇佣协议、保密义务、隐私、版权及办公系统的访问规则。本项目不鼓励未经
> 授权提取公司资料，也不支持绕过任何权限或安全控制。

## 核心使用流程

### 1. 选择本地模型和固定测试套件

应用会识别已经完整下载的本地模型，并明确显示是否无需再次下载。默认的标准套件
会在每台 Mac 上运行相同的 5 张图片和 5 份电子表格。

![已识别本地 Qwen2-VL 2B 模型并准备运行的 MLX-VLM Benchmark](docs/images/mlx-vlm-benchmark-overview.png)

### 2. 查看完整的 10 样本结果

套件总览会显示综合得分、图片与电子表格分类得分、全部 10 个样本的分数，
以及可复现的 Suite Profile ID。

![完成全部十个样本后的 MLX-VLM Benchmark 标准套件结果](docs/images/mlx-vlm-benchmark-results.png)

### 3. 检查模型究竟理解了什么

每个结果都会把实际提交给 MLX-VLM 的图像，与模型的原始输出放在一起展示。
模型解释只作为可以检查的证据，不会被包装成已经验证的事实。

![测试原图与 MLX-VLM 原始理解结果并排展示](docs/images/mlx-vlm-benchmark-understanding.png)

这些截图来自 2026-07-26 的一次真实 Standard Suite 运行：使用 Apple M2 Max、
32 GB 统一内存及已安装在本地的 Qwen2-VL 2B 4-bit 模型。运行完成了全部
10 个样本和 30 次正式测量，全程没有重新下载模型。图中的性能数据只作为示例；
只有 Profile ID 完全一致时，才适合比较不同设备。

## 系统要求

| 要求 | 最低版本或配置 | 说明 |
| --- | --- | --- |
| Mac | Apple Silicon | 不支持 Intel Mac |
| macOS | macOS 14.0 | 同时也是 Swift Package 的最低部署版本 |
| 内存 | 16 GB 统一内存 | 更大的模型需要更多内存 |
| Xcode | **Xcode 15.0 或更高版本** | Swift tools 5.9 和 macOS 14 SDK 的要求 |
| 网络 | 可访问互联网 | 首次下载开发辅助工具、MLX 环境及缺失模型时需要 |

当前源码已使用 **Xcode 26.6**、Apple Swift 6.3.3 和 macOS 26.5 SDK
完成构建验证。最低版本注明为 Xcode 15.0，是因为 `Package.swift`
使用 Swift tools 5.9，并将目标系统设为 macOS 14。

## 克隆仓库

```sh
git clone https://github.com/distillationcompany/MLX_Benchmark.git
cd MLX_Benchmark
```

无需手动下载模型，也不要把模型提交到 Git。模型和独立 Python 环境会在运行时
创建于仓库以外的位置。

## 使用 Xcode 编译

本项目使用 Swift Package，因此不包含生成的 `.xcodeproj` 文件。
Xcode 可以直接打开 `Package.swift`。

1. 在终端中安装经过 SHA-256 校验的开发辅助工具：

   ```sh
   ./Scripts/bootstrap_dev.sh
   ```

2. 用 Xcode 打开项目：

   ```sh
   open -a Xcode Package.swift
   ```

3. Scheme 选择 `MLXVLMWorkbench`，运行目标选择 **My Mac**。
4. 选择 **Product > Build**，或按 <kbd>⌘B</kbd>。

### 从 Xcode 运行

源码构建会相对于仓库根目录查找 `Vendor/uv`、`Backend/` 和 `samples/`。
第一次运行前，请设置工作目录：

1. 选择 **Product > Scheme > Edit Scheme**。
2. 进入 **Run > Options**。
3. 启用 **Use custom working directory**，并选择克隆后的
   `MLX_Benchmark` 文件夹。
4. 按 <kbd>⌘R</kbd> 运行。

应用打开后，点击 **Prepare Engine**。应用会在以下目录安装独立管理的
Python 3.12 环境和 `mlx-vlm==0.6.3`：

```text
~/Library/Application Support/MLX_Benchmark/
```

这个过程不会修改系统 Python 或 Shell 配置。首次测试会下载所选模型；
之后的运行会复用已完整下载的本地模型快照。

## 运行测试

在 Xcode 中选择 **Product > Test**，或按 <kbd>⌘U</kbd>。对应的命令行
检查如下：

```sh
swift test
xcodebuild \
  -scheme MLXVLMWorkbench \
  -destination 'platform=macOS' \
  test
```

## 构建独立 App

打包脚本会执行 Release 构建，嵌入固定测试样本与 Python 后端，生成图标，
加入经过校验的 `uv` 辅助工具，并为本地测试进行 ad-hoc 签名：

```sh
./Scripts/build_app.sh
./Scripts/verify_bundle.sh
```

生成的 App 位于：

```text
Artifacts/MLX-VLM Benchmark.app
```

`Artifacts/` 已明确配置为不纳入 Git。

## 构建本地 DMG

```sh
./Scripts/build_dmg.sh
./Scripts/verify_dmg.sh
```

生成的磁盘映像位于：

```text
Artifacts/MLX-VLM-Benchmark-1.6.dmg
```

默认构建仅使用适合本地测试的 ad-hoc 签名。通过互联网公开分发时，仍需要
Apple Developer ID Application 证书和 Apple 公证：

```sh
DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
  ./Scripts/build_app.sh

DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
NOTARY_PROFILE="notarytool-keychain-profile" \
  ./Scripts/build_dmg.sh

REQUIRE_NOTARIZATION=1 ./Scripts/verify_dmg.sh
```

## 仓库结构

```text
MLX_Benchmark/
├── AppBundle/                 # 打包 App 使用的 Info.plist 源文件
├── Backend/                   # Python MLX-VLM 测试后端
├── Scripts/                   # 环境准备、构建、打包和验证脚本
├── Sources/MLXVLMWorkbench/   # 原生 SwiftUI 应用源码
├── Tests/                     # Swift 单元测试
├── Tools/                     # 图标及样本生成工具
├── docs/images/               # README 使用的公开截图
├── samples/                   # 固定的虚构测试样本
├── Package.swift              # Swift Package 清单
├── README.md                  # 英文说明
├── README.zh-CN.md            # 简体中文说明
├── README.zh-Hant.md          # 繁体中文说明
├── README.ja.md               # 日文说明
├── README.ko.md               # 韩文说明
└── README.vi.md               # 越南文说明
```

`.gitignore` 会排除以下本地内容或生成产物：

- `.build/`、`DerivedData/`、Xcode 用户状态和 `.DS_Store`
- `Artifacts/`、所有 `.app` bundle 和所有 `.dmg` 文件
- `Vendor/` 中下载的工具和压缩包
- `model/` 及实际的用户模型缓存
- `outputs/`、Python 缓存、虚拟环境、日志和 `node_modules/`

发布前请检查候选文件：

```sh
./Scripts/verify_repository.sh
git status --short --ignored
git ls-files
```

模型权重、Python 环境、测试结果、App bundle 和 DMG 都不应该进入 Git。

## 标准测试与结果

默认的 **Standard Suite · 10** 会依次运行 5 个图片输入和 5 个数据表仪表盘
输入。XLSX 文件保留为原始来源，固定生成的仪表盘 PNG 则是实际提交给视觉模型的
图像。

每个样本会报告模型加载时间、Prefill 吞吐、Decode 吞吐、首 Token 时间、
总测试时间、MLX 峰值内存和 MLX Work Index 1.1。结果页面还会原样保留模型
解释，方便用户检查证据；这些解释不会被当作已经验证的事实。

在 v1.6 中，整个套件只使用一个 Python 进程。第一个结果记录真实的模型加载
时间，第 2–10 个样本则会为常驻权重显示 **Reused**。套件 JSON 使用 schema 2，
并记录 1 次模型加载和 9 次模型复用。由于执行协议会改变 Suite Profile ID，
只有显示相同 Profile ID 的设备结果才应进行比较。

结果和模型均存放在仓库之外：

```text
~/Library/Application Support/MLX_Benchmark/Results/
~/Library/Application Support/MLX_Benchmark/model/
```

第一阶段验收记录见 [ACCEPTANCE.md](ACCEPTANCE.md)，第三方说明见
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 开源许可证

目前尚未选择源代码许可证。在公开仓库正式称为“开源”或允许外部复用之前，
请先加入 `LICENSE` 文件。
