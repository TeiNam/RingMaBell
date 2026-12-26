# RingMaBell 개발 안내

빌드, 자동 릴리스, 프로젝트 구조를 설명합니다. 앱 소개와 설치는 [README](../README.ko.md) 를 보세요.

## 요구 사항

- macOS 15 이상, Apple Silicon(M1 이상) Mac. Intel Mac 은 지원하지 않습니다.
- Xcode Command Line Tools (Swift 6.2 이상). Swift 6.4.2 / macOS 27.2 SDK 와 Swift 6.4.4 / macOS 27.3 SDK 에서 확인했습니다. 설치되어 있지 않으면 `xcode-select --install` 로 설치합니다.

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

## 자동 릴리스

`main` 에 앱 코드가 바뀐 커밋이 들어오면 GitHub Actions(`.github/workflows/release.yml`)가 macOS 러너에서 `./build.sh` 를 실행하고, DMG 를 [Releases](https://github.com/TeiNam/RingMaBell/releases) 에 올립니다.

- `Sources/`, `Resources/`(번역·아이콘), `Package.swift`, `build.sh`, `scripts/make-dmg.sh` 가 바뀔 때만 동작합니다. README, `docs/`, LICENSE, 테스트만 바뀌면 동작하지 않습니다.
- 버전은 마지막 릴리스 이후의 커밋 메시지([Conventional Commits](https://www.conventionalcommits.org/ko/v1.0.0/))로 정합니다 (`scripts/next-version.sh`).

| 커밋 | 예 | 버전 변화 |
|------|----|-----------|
| 첫 릴리스 | | 1.0.0 |
| `feat!:` 또는 본문의 `BREAKING CHANGE` | `feat!: 설정 형식 변경` | 1.4.2 → **2**.0.0 |
| `feat:` | `feat: 파형 확대` | 1.4.2 → 1.**5**.0 |
| 그 밖 (`fix:`, `refactor:` 등) | `fix: 페이드 길이 오류` | 1.4.2 → 1.4.**3** |

Actions 탭의 Release 워크플로에서 "Run workflow" 로 직접 실행할 수도 있습니다. 마지막 릴리스 이후 앱 변경이 없으면 건너뜁니다.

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
docs/                          개발 안내, README 이미지 (workflow.*.json 은 archify 로 그린 흐름도 원본)
LICENSE                        CC BY-NC-SA 4.0 원문
```

## 결과 파일 형식

`.m4r` 은 `.m4a` 와 같은 MPEG-4 컨테이너의 AAC 오디오이고 확장자만 다릅니다.

## Command Line Tools 빌드 메모

Xcode 없이 빌드하기 위해 우회한 부분입니다.

- macOS 27 SDK 에서 SwiftUI 의 `@State` 는 매크로인데, Command Line Tools 에는 그 플러그인(SwiftUIMacros)이 없습니다. 그래서 같은 이름의 프로퍼티 래퍼 타입을 `ViewState` 라는 별칭으로 씁니다 (`RingMaBellApp.swift`).
- Command Line Tools 의 `swift test` 는 Swift Testing 매크로 플러그인 경로를 넘기지 않습니다. 그래서 `build.sh` 가 `-plugin-path` 를 직접 넘깁니다.
- asset catalog 를 만드는 `actool` 이 없어서, 앱 아이콘은 `CFBundleIconFile` 에 여백 없는 1024px PNG 를 그대로 지정합니다. icns 로 줄인 작은 크기는 macOS 26 이후 회색 받침 위에 그려져서 쓰지 않습니다. 모서리를 시스템이 씌우는 건 macOS 26 부터라, macOS 15 에서는 아이콘이 정사각형으로 보일 수 있습니다.
