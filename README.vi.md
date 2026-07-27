# MLX-VLM Benchmark

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Tiếng Việt](README.vi.md)

MLX-VLM Benchmark là ứng dụng SwiftUI thuần macOS dùng để so sánh hiệu năng
suy luận cục bộ của các mô hình ngôn ngữ-thị giác MLX trên máy Mac Apple Silicon.
Bộ benchmark cố định gồm 5 ảnh chụp màn hình trò chơi／công việc IAA giả lập và
5 bảng tính user acquisition giả lập, nhờ đó mọi máy Mac đều chạy cùng 10 đầu vào.

Giai đoạn 1 cung cấp giao diện benchmark thuần macOS, môi trường MLX cục bộ được
quản lý riêng, tải xuống và tái sử dụng mô hình, tiến độ theo thời gian thực,
đầu ra mô hình có thể kiểm tra, Profile ID có thể so sánh, kết quả JSON và bộ
kiểm thử chuẩn có thể tái lập.

Phiên bản 1.6 chạy toàn bộ Standard Suite bằng một Python worker hoạt động liên
tục. Mô hình được chọn chỉ được nạp một lần vào bộ nhớ hợp nhất, được tái sử dụng
cho 9 mẫu còn lại và chỉ được giải phóng sau khi bộ kiểm thử hoàn tất. Mỗi mẫu
vẫn có lượt làm nóng, lượt đo, điểm số, đầu ra mô hình và kết quả JSON riêng.

## Tải xuống

