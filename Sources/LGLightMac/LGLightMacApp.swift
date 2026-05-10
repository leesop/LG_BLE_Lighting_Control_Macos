import AppKit

/// SwiftUI `Settings` 씬은 macOS 13+ 전용이라, macOS 11·12에서는 AppKit 부트스트랩으로만 실행합니다.
@main
enum LGLightMacMain {
    private static let appDelegate = AppDelegate()

    static func main() {
        NSApplication.shared.delegate = appDelegate
        NSApplication.shared.run()
    }
}
