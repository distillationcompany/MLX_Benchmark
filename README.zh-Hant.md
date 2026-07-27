# MLX-VLM Benchmark

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Tiếng Việt](README.vi.md)

MLX-VLM Benchmark 是一款原生 SwiftUI 應用程式，用於比較不同 MLX
視覺語言模型在 Apple Silicon Mac 上的本地推理效能。固定測試套件包含
5 張虛構的 IAA 遊戲／團隊工作截圖，以及 5 份虛構的用戶獲取數據表，
確保每台 Mac 都使用相同的 10 個輸入進行測試。

第一階段已提供原生測試介面、獨立的本地 MLX 環境、模型下載與重用、
即時進度、可檢查的模型輸出、可比較的 Profile ID、JSON 結果，以及可重現的
標準測試套件。

版本 1.6 使用一個持續運行的 Python worker 完成整個 Standard Suite。所選模型
只會載入一次並保留在統一記憶體中，其後 9 個樣本直接重用；直至套件完成後才
釋放。每個樣本仍然擁有各自的預熱、正式測量、評分、模型輸出和 JSON 結果。

## 下載

[下載目前可用的預先構建 App（v1.5，適用於 Apple Silicon Mac）](https://github.com/distillationcompany/MLX_Benchmark/releases/download/v1.5/MLX-VLM-Benchmark-1.5.dmg)

最新原始碼版本為 **v1.6**。在 v1.6 DMG 發佈之前，如需使用下文介紹的模型常駐
Standard Suite，請從原始碼構建。現有 v1.5 DMG 會繼續作為上一版預先構建
預覽提供。

開啟 DMG，將 **MLX-VLM Benchmark** 拖入 **Applications**，然後從應用程式
資料夾啟動。目前的第一階段預覽版使用 ad-hoc 簽署，但由於專案暫時沒有
Developer ID 憑據，尚未經過 Apple 公證。macOS 可能要求用戶前往
**系統設定 > 私隱與安全性**明確批准。若不希望批准未經公證的應用程式，
請從原始碼自行構建，或等待後續公證版本。

## 為甚麼我們要做這個工具

在世界各地，愈來愈多公司要求員工加快撰寫文件，把做事的方法、踩過的坑，
以及多年累積下來的判斷，存入公司的伺服器、知識庫和辦公系統。公司提出的理由
通常很合理：在人離開之前保留經驗，把個人知識變成組織記憶，再進一步蒸餾成
可以重複使用的工作流程、方法論，甚至 Agent Skill。

知識分享本身從來不是問題。真正令人不安的，是知識只向一個方向流動：一個人的
經驗可以被複製、整理和無限重用，但創造這些經驗的人，卻逐漸失去對它的掌控、
語境、認可，以及從自身成長中繼續受益的機會。當一個系統記住了所有成果，
卻忘記了做出成果的人，我們覺得有些事情已經走偏了。

因此，我們團隊開始研究一件事：**從打工人的角度進行反向蒸餾**。我們希望製作
一系列工具，讓每個人都可以在合法合規的前提下，把自己擁有或獲授權使用的知識，
在自己的裝置上整理、理解和重用，盡量保留私隱，也保留對工具和數據的控制。
我們的目的不是拿走不屬於自己的東西，而是希望在企業學習如何把人蒸餾成方法的
時代，打工人也有能力理解、沉澱並繼續發展屬於自己的經驗。

透過 Agent CLI，人們已經可以把自己獲授權使用的飛書／Lark 或其他辦公系統內容，
匯出到本地工作區。但檔案落到電腦之後，並不會自動變成知識庫。它們通常只是散落
各處的截圖、試算表、文件、儀表板和上下文碎片。要讓這些離線資料能夠被搜尋、
連結，甚至變成真正可重用的個人工作流程，第一步是先理解它們。MLX-VLM 讓使用
Apple Silicon Mac 的人，可以盡量在本地完成這些分析，而毋須把每一份敏感檔案
都交給遠端模型。

於是我們想到一個很樸素的問題：**在開始任何本地蒸餾之前，你桌上這台 Mac，
究竟能不能跑得動你準備依賴的模型？** MLX-VLM Benchmark 就是為了回答這個問題
而誕生。它使用可重現的輸入、可以逐項檢查的結果，以及更貼近真實文件與視覺知識
工作的指標，幫助每個人先了解自己手上裝置的能力。

這是一個 Benchmark，也是一句很小但認真的宣言：未來的知識工具，不應該只讓
機構變得更強大。它也應該讓普通人擁有更好的記憶、更大的自主權，以及把自己的
學習和成長繼續帶往未來的機會。

> **負責任使用界線：**只分析你本人擁有或已獲得明確授權使用的檔案，並遵守適用
> 法律、僱傭協議、保密義務、私隱、版權及辦公系統的存取規則。本專案不鼓勵未經
> 授權提取公司資料，也不支援繞過任何權限或安全控制。

## 核心使用流程

### 1. 選擇本地模型和固定測試套件

應用程式會識別已經完整下載的本地模型，並清楚顯示是否毋須再次下載。預設的標準
套件會在每台 Mac 上運行相同的 5 張圖片和 5 份試算表。

![已識別本地 Qwen2-VL 2B 模型並準備運行的 MLX-VLM Benchmark](docs/images/mlx-vlm-benchmark-overview.png)

### 2. 查看完整的 10 樣本結果

套件總覽會顯示綜合分數、圖片與試算表分類分數、全部 10 個樣本的分數，
以及可重現的 Suite Profile ID。

![完成全部十個樣本後的 MLX-VLM Benchmark 標準套件結果](docs/images/mlx-vlm-benchmark-results.png)

### 3. 檢查模型究竟理解了甚麼

每個結果都會把實際提交給 MLX-VLM 的圖像，與模型的原始輸出放在一起展示。
模型解讀只作為可以檢查的證據，不會被包裝成已經驗證的事實。

![測試原圖與 MLX-VLM 原始理解結果並排展示](docs/images/mlx-vlm-benchmark-understanding.png)

這些截圖來自 2026-07-26 的一次真實 Standard Suite 運行：使用 Apple M2 Max、
32 GB 統一記憶體及已安裝在本地的 Qwen2-VL 2B 4-bit 模型。運行完成了全部
10 個樣本和 30 次正式測量，全程沒有重新下載模型。圖中的效能數據只作示例；
只有 Profile ID 完全一致時，才適合比較不同裝置。

## 系統要求

| 要求 | 最低版本或配置 | 說明 |
| --- | --- | --- |
| Mac | Apple Silicon | 不支援 Intel Mac |
| macOS | macOS 14.0 | 同時也是 Swift Package 的最低部署版本 |
| 記憶體 | 16 GB 統一記憶體 | 較大的模型需要更多記憶體 |
| Xcode | **Xcode 15.0 或以上版本** | Swift tools 5.9 和 macOS 14 SDK 的要求 |
| 網絡 | 可連接互聯網 | 首次下載開發輔助工具、MLX 環境及缺少的模型時需要 |

目前原始碼已使用 **Xcode 26.6**、Apple Swift 6.3.3 和 macOS 26.5 SDK
完成構建驗證。最低版本列為 Xcode 15.0，是因為 `Package.swift`
使用 Swift tools 5.9，並將目標系統設為 macOS 14。

## 複製儲存庫

```sh
git clone https://github.com/distillationcompany/MLX_Benchmark.git
cd MLX_Benchmark
```

毋須手動下載模型，也不要把模型提交到 Git。模型和獨立 Python 環境會在運行時
建立於儲存庫以外的位置。

## 使用 Xcode 編譯

本專案使用 Swift Package，因此不包含產生的 `.xcodeproj` 檔案。
Xcode 可以直接開啟 `Package.swift`。

1. 在終端機中安裝經 SHA-256 校驗的開發輔助工具：

   ```sh
   ./Scripts/bootstrap_dev.sh
   ```

2. 使用 Xcode 開啟專案：

   ```sh
   open -a Xcode Package.swift
   ```

3. Scheme 選擇 `MLXVLMWorkbench`，運行目標選擇 **My Mac**。
4. 選擇 **Product > Build**，或按 <kbd>⌘B</kbd>。

### 從 Xcode 運行

原始碼構建會相對於儲存庫根目錄尋找 `Vendor/uv`、`Backend/` 和 `samples/`。
第一次運行前，請設定工作目錄：

1. 選擇 **Product > Scheme > Edit Scheme**。
2. 進入 **Run > Options**。
3. 啟用 **Use custom working directory**，並選擇複製後的
   `MLX_Benchmark` 資料夾。
4. 按 <kbd>⌘R</kbd> 運行。

應用程式開啟後，按一下 **Prepare Engine**。應用程式會在以下目錄安裝獨立管理的
Python 3.12 環境和 `mlx-vlm==0.6.3`：

```text
~/Library/Application Support/MLX_Benchmark/
```

這個過程不會修改系統 Python 或 Shell 設定。首次測試會下載所選模型；
之後的運行會重用已完整下載的本地模型快照。

## 運行測試

在 Xcode 中選擇 **Product > Test**，或按 <kbd>⌘U</kbd>。對應的命令列
檢查如下：

```sh
swift test
xcodebuild \
  -scheme MLXVLMWorkbench \
  -destination 'platform=macOS' \
  test
```

## 構建獨立 App

打包腳本會執行 Release 構建，嵌入固定測試樣本與 Python 後端，產生圖示，
加入經過校驗的 `uv` 輔助工具，並為本地測試進行 ad-hoc 簽署：

```sh
./Scripts/build_app.sh
./Scripts/verify_bundle.sh
```

產生的 App 位於：

```text
Artifacts/MLX-VLM Benchmark.app
```

`Artifacts/` 已明確設定為不納入 Git。

## 構建本地 DMG

```sh
./Scripts/build_dmg.sh
./Scripts/verify_dmg.sh
```

產生的磁碟映像位於：

```text
Artifacts/MLX-VLM-Benchmark-1.6.dmg
```

預設構建只使用適合本地測試的 ad-hoc 簽署。透過互聯網公開發佈時，仍需要
Apple Developer ID Application 憑證和 Apple 公證：

```sh
DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
  ./Scripts/build_app.sh

DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
NOTARY_PROFILE="notarytool-keychain-profile" \
  ./Scripts/build_dmg.sh

REQUIRE_NOTARIZATION=1 ./Scripts/verify_dmg.sh
```

## 儲存庫結構

```text
MLX_Benchmark/
├── AppBundle/                 # 打包 App 使用的 Info.plist 原始檔
├── Backend/                   # Python MLX-VLM 測試後端
├── Scripts/                   # 環境準備、構建、打包和驗證腳本
├── Sources/MLXVLMWorkbench/   # 原生 SwiftUI 應用程式原始碼
├── Tests/                     # Swift 單元測試
├── Tools/                     # 圖示及樣本產生工具
├── docs/images/               # README 使用的公開截圖
├── samples/                   # 固定的虛構測試樣本
├── Package.swift              # Swift Package 清單
├── README.md                  # 英文說明
├── README.zh-CN.md            # 簡體中文說明
├── README.zh-Hant.md          # 繁體中文說明
├── README.ja.md               # 日文說明
├── README.ko.md               # 韓文說明
└── README.vi.md               # 越南文說明
```

`.gitignore` 會排除以下本地內容或產生的成品：

- `.build/`、`DerivedData/`、Xcode 用戶狀態和 `.DS_Store`
- `Artifacts/`、所有 `.app` bundle 和所有 `.dmg` 檔案
- `Vendor/` 中下載的工具和壓縮檔
- `model/` 及實際的用戶模型快取
- `outputs/`、Python 快取、虛擬環境、日誌和 `node_modules/`

公開發佈前請檢查候選檔案：

```sh
./Scripts/verify_repository.sh
git status --short --ignored
git ls-files
```

模型權重、Python 環境、測試結果、App bundle 和 DMG 都不應該進入 Git。

## 標準測試與結果

預設的 **Standard Suite · 10** 會依次運行 5 個圖片輸入和 5 個試算表儀表板
輸入。XLSX 檔案保留為原始來源，固定產生的儀表板 PNG 則是實際提交給視覺模型的
圖像。

每個樣本會報告模型載入時間、Prefill 吞吐、Decode 吞吐、首個 Token 時間、
總測試時間、MLX 峰值記憶體和 MLX Work Index 1.1。結果頁面亦會原樣保留模型
解讀，方便用戶檢查證據；這些解讀不會被視為已經驗證的事實。

在 v1.6 中，整個套件只使用一個 Python 程序。第一個結果記錄真實的模型載入
時間，第 2–10 個樣本則會為常駐權重顯示 **Reused**。套件 JSON 使用 schema 2，
並記錄 1 次模型載入和 9 次模型重用。由於執行協議會改變 Suite Profile ID，
只有顯示相同 Profile ID 的裝置結果才應互相比較。

結果和模型均存放在儲存庫之外：

```text
~/Library/Application Support/MLX_Benchmark/Results/
~/Library/Application Support/MLX_Benchmark/model/
```

第一階段驗收記錄請參閱 [ACCEPTANCE.md](ACCEPTANCE.md)，第三方說明請參閱
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 開放原始碼授權

目前尚未選擇原始碼授權。在公開儲存庫正式稱為「開放原始碼」或允許外部重用之前，
請先加入 `LICENSE` 檔案。
