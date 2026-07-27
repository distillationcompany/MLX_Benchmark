# MLX-VLM Benchmark

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Tiếng Việt](README.vi.md)

MLX-VLM Benchmark는 Apple Silicon Mac에서 MLX 비전 언어 모델의 로컬 추론
성능을 비교하는 네이티브 SwiftUI 앱입니다. 고정 벤치마크 스위트에는 가상의
IAA 게임／업무 스크린샷 5개와 가상의 사용자 확보 스프레드시트 5개가 포함되어,
모든 Mac에서 동일한 10개 입력을 사용합니다.

1단계에서는 네이티브 벤치마크 인터페이스, 관리형 로컬 MLX 환경, 모델 다운로드와
재사용, 실시간 진행 상황, 검토 가능한 모델 출력, 비교 가능한 Profile ID,
JSON 결과, 재현 가능한 표준 스위트를 제공합니다.

버전 1.6은 하나의 지속 실행 Python worker로 전체 Standard Suite를 처리합니다.
선택한 모델은 통합 메모리에 한 번만 로드되고 나머지 9개 샘플에서 재사용되며,
스위트가 끝난 뒤에만 해제됩니다. 각 샘플의 워밍업, 측정, 점수, 모델 출력,
JSON 결과는 계속 개별적으로 기록됩니다.

## 다운로드

