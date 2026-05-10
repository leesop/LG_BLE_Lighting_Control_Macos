import Foundation

/// 시스템 UI 언어가 한국어일 때 한국어, 그 외에는 영어를 씁니다.
enum L10n {
    static var usesKorean: Bool {
        if #available(macOS 13, *) {
            if Locale.current.language.languageCode?.identifier == "ko" {
                return true
            }
        }
        return Locale.preferredLanguages.first?.hasPrefix("ko") == true
    }

    static func tr(_ korean: String, _ english: String) -> String {
        usesKorean ? korean : english
    }

    static func statusLine(_ detail: String) -> String {
        "\(tr("연결상태", "Status")): \(detail)"
    }

    enum BLEStatus {
        static var initializing: String { tr("초기화 중…", "Initializing…") }
        static var noWriteCharacteristic: String {
            tr("쓰기 특성 없음 (연결 대기)", "No write characteristic (waiting for connection)")
        }
        static var characteristicNotWritable: String {
            tr("이 특성은 쓰기를 지원하지 않습니다", "This characteristic does not support writes")
        }
        static var scanning: String { tr("주변 검색 중…", "Scanning…") }
        static var connecting: String { tr("장치에 연결 중…", "Connecting to device…") }
        static var bluetoothUnauthorized: String {
            tr("블루투스 권한 없음 (시스템 설정에서 허용)", "Bluetooth permission denied (allow in System Settings)")
        }
        static var bluetoothOff: String { tr("블루투스 꺼짐", "Bluetooth is off") }
        static var bluetoothResetting: String { tr("블루투스 재시작 중…", "Bluetooth is restarting…") }
        static var bluetoothUnavailable: String { tr("블루투스 사용 불가", "Bluetooth unavailable") }
        static var connectedDiscovering: String {
            tr("장치 연결됨, 서비스 검색…", "Connected, discovering services…")
        }
        static var unknownError: String { tr("알 수 없음", "Unknown") }
        static func connectionFailed(_ message: String) -> String {
            tr("연결 실패 — \(message)", "Connection failed — \(message)")
        }
        static var disconnectedRescanning: String {
            tr("끊김 — 다시 검색합니다", "Disconnected — scanning again")
        }
        static func serviceError(_ message: String) -> String {
            tr("서비스 오류 — \(message)", "Service error — \(message)")
        }
        static var service1851Missing: String {
            tr("서비스 1851 없음", "Service 1851 not found")
        }
        static func characteristicError(_ message: String) -> String {
            tr("특성 오류 — \(message)", "Characteristic error — \(message)")
        }
        static var writeCharacteristicMissing: String {
            tr("쓰기 특성 b1e7 없음", "Write characteristic b1e7 not found")
        }
        static var readyBrightness: String {
            tr("사용 가능 (밝기 적용 가능)", "Ready (brightness can be adjusted)")
        }
        static func writeFailed(_ message: String) -> String {
            tr("쓰기 실패 — \(message)", "Write failed — \(message)")
        }
    }

    enum Menu {
        static var about: String {
            tr("LG BLE Lighting Control 정보", "About LG BLE Lighting Control")
        }
        static var openAtLogin: String { tr("로그인 시 자동 실행", "Open at Login") }
        static var quit: String { tr("종료", "Quit") }
    }

    enum Alert {
        static var openAtLoginFailedTitle: String {
            tr("로그인 시 자동 실행을 변경할 수 없습니다", "Couldn’t change Open at Login")
        }
    }

    enum About {
        static var intro: String {
            tr(
                "이 앱은 공식 앱 지원이 끊긴 구형 LG 스마트전구를 Bluetooth Low Energy로 연결하고, "
                    + "메뉴 막대에서 전원과 밝기를 바로 조절할 수 있게 해 줍니다.\n\n",
                "This app connects to legacy LG smart bulbs over Bluetooth Low Energy when official app support has ended, "
                    + "and lets you control power and brightness from the menu bar.\n\n"
            )
        }
    }

    enum Popover {
        static var powerA11y: String { tr("전원", "Power") }
        static var powerOnHint: String { tr("켜짐, 누르면 끕니다", "On; click to turn off") }
        static var powerOffHint: String { tr("꺼짐, 누르면 켭니다", "Off; click to turn on") }
        static var brightnessA11y: String { tr("밝기", "Brightness") }
    }
}
