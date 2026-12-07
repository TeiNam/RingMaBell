# RingMaBell — 벨소리 메이커

![Swift](https://img.shields.io/badge/Swift-6.2-F05138.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-macOS%2015%2B-0D96F6.svg)
![AVFoundation](https://img.shields.io/badge/AVFoundation-Audio-555555.svg)
![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-arm64-000000.svg)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI/CD-2088FF.svg)
[![License: CC BY-NC-SA 4.0](https://img.shields.io/badge/License-CC%20BY--NC--SA%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by-nc-sa/4.0/)

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/teinam)

음악 파일에서 원하는 구간을 골라 iPhone 벨소리(`.m4r`)로 만드는 macOS 앱입니다.
Xcode 없이 Command Line Tools 만으로 빌드합니다.
화면은 시스템 언어가 한국어면 한국어로, 그 밖의 언어에서는 영어로 보입니다.

## 기능

- **파일 열기**: 오디오 파일을 창이나 Dock 아이콘에 끌어다 놓거나, Finder 의 "다음으로 열기", 도구 막대의 열기 버튼(⌘O)으로 엽니다. mp3, m4a, wav, aiff 등 macOS 가 재생할 수 있는 형식이면 됩니다. 오디오 파일의 기본 앱은 바꾸지 않습니다.
- **음량 파형과 트림**: 곡 전체의 음량을 그려 소리가 나는 구간을 한눈에 보여 줍니다. QuickTime 처럼 노란 트림 손잡이를 끌어 구간을 정하고, 노란 상자 안을 끌면 길이 그대로 구간을 옮깁니다. 파형을 클릭하면 그 위치로 이동합니다.
- **미리듣기**: 재생/일시 정지 버튼과 위치 슬라이더가 있습니다.
- **구간 지정**: 트림 손잡이로 고르거나, 시작·끝을 초 단위로 입력하거나, "현재 위치" 버튼으로 지정합니다. iPhone 벨소리 최대 길이인 40초까지 고를 수 있습니다.
- **페이드 인/아웃**: 시작과 끝 2초 동안 소리를 서서히 키우거나 줄입니다. 구간이 4초보다 짧으면 구간 길이의 절반만 씁니다.
- **구간 미리듣기**: 벨소리를 만들기 전에 선택한 구간을 페이드 설정 그대로 들어 봅니다. 구간 끝에서 저절로 멈춥니다.
- **벨소리 만들기**: 선택한 구간을 AAC 로 인코딩해 `.m4r` 파일을 만들고, 결과를 바로 들어 볼 수 있습니다. `.m4r` 은 `.m4a` 와 같은 MPEG-4 컨테이너의 AAC 오디오이고 확장자만 다릅니다.
- **저장**: 결과 아이콘을 Finder 나 음악 앱으로 끌어다 놓거나 "저장…" 버튼(⌘S)으로 저장합니다.

## 요구 사항

- macOS 15 이상, Apple Silicon(M1 이상) Mac. Intel Mac 은 지원하지 않습니다.
- 빌드할 때: Xcode Command Line Tools (Swift 6.2 이상). Swift 6.4.2 / macOS 27.2 SDK 에서 확인했습니다. 설치되어 있지 않으면 `xcode-select --install` 로 설치합니다.

## 빌드와 실행

```bash
./build.sh                       # 테스트 후 build/RingMaBell.app 과 build/RingMaBell.dmg 생성
open build/RingMaBell.app
```

`build.sh` 는 다음 순서로 동작합니다.

1. `swift test` 로 테스트를 실행합니다.
2. `swift build -c release --arch arm64` 로 Apple Silicon 용 바이너리를 빌드합니다.
3. 여백 없는 1024px 아이콘(`Resources/AppIcon.png`)을 번들에 그대로 넣습니다. 둥근 모서리는 macOS 가 씌웁니다.
4. Info.plist 를 포함한 `.app` 번들을 만들고 ad-hoc 서명합니다.
5. `scripts/make-dmg.sh` 가 앱과 Applications 바로가기를 담은 배포용 DMG 를 만듭니다.

앱 이름과 번들 ID 는 `build.sh` 맨 위의 변수에서 바꿀 수 있습니다. 버전은 마지막 릴리스 태그를 따릅니다 (태그가 없으면 1.0.0).

## 설치

1. [Releases](https://github.com/TeiNam/RingMaBell/releases/latest) 에서 최신 `RingMaBell-x.y.z.dmg` 를 내려받거나, 직접 빌드한 `build/RingMaBell.dmg` 를 엽니다.
2. 창에 보이는 `RingMaBell` 를 옆의 `Applications` 폴더로 끌어다 놓습니다.
3. 응용 프로그램 폴더나 Launchpad 에서 실행합니다.

> Apple 공증(notarization)을 받지 않은 앱이라, DMG 를 다른 Mac 으로 내려받아 처음 실행하면 macOS 가 실행을 막습니다.
> 시스템 설정 → 개인정보 보호 및 보안 아래쪽의 "그래도 열기"를 누르면 실행됩니다. 직접 빌드한 Mac 에서는 바로 실행됩니다.

## 자동 릴리스

`main` 에 앱 코드가 바뀐 커밋이 들어오면 GitHub Actions(`.github/workflows/release.yml`)가 macOS 러너에서 `./build.sh` 를 실행하고, DMG 를 [Releases](https://github.com/TeiNam/RingMaBell/releases) 에 올립니다.

- `Sources/`, `Resources/`(번역·아이콘), `Package.swift`, `build.sh`, `scripts/make-dmg.sh` 가 바뀔 때만 동작합니다. README, LICENSE, 테스트만 바뀌면 동작하지 않습니다.
- 버전은 마지막 릴리스 이후의 커밋 메시지([Conventional Commits](https://www.conventionalcommits.org/ko/v1.0.0/))로 정합니다 (`scripts/next-version.sh`).

| 커밋 | 예 | 버전 변화 |
|------|----|-----------|
| 첫 릴리스 | | 1.0.0 |
| `feat!:` 또는 본문의 `BREAKING CHANGE` | `feat!: 설정 형식 변경` | 1.4.2 → **2**.0.0 |
| `feat:` | `feat: 파형 확대` | 1.4.2 → 1.**5**.0 |
| 그 밖 (`fix:`, `refactor:` 등) | `fix: 페이드 길이 오류` | 1.4.2 → 1.4.**3** |

Actions 탭의 Release 워크플로에서 "Run workflow" 로 직접 실행할 수도 있습니다. 마지막 릴리스 이후 앱 변경이 없으면 건너뜁니다.

## 사용법

1. 오디오 파일을 창이나 Dock 아이콘에 끌어다 놓습니다 (또는 ⌘O).
2. 파형에서 소리가 큰 부분을 클릭하고 재생해 들어 봅니다.
3. 파형 양 끝의 노란 손잡이를 끌어 구간을 정하고, 상자 안을 끌어 위치를 옮깁니다. 정확한 값이 필요하면 시작·끝 칸에 초를 입력하거나 "현재 위치"를 누릅니다.
4. 필요하면 "페이드 인"과 "페이드 아웃"을 켭니다.
5. "구간 미리듣기"로 페이드가 적용된 구간을 들어 보고, 마음에 들 때까지 3~4 를 고칩니다.
6. "벨소리 만들기"를 누르고 아래 결과 플레이어로 들어 봅니다.
7. 결과 아이콘을 Finder 로 끌어다 놓거나 "저장…"(⌘S)으로 저장합니다.

### iPhone 에 넣기

1. iPhone 을 Mac 에 연결하고 Finder 사이드바에서 iPhone 을 선택합니다.
2. `.m4r` 파일을 그 창으로 끌어다 놓으면 벨소리로 동기화됩니다.
3. iPhone 의 설정 → 사운드 및 햅틱 → 벨소리에서 선택합니다.

## 프로젝트 구조

```text
Sources/RingMaBell/
├── RingMaBellApp.swift        앱 진입점
├── ContentView.swift          메인 화면 (불러오기, 구간 지정, 내보내기, 결과)
├── WaveformView.swift         음량 파형, 트림 손잡이, 클릭해서 이동
├── Waveform.swift             파형용 음량(RMS) 계산
├── PlayerControls.swift       재생/일시 정지 버튼, 위치 슬라이더
├── PreviewPlayer.swift        미리듣기 재생기 (AVAudioPlayer)
├── RingtoneRange.swift        구간 입력 검증, 트림 계산 (최대 40초)
├── RingtoneExporter.swift     .m4r 내보내기, 페이드 (AVAssetExportSession)
└── FileDragSource.swift       결과 아이콘 끌어 내기 (AppKit)
Resources/                     앱 아이콘(AppIcon.png, 여백 없는 1024px), 화면 문구 번역 (en: 코드의 영어 원문, ko.lproj: 한국어)
Tests/RingMaBellTests/         Swift Testing 테스트
scripts/make-dmg.sh            배포용 DMG 생성
scripts/next-version.sh        다음 릴리스 버전 계산 (검사: next-version-test.sh)
.github/workflows/release.yml  앱 변경 시 DMG 를 Releases 에 올리는 워크플로
build.sh                       .app 번들·DMG 빌드 스크립트
LICENSE                        CC BY-NC-SA 4.0 원문
```

## Command Line Tools 빌드 메모

Xcode 없이 빌드하기 위해 우회한 부분입니다.

- macOS 27 SDK 에서 SwiftUI 의 `@State` 는 매크로인데, Command Line Tools 에는 그 플러그인(SwiftUIMacros)이 없습니다. 그래서 같은 이름의 프로퍼티 래퍼 타입을 `ViewState` 라는 별칭으로 씁니다 (`RingMaBellApp.swift`).
- Command Line Tools 의 `swift test` 는 Swift Testing 매크로 플러그인 경로를 넘기지 않습니다. 그래서 `build.sh` 가 `-plugin-path` 를 직접 넘깁니다.
- asset catalog 를 만드는 `actool` 이 없어서, 앱 아이콘은 `CFBundleIconFile` 에 여백 없는 1024px PNG 를 그대로 지정합니다. icns 로 줄인 작은 크기는 macOS 26 이후 회색 받침 위에 그려져서 쓰지 않습니다. 모서리를 시스템이 씌우는 건 macOS 26 부터라, macOS 15 에서는 아이콘이 정사각형으로 보일 수 있습니다.

## 라이선스

Copyright © 2026 TeiNam

이 프로젝트는 [크리에이티브 커먼즈 저작자표시-비영리-동일조건변경허락 4.0 국제 라이선스(CC BY-NC-SA 4.0)](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ko)를 따릅니다. 전문은 [LICENSE](LICENSE) 를 보세요.

- **저작자 표시**: 사용하거나 배포할 때 원저작자와 라이선스를 밝혀야 합니다.
- **비영리**: 상업적 목적으로 이용할 수 없습니다.
- **동일조건변경허락**: 코드를 고치거나 이를 바탕으로 만든 결과물을 배포할 때는 같은 CC BY-NC-SA 4.0 라이선스를 적용해야 합니다.
