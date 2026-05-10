# LG BLE Lighting Control (macOS)

공식 앱 지원이 끊긴 **구형 LG 스마트 전구**를 macOS 메뉴 막대에서 **Bluetooth Low Energy(BLE)** 로 켜고 끄고, 밝기를 조절하는 작은 유틸리티입니다. Windows용 [syspro86/lglight](https://github.com/syspro86/lglight)(UWP)와 같은 GATT 서비스·패킷 규격을 사용합니다.

## 기능

- 메뉴 막대 아이콘 클릭 → 팝오버에서 **전원(아이콘 버튼)** · **세로 밝기 슬라이더** (움직이면 즉시 BLE에 반영)
- 우클릭(또는 Control+클릭) → **연결 상태**, **앱 정보**, **로그인 시 자동 실행**, **종료**
- **전원·밝기**는 앱을 종료할 때 `UserDefaults`에 저장되어, 다음 실행 시 UI와 연결 후 전구에 다시 적용됩니다.
- 시스템 언어가 한국어가 아니면 메뉴·상태 문구는 **영어**로 표시됩니다.

## 요구 사항

- **macOS 11 (Big Sur)** 이상  
- Bluetooth 사용 가능  
- Xcode / Swift 5.9 이상 권장 (명령줄 도구만 있어도 `swift build` 가능)

## 빌드

저장소를 클론한 뒤:

```bash
cd LG_BLE_Lighting_Control_Macos
swift build -c release
```

실행 파일은 보통 `.build/release/LGLightMac` 에 생성됩니다.

### 앱 번들 만들기

```bash
./scripts/make_app_bundle.sh
open "./dist/LG BLE Lighting Control.app"
```

스크립트는 Release 빌드 후 `LG BLE Lighting Control.app`을 `dist/` 아래에 만들고, `Resources/app_icon.png`가 있으면 Dock/정보 창용 **icns**도 생성합니다.

## 아이콘 리소스

다음 파일을 `Sources/LGLightMac/Resources/` 에 두면 번들에 포함됩니다.

| 파일 | 용도 |
|------|------|
| `app_icon.png` | About·앱 아이콘(icns) 원본 (정사각 권장) |
| `menu_bar_icon.png` | 메뉴 막대용 (예: 36×36, 컬러 유지) |

없으면 메뉴 막대는 시스템 SF Symbol `lightbulb.fill` 로 대체됩니다.

## BLE 프로토콜 (요약)

- **서비스 UUID:** `00001851-0000-1000-8000-00805f9b34fb`
- **쓰기 특성 UUID:** `0000b1e7-0000-1000-8000-00805f9b34fb`  
- **패킷:** 19바이트 프레임 (`0x02` … `0x03`), 디밍 명령 등은 [lg_light_cli](https://github.com/syspro86/lglight) 및 동일 규격 문서를 참고하면 됩니다.

주변에서 이름이 `LG Lighting` 이거나 위 서비스를 광고하는 장치를 찾아 연결합니다. 한 번 연결한 주변장치 UUID는 저장되어 재탐색에 사용됩니다.

## 로그인 시 자동 실행

- **macOS 13 이상:** `SMAppService` 로 로그인 항목 등록  
- **macOS 11–12:** 세션 로그인 항목 API 사용 (Apple에서 오래전 deprecated 표기만 한 수단)

시스템에서 허용을 요청하면 **시스템 설정 → 일반 → 로그인 항목**에서 앱을 허용해야 할 수 있습니다.

## GitHub에 푸시 (유지보수자)

[GitHub CLI](https://cli.github.com/) 로 로그인한 뒤, 저장소 루트에서:

```bash
chmod +x scripts/push-github.sh scripts/gitw
./scripts/push-github.sh
```

- GitHub에 `leesop/LG_BLE_Lighting_Control_Macos` 가 없으면 **공개 저장소로 생성**한 다음 `main` 을 푸시합니다.
- 일반적인 클론·작업은 로컬에서 `git init` 후 `origin` 만 설정하면 됩니다.

로컬 Git 데이터가 **`~/lglight-mac.git`** (bare)에만 있고 프로젝트 폴더에 `.git` 이 없는 경우, 아래처럼 같은 트리에 대해 git 명령을 쓸 수 있습니다.

```bash
./scripts/gitw status
./scripts/gitw push -u origin main
```

다른 경로의 bare를 쓰려면 `export LGLIGHT_GITDIR=/경로/repo.git` 를 설정합니다.

## 라이선스

**MIT** — 자세한 내용은 [LICENSE](LICENSE) 파일을 참고하세요.

## 참고·감사

- 원 Windows UWP 아이디어·프로토콜: [syspro86/lglight](https://github.com/syspro86/lglight)

---

## English (short)

Menu bar macOS app for legacy **LG smart bulbs** over **BLE**. Same GATT idea as [syspro86/lglight](https://github.com/syspro86/lglight). Minimum **macOS 11**. Build with `swift build -c release` or `./scripts/make_app_bundle.sh`. UI strings follow system language (Korean vs English). **MIT licensed.**