[현재 제공되는 사전 빌드 App(v1.5, Apple Silicon Mac용) 다운로드](https://github.com/distillationcompany/MLX_Benchmark/releases/download/v1.5/MLX-VLM-Benchmark-1.5.dmg)

최신 소스 버전은 **v1.6**입니다. v1.6 DMG가 배포되기 전까지 아래의 상주 모델
Standard Suite를 사용하려면 소스에서 빌드하십시오. 기존 v1.5 DMG는 이전
사전 빌드 프리뷰로 계속 제공됩니다.

DMG를 열고 **MLX-VLM Benchmark**를 **Applications**로 드래그한 다음,
응용 프로그램 폴더에서 실행하십시오. 이 1단계 프리뷰는 ad-hoc 서명되었지만
프로젝트에 Developer ID 자격 증명이 없어 아직 Apple 공증을 받지 않았습니다.
macOS의 **시스템 설정 > 개인정보 보호 및 보안**에서 명시적인 승인이 필요할 수
있습니다. 공증되지 않은 App을 승인하고 싶지 않다면 소스에서 직접 빌드하거나
공증된 릴리스를 기다려 주십시오.

## 이 도구를 만든 이유

전 세계적으로 직원에게 더 빠르게 문서를 작성하고, 업무 방식과 시행착오,
오랜 시간 쌓아 온 판단을 회사 서버, 지식 베이스, 업무 시스템에 남기도록 요구하는
기업이 늘고 있습니다. 일반적으로 그 이유는 사람이 떠나기 전에 지식을 보존하고,
개인의 판단을 조직의 기억으로 바꾸며, 궁극적으로 재사용 가능한 워크플로 또는
Agent Skill로 증류하기 위해서라고 설명됩니다.

지식 공유 자체가 문제는 아닙니다. 문제는 지식이 한 방향으로만 흐를 때 시작됩니다.
한 사람의 경험은 복제되고 구조화되어 끝없이 재사용되지만, 그 경험을 만든 사람은
주도권과 맥락, 인정, 그리고 자신의 성장으로부터 계속 이익을 얻을 기회를 서서히
잃을 수 있습니다. 모든 성과를 기억하면서도 그 성과를 만든 사람을 잊는 시스템은
중요한 무언가를 놓치고 있습니다.

그래서 저희 팀은 **일하는 사람의 관점에서 이루어지는 역방향 증류**를 탐구하기
시작했습니다. 자신이 소유하거나 명시적으로 사용 권한을 부여받은 지식을, 자신이
관리하는 하드웨어에서 로컬로, 사적으로 정리하고 이해하며 재사용할 수 있는 도구를
만들고자 합니다. 타인의 것을 가져가기 위한 것이 아닙니다. 조직이 사람의 경험을
재사용 가능한 방법으로 증류하는 시대에, 일하는 사람도 자신의 경험을 이해하고
발전시킬 능력을 지킬 수 있도록 하기 위함입니다.

Agent CLI를 사용하면 Feishu／Lark 및 기타 업무 시스템에서 사용 권한이 있는 자료를
로컬 작업 공간으로 내보낼 수 있습니다. 하지만 디스크에 저장된 파일이 자동으로
지식 베이스가 되는 것은 아닙니다. 대개 스크린샷, 스프레드시트, 문서, 대시보드,
맥락의 조각들이 흩어져 있을 뿐입니다. 이런 오프라인 파일을 검색하고 연결하여
유용한 개인 워크플로로 만들려면 먼저 내용을 이해해야 합니다. MLX-VLM은
Apple Silicon 사용자가 민감한 파일을 모두 원격 모델에 보내지 않고도 이러한
분석을 가능한 한 로컬에서 수행할 수 있는 실용적인 방법을 제공합니다.

여기서 단순한 질문이 생겼습니다. **로컬 증류를 시작하기 전에, 지금 책상 위의
Mac은 앞으로 사용할 모델을 얼마나 잘 실행할 수 있을까?** MLX-VLM Benchmark는
이 질문에 답하기 위해 만들어졌습니다. 재현 가능한 입력, 개별적으로 검토할 수 있는
결과, 실제 문서 및 시각 지식 작업에 가까운 측정값을 제공합니다.

이 프로젝트는 벤치마크인 동시에 작은 의지의 표현이기도 합니다. 미래의 지식 도구는
기관만 더 강하게 만들어서는 안 됩니다. 개인에게도 더 나은 기억, 더 큰 주도권,
그리고 자신의 배움을 미래로 이어 갈 더 공정한 기회를 제공해야 합니다.

> **책임 있는 사용 범위:** 본인이 소유하거나 명시적으로 사용 권한을 받은 파일만
> 분석하십시오. 관련 법률, 고용 계약, 기밀 유지 의무, 개인정보 보호, 저작권,
> 업무 시스템의 접근 제어를 준수하십시오. 본 프로젝트는 회사 정보의 무단 반출이나
> 보안 통제 우회를 권장하거나 지원하지 않습니다.

## 핵심 사용 흐름

### 1. 로컬 모델과 고정 테스트 스위트 선택

앱은 완전한 로컬 모델 스냅샷을 감지하고, 다시 다운로드할 필요가 없을 때 이를
명확하게 표시합니다. 기본 표준 스위트는 모든 Mac에서 동일한 이미지 5개와
스프레드시트 5개를 실행합니다.

![로컬 Qwen2-VL 2B 모델이 준비된 MLX-VLM Benchmark](docs/images/mlx-vlm-benchmark-overview.png)

### 2. 전체 10개 샘플 결과 비교

스위트 요약에는 종합 점수, 이미지／스프레드시트별 점수, 10개 샘플의 개별 점수,
결정론적인 Suite Profile ID가 표시됩니다.

![10개 샘플을 모두 완료한 MLX-VLM Benchmark 표준 스위트](docs/images/mlx-vlm-benchmark-results.png)

### 3. 모델이 실제로 이해한 내용 확인

각 결과는 MLX-VLM에 실제로 제시된 래스터 이미지와 모델의 원문 출력을 함께
보여 줍니다. 모델의 해석은 검토 가능한 증거로 유지되며, 검증된 사실처럼
제시되지 않습니다.

![정확한 벤치마크 이미지와 MLX-VLM 원문 해석](docs/images/mlx-vlm-benchmark-understanding.png)

이 스크린샷은 2026-07-26에 Apple M2 Max, 32 GB 통합 메모리, 로컬에 설치된
Qwen2-VL 2B 4-bit 모델로 실제 Standard Suite를 실행해 촬영했습니다. 모델을
다시 다운로드하지 않고 10개 샘플과 30회의 측정 패스를 완료했습니다. 성능 수치는
예시이며, 기기를 비교할 때는 표시된 Profile ID가 일치해야 합니다.

## 시스템 요구 사항

| 요구 사항 | 최소 조건 | 참고 |
| --- | --- | --- |
| Mac | Apple Silicon | Intel Mac은 지원하지 않음 |
| macOS | macOS 14.0 | 패키지의 최소 배포 대상 |
| 메모리 | 16 GB 통합 메모리 | 더 큰 모델에는 더 많은 메모리가 필요 |
| Xcode | **Xcode 15.0 이상** | Swift tools 5.9 및 macOS 14 SDK에 필요 |
| 네트워크 | 인터넷 연결 | 개발 도우미, 엔진, 누락 모델의 최초 다운로드에 필요 |

현재 소스는 **Xcode 26.6**, Apple Swift 6.3.3, macOS 26.5 SDK에서
빌드 검증되었습니다. `Package.swift`가 Swift tools 5.9를 사용하고 macOS 14를
대상으로 하므로 Xcode 15.0을 최소 버전으로 명시합니다.

## 저장소 복제

```sh
git clone https://github.com/distillationcompany/MLX_Benchmark.git
cd MLX_Benchmark
```

모델을 수동으로 다운로드하거나 Git에 커밋하지 마십시오. 모델과 전용 Python 환경은
실행 중 저장소 외부에 생성됩니다.

## Xcode로 빌드

이 프로젝트는 Swift Package이므로 생성된 `.xcodeproj` 파일이 없습니다.
Xcode에서 `Package.swift`를 직접 엽니다.

1. 터미널에서 체크섬 검증을 거친 개발 도우미를 설치합니다.

   ```sh
   ./Scripts/bootstrap_dev.sh
   ```

2. Xcode에서 패키지를 엽니다.

   ```sh
   open -a Xcode Package.swift
   ```

3. `MLXVLMWorkbench` 스킴과 실행 대상 **My Mac**을 선택합니다.
4. **Product > Build**를 선택하거나 <kbd>⌘B</kbd>를 누릅니다.

### Xcode에서 실행

소스 빌드는 저장소 루트를 기준으로 `Vendor/uv`, `Backend/`, `samples/`를
찾습니다. 처음 실행하기 전에 작업 디렉터리를 설정하십시오.

1. **Product > Scheme > Edit Scheme**을 선택합니다.
2. **Run > Options**를 선택합니다.
3. **Use custom working directory**를 활성화하고 복제한
   `MLX_Benchmark` 폴더를 선택합니다.
4. <kbd>⌘R</kbd>을 누릅니다.

앱이 열리면 **Prepare Engine**을 클릭합니다. 앱은 다음 위치에 관리형 전용
Python 3.12 환경과 `mlx-vlm==0.6.3`을 설치합니다.

```text
~/Library/Application Support/MLX_Benchmark/
```

시스템 Python이나 셸 프로필은 변경하지 않습니다. 첫 벤치마크 실행 시 선택한
모델을 다운로드하고, 이후 실행에서는 완전한 로컬 스냅샷을 재사용합니다.

## 테스트 실행

Xcode에서 **Product > Test**를 선택하거나 <kbd>⌘U</kbd>를 누릅니다.
동일한 명령줄 검사는 다음과 같습니다.

```sh
swift test
xcodebuild \
  -scheme MLXVLMWorkbench \
  -destination 'platform=macOS' \
  test
```

## 독립 실행형 App 빌드

패키징 스크립트는 Release 빌드를 수행하고, 고정 샘플과 Python 백엔드를
포함하며, 아이콘을 생성하고, 검증된 `uv` 도우미를 추가한 뒤 로컬 테스트용
ad-hoc 서명을 적용합니다.

```sh
./Scripts/build_app.sh
./Scripts/verify_bundle.sh
```

생성되는 App:

```text
Artifacts/MLX-VLM Benchmark.app
```

`Artifacts/`는 의도적으로 Git에서 제외됩니다.

## 로컬 DMG 빌드

```sh
./Scripts/build_dmg.sh
./Scripts/verify_dmg.sh
```

생성되는 디스크 이미지:

```text
Artifacts/MLX-VLM-Benchmark-1.6.dmg
```

기본 빌드의 ad-hoc 서명은 로컬 테스트 전용입니다. 인터넷을 통한 공개 배포에는
Apple Developer ID Application 인증서와 Apple 공증이 필요합니다.

```sh
DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
  ./Scripts/build_app.sh

DEVELOPER_ID_APPLICATION="Developer ID Application: COMPANY (TEAMID)" \
NOTARY_PROFILE="notarytool-keychain-profile" \
  ./Scripts/build_dmg.sh

REQUIRE_NOTARIZATION=1 ./Scripts/verify_dmg.sh
```

## 저장소 구조

```text
MLX_Benchmark/
├── AppBundle/                 # 패키징 App용 Info.plist 원본
├── Backend/                   # Python MLX-VLM 벤치마크 백엔드
├── Scripts/                   # 준비, 빌드, 패키징, 검증 스크립트
├── Sources/MLXVLMWorkbench/   # 네이티브 SwiftUI 애플리케이션
├── Tests/                     # Swift 단위 테스트
├── Tools/                     # 아이콘 및 샘플 생성 도구
├── docs/images/               # README 공개 스크린샷
├── samples/                   # 고정 합성 벤치마크 스위트
├── Package.swift              # Swift Package 매니페스트
├── README.md                  # 영어
├── README.zh-CN.md            # 중국어 간체
├── README.zh-Hant.md          # 중국어 번체
├── README.ja.md               # 일본어
├── README.ko.md               # 한국어
└── README.vi.md               # 베트남어
```

다음 로컬／생성 콘텐츠는 `.gitignore`에서 제외됩니다.

- `.build/`, `DerivedData/`, Xcode 사용자 상태, `.DS_Store`
- `Artifacts/`, 모든 `.app` 번들, 모든 `.dmg` 이미지
- `Vendor/` 다운로드 및 압축 파일
- `model/`과 실제 사용자 모델 캐시
- `outputs/`, Python 캐시, 가상 환경, 로그, `node_modules/`

공개하기 전에 후보 파일을 확인하십시오.

```sh
./Scripts/verify_repository.sh
git status --short --ignored
git ls-files
```

모델 가중치, Python 환경, 벤치마크 결과, App 번들, DMG는 Git에서
추적하지 않아야 합니다.

## 표준 벤치마크와 결과

기본 **Standard Suite · 10**은 이미지 입력 5개에 이어 스프레드시트 대시보드
입력 5개를 실행합니다. XLSX 파일은 원본 자료로 유지되고, 결정론적으로 생성된
대시보드 PNG가 비전 모델에 실제로 제시되는 래스터 이미지입니다.

각 샘플은 모델 로드 시간, Prefill 처리량, Decode 처리량, 첫 Token까지의 시간,
총 측정 시간, MLX 최대 메모리, MLX Work Index 1.1을 보고합니다. 결과 화면은
모델의 원문 해석도 검토 가능한 증거로 보존하며, 이를 검증된 사실로 취급하지 않습니다.

v1.6에서는 전체 스위트가 하나의 Python 프로세스에서 실행됩니다. 첫 번째 결과는
실제 모델 로드 시간을 기록하고, 2~10번째 샘플은 상주 가중치에 **Reused**를
표시합니다. 스위트 JSON은 schema 2를 사용하며 모델 로드 1회와 재사용 9회를
기록합니다. 이 실행 프로토콜은 Suite Profile ID를 변경하므로 표시된 Profile ID가
일치하는 장치끼리만 비교하십시오.

결과와 모델은 저장소 외부에 보관됩니다.

```text
~/Library/Application Support/MLX_Benchmark/Results/
~/Library/Application Support/MLX_Benchmark/model/
```

1단계 인수 기록은 [ACCEPTANCE.md](ACCEPTANCE.md), 타사 고지는
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)를 참조하십시오.

## 라이선스

아직 소스 코드 라이선스를 선택하지 않았습니다. 공개 저장소를 오픈 소스라고
부르거나 외부 재사용을 허용하기 전에 `LICENSE` 파일을 추가하십시오.