[Tải App dựng sẵn hiện có (v1.5 cho Mac Apple Silicon)](https://github.com/distillationcompany/MLX_Benchmark/releases/download/v1.5/MLX-VLM-Benchmark-1.5.dmg)

Mã nguồn mới nhất là **v1.6**. Cho đến khi DMG v1.6 được phát hành, hãy build từ
mã nguồn để sử dụng Standard Suite với mô hình thường trú được mô tả bên dưới.
DMG v1.5 hiện tại vẫn được cung cấp như bản xem trước dựng sẵn trước đó.

Mở DMG, kéo **MLX-VLM Benchmark** vào **Applications**, sau đó khởi chạy từ thư
mục ứng dụng. Bản xem trước Giai đoạn 1 này được ký ad-hoc nhưng chưa được Apple
công chứng vì dự án hiện chưa có thông tin xác thực Developer ID. macOS có thể
yêu cầu phê duyệt rõ ràng trong **Cài đặt hệ thống > Quyền riêng tư & Bảo mật**.
Nếu không muốn phê duyệt một App chưa được công chứng, hãy build từ mã nguồn hoặc
chờ bản phát hành đã được công chứng.

## Vì sao chúng tôi xây dựng công cụ này

Trên khắp thế giới, ngày càng nhiều công ty yêu cầu nhân viên viết tài liệu nhanh
hơn, ghi lại mọi cách làm việc, những bài học sau sai sót và kinh nghiệm được tích
lũy qua nhiều năm vào máy chủ, kho tri thức và hệ thống văn phòng của công ty.
Lý do thường được đưa ra là để duy trì tính liên tục: giữ lại tri thức trước khi
con người rời đi, biến phán đoán cá nhân thành ký ức của tổ chức, rồi cuối cùng
chưng cất ký ức đó thành quy trình hoặc Agent Skill có thể tái sử dụng.

Chia sẻ tri thức không phải là vấn đề. Vấn đề bắt đầu khi tri thức chỉ chảy theo
một chiều: kinh nghiệm của một người có thể được sao chép, cấu trúc hóa và tái sử
dụng vô thời hạn, trong khi chính người tạo ra kinh nghiệm ấy dần mất đi quyền
chủ động, bối cảnh, sự ghi nhận và khả năng tiếp tục hưởng lợi từ sự trưởng thành
của mình. Khi một hệ thống nhớ mọi thành quả nhưng quên mất con người đã tạo ra
chúng, một điều quan trọng đã đi sai hướng.

Vì vậy, nhóm chúng tôi bắt đầu nghiên cứu **chưng cất ngược từ góc nhìn của người
lao động**. Chúng tôi muốn tạo ra các công cụ giúp mỗi người sắp xếp, hiểu và tái
sử dụng tri thức mà họ sở hữu hợp pháp hoặc được phép truy cập—một cách cục bộ,
riêng tư và trên phần cứng do chính họ kiểm soát. Mục tiêu không phải là lấy đi
thứ thuộc về người khác. Mục tiêu là bảo đảm rằng, trong thời đại các tổ chức học
cách chưng cất con người thành phương pháp có thể tái sử dụng, người lao động
cũng giữ được khả năng hiểu và phát triển kinh nghiệm của chính mình.

Agent CLI đã có thể xuất tài liệu được cấp quyền từ Feishu／Lark và các hệ thống
văn phòng khác vào không gian làm việc cục bộ. Nhưng những gì nằm trên ổ đĩa
hiếm khi đã là một kho tri thức. Chúng thường chỉ là tập hợp rời rạc của ảnh chụp
màn hình, bảng tính, tài liệu, dashboard và các mảnh bối cảnh. Trước khi có thể
tìm kiếm, kết nối hoặc biến những tệp ngoại tuyến này thành quy trình cá nhân hữu
ích, chúng ta cần hiểu chúng. MLX-VLM mang đến cho người dùng Apple Silicon một
cách thực tế để thực hiện phân tích ấy tại máy, thay vì gửi mọi tệp nhạy cảm đến
một mô hình từ xa.

Từ đó xuất hiện một câu hỏi rất đơn giản: **trước khi bắt đầu bất kỳ quá trình
chưng cất cục bộ nào, chiếc Mac trên bàn của bạn chạy được những mô hình mà bạn
sắp phụ thuộc vào tốt đến đâu?** MLX-VLM Benchmark được xây dựng để trả lời câu
hỏi đó bằng đầu vào có thể tái lập, kết quả có thể kiểm tra và phép đo gần với
khối lượng công việc tài liệu và tri thức thị giác trong thực tế.

Dự án này là một benchmark, nhưng cũng là một tuyên bố nhỏ về định hướng: công
cụ tri thức trong tương lai không nên chỉ làm cho các tổ chức mạnh hơn. Chúng
cũng nên trao cho mỗi cá nhân trí nhớ tốt hơn, quyền chủ động lớn hơn và cơ hội
công bằng hơn để mang những điều mình đã học đi tiếp.

> **Giới hạn sử dụng có trách nhiệm:** chỉ phân tích những tệp bạn sở hữu hoặc đã
> được cho phép sử dụng một cách rõ ràng. Hãy tuân thủ pháp luật, hợp đồng lao
> động, nghĩa vụ bảo mật, quyền riêng tư, bản quyền và cơ chế kiểm soát truy cập
> tại nơi làm việc. Dự án này không khuyến khích việc lấy dữ liệu công ty khi
> chưa được phép hoặc vượt qua các biện pháp bảo mật.

## Quy trình cốt lõi

### 1. Chọn mô hình cục bộ và bộ kiểm thử cố định

Ứng dụng phát hiện các snapshot mô hình cục bộ hoàn chỉnh và hiển thị rõ khi
không cần tải lại. Standard Suite mặc định chạy cùng 5 ảnh và 5 bảng tính trên
mọi máy Mac.

![MLX-VLM Benchmark đã nhận diện mô hình Qwen2-VL 2B cục bộ và sẵn sàng chạy](docs/images/mlx-vlm-benchmark-overview.png)

### 2. So sánh kết quả đầy đủ của 10 mẫu

Phần tổng quan hiển thị điểm tổng hợp, điểm riêng cho ảnh và bảng tính, điểm của
cả 10 mẫu và Suite Profile ID có tính xác định.

![Standard Suite của MLX-VLM Benchmark đã hoàn thành cả mười mẫu](docs/images/mlx-vlm-benchmark-results.png)

### 3. Kiểm tra mô hình thực sự đã hiểu gì

Mỗi kết quả đặt hình raster chính xác được gửi đến MLX-VLM cạnh nguyên văn đầu ra
của mô hình. Phần diễn giải được giữ như bằng chứng có thể kiểm tra, không được
trình bày như sự thật đã xác minh.

![Ảnh benchmark chính xác và phần diễn giải nguyên văn của MLX-VLM](docs/images/mlx-vlm-benchmark-understanding.png)

Các ảnh chụp này đến từ một lần chạy Standard Suite thực tế vào ngày 2026-07-26
trên Apple M2 Max với 32 GB bộ nhớ hợp nhất và mô hình Qwen2-VL 2B 4-bit đã cài
cục bộ. Lần chạy hoàn thành đủ 10 mẫu và 30 lượt đo mà không tải lại mô hình.
Các số liệu hiệu năng chỉ mang tính minh họa; chỉ so sánh thiết bị khi Profile ID
được hiển thị hoàn toàn trùng khớp.

## Yêu cầu hệ thống

| Yêu cầu | Tối thiểu | Ghi chú |
| --- | --- | --- |
| Mac | Apple Silicon | Không hỗ trợ Mac Intel |
| macOS | macOS 14.0 | Đồng thời là mục tiêu triển khai tối thiểu của package |
| Bộ nhớ | 16 GB bộ nhớ hợp nhất | Mô hình lớn hơn cần nhiều bộ nhớ hơn |
| Xcode | **Xcode 15.0 trở lên** | Cần cho Swift tools 5.9 và macOS 14 SDK |
| Mạng | Kết nối Internet | Cần khi tải lần đầu công cụ hỗ trợ, engine và mô hình còn thiếu |

Mã nguồn hiện tại đã được kiểm tra build bằng **Xcode 26.6**, Apple Swift 6.3.3
và macOS 26.5 SDK. Xcode 15.0 là phiên bản tối thiểu được công bố vì
`Package.swift` dùng Swift tools 5.9 và nhắm tới macOS 14.

## Clone kho mã nguồn

```sh
git clone https://github.com/distillationcompany/MLX_Benchmark.git
cd MLX_Benchmark
```

Không tải thủ công hoặc commit bất kỳ mô hình nào. Mô hình và môi trường Python
riêng được tạo bên ngoài kho mã nguồn trong lúc chạy.

## Build bằng Xcode

Dự án là một Swift Package nên không có tệp `.xcodeproj` được tạo sẵn.
Xcode mở trực tiếp `Package.swift`.

1. Trong Terminal, cài công cụ hỗ trợ phát triển đã được kiểm tra checksum:

   ```sh
   ./Scripts/bootstrap_dev.sh
   ```

2. Mở package trong Xcode:

   ```sh
   open -a Xcode Package.swift
   ```

3. Chọn scheme `MLXVLMWorkbench` và đích chạy **My Mac**.
4. Chọn **Product > Build** hoặc nhấn <kbd>⌘B</kbd>.

### Chạy từ Xcode

Bản build từ mã nguồn tìm `Vendor/uv`, `Backend/` và `samples/` tương đối với thư
mục gốc của kho mã nguồn. Hãy thiết lập thư mục làm việc một lần trước khi chạy:

1. Chọn **Product > Scheme > Edit Scheme**.
2. Chọn **Run > Options**.
3. Bật **Use custom working directory** và chọn thư mục
   `MLX_Benchmark` đã clone.
4. Nhấn <kbd>⌘R</kbd>.

Khi ứng dụng mở, nhấn **Prepare Engine**. Ứng dụng cài một môi trường Python 3.12
được quản lý riêng và `mlx-vlm==0.6.3` tại:

```text
~/Library/Application Support/MLX_Benchmark/
```

Quá trình này không thay đổi Python hệ thống hay cấu hình shell. Lần benchmark
đầu tiên tải mô hình đã chọn; các lần sau tái sử dụng snapshot cục bộ hoàn chỉnh.

## Chạy kiểm thử

Trong Xcode, chọn **Product > Test** hoặc nhấn <kbd>⌘U</kbd>. Các lệnh kiểm tra
tương đương:

```sh
swift test
xcodebuild \
  -scheme MLXVLMWorkbench \
  -destination 'platform=macOS' \
  test
```

## Build App độc lập

Script đóng gói thực hiện bản build Release, nhúng các mẫu cố định và backend
Python, tạo biểu tượng, thêm công cụ `uv` đã xác minh và ký ad-hoc cho App dùng
để thử nghiệm cục bộ:

```sh
./Scripts/build_app.sh
./Scripts/verify_bundle.sh
```

App được tạo tại:

```text
Artifacts/MLX-VLM Benchmark.app
```

`Artifacts/` được chủ động loại khỏi Git.

## Build DMG cục bộ

```sh
./Scripts/build_dmg.sh
./Scripts/verify_dmg.sh
```

Ảnh đĩa được tạo tại:

```text
Artifacts/MLX-VLM-Benchmark-1.6.dmg
```

Bản build mặc định chỉ được ký ad-hoc để thử nghiệm cục bộ. Phát hành công khai
qua Internet cần chứng chỉ Apple Developer ID Application và công chứng của Apple:

```sh
DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
  ./Scripts/build_app.sh

DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
NOTARY_PROFILE="notarytool-keychain-profile" \
  ./Scripts/build_dmg.sh

REQUIRE_NOTARIZATION=1 ./Scripts/verify_dmg.sh
```

## Cấu trúc kho mã nguồn

```text
MLX_Benchmark/
├── AppBundle/                 # Info.plist nguồn cho App đóng gói
├── Backend/                   # Backend benchmark MLX-VLM bằng Python
├── Scripts/                   # Chuẩn bị, build, đóng gói và xác minh
├── Sources/MLXVLMWorkbench/   # Ứng dụng SwiftUI thuần macOS
├── Tests/                     # Unit test Swift
├── Tools/                     # Công cụ tạo biểu tượng và mẫu
├── docs/images/               # Ảnh chụp công khai cho README
├── samples/                   # Bộ benchmark giả lập cố định
├── Package.swift              # Manifest Swift Package
├── README.md                  # Tiếng Anh
├── README.zh-CN.md            # Tiếng Trung giản thể
├── README.zh-Hant.md          # Tiếng Trung phồn thể
├── README.ja.md               # Tiếng Nhật
├── README.ko.md               # Tiếng Hàn
└── README.vi.md               # Tiếng Việt
```

Các nội dung cục bộ hoặc được tạo sau đây bị loại bởi `.gitignore`:

- `.build/`, `DerivedData/`, trạng thái người dùng Xcode và `.DS_Store`
- `Artifacts/`, mọi App bundle `.app` và mọi ảnh đĩa `.dmg`
- Công cụ tải xuống và tệp nén trong `Vendor/`
- `model/` và bộ nhớ đệm mô hình thực tế của người dùng
- `outputs/`, bộ nhớ đệm Python, môi trường ảo, log và `node_modules/`

Trước khi phát hành, hãy xác minh danh sách tệp ứng viên:

```sh
./Scripts/verify_repository.sh
git status --short --ignored
git ls-files
```

Không theo dõi trọng số mô hình, môi trường Python, kết quả benchmark, App bundle
hoặc DMG trong Git.

## Benchmark chuẩn và kết quả

**Standard Suite · 10** mặc định chạy 5 đầu vào ảnh, sau đó là 5 đầu vào dashboard
bảng tính. Tệp XLSX vẫn là tài liệu nguồn, trong khi PNG dashboard được tạo theo
cách xác định là hình raster chính xác được gửi tới mô hình thị giác.

Mỗi mẫu báo cáo thời gian tải mô hình, thông lượng Prefill, thông lượng Decode,
thời gian đến Token đầu tiên, tổng thời gian đo, bộ nhớ MLX đỉnh và
MLX Work Index 1.1. Trang kết quả cũng lưu nguyên văn diễn giải của mô hình như
bằng chứng có thể kiểm tra; nội dung đó không được coi là sự thật đã xác minh.

Trong v1.6, toàn bộ bộ kiểm thử chạy trong một tiến trình Python. Kết quả đầu
tiên ghi thời gian nạp mô hình thực tế, còn các mẫu 2–10 hiển thị **Reused** cho
trọng số thường trú. JSON của bộ kiểm thử dùng schema 2 và ghi một lần nạp cùng
chín lần tái sử dụng mô hình. Vì giao thức thực thi này làm thay đổi Suite
Profile ID, chỉ so sánh các thiết bị khi Profile ID hiển thị giống nhau.

Kết quả và mô hình được lưu bên ngoài kho mã nguồn:

```text
~/Library/Application Support/MLX_Benchmark/Results/
~/Library/Application Support/MLX_Benchmark/model/
```

Xem [ACCEPTANCE.md](ACCEPTANCE.md) để biết biên bản nghiệm thu Giai đoạn 1 và
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) để biết thông báo bên thứ ba.

## Giấy phép

Giấy phép mã nguồn chưa được chọn. Hãy thêm tệp `LICENSE` trước khi gọi kho mã
nguồn công khai là mã nguồn mở hoặc cho phép bên ngoài tái sử dụng.
