import CoreServices
import Foundation
import ServiceManagement

// macOS 11–12 전용: `SMAppService`가 없어 세션 로그인 항목 API를 씁니다.
// Apple이 deprecated로 표시한 API이나, 13 미만에서는 여전히 동작하며 공식 대체 API가 없습니다.

/// macOS 13+는 `SMAppService`, 그 이전은 세션 로그인 항목 목록 API를 사용합니다.
enum LaunchAtLoginController {
    static var isEnabled: Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        }
        return LegacySessionLoginItems.isEnabled()
    }

    static func setEnabled(_ enabled: Bool) throws {
        if #available(macOS 13.0, *) {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } else {
            try LegacySessionLoginItems.setEnabled(enabled)
        }
    }
}

private enum LegacySessionLoginItems {
    private static var sessionLoginItemsList: LSSharedFileList? {
        LSSharedFileListCreate(nil, kLSSharedFileListSessionLoginItems.takeUnretainedValue(), nil)?.takeRetainedValue()
    }

    static func isEnabled() -> Bool {
        guard let list = sessionLoginItemsList else { return false }
        return findItem(in: list, matching: Bundle.main.bundleURL) != nil
    }

    static func setEnabled(_ enabled: Bool) throws {
        guard let list = sessionLoginItemsList else {
            throw NSError(
                domain: "LaunchAtLogin",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Could not access login items."]
            )
        }
        let appURL = Bundle.main.bundleURL
        if enabled {
            if findItem(in: list, matching: appURL) != nil { return }
            let inserted = LSSharedFileListInsertItemURL(
                list,
                kLSSharedFileListItemLast.takeUnretainedValue(),
                nil,
                nil,
                appURL as CFURL,
                nil,
                nil
            )
            guard inserted != nil else {
                throw NSError(
                    domain: "LaunchAtLogin",
                    code: 2,
                    userInfo: [NSLocalizedDescriptionKey: "Could not add login item."]
                )
            }
        } else {
            guard let item = findItem(in: list, matching: appURL) else { return }
            LSSharedFileListItemRemove(list, item)
        }
    }

    private static func findItem(in list: LSSharedFileList, matching appURL: URL) -> LSSharedFileListItem? {
        guard let cfSnapshot = LSSharedFileListCopySnapshot(list, nil)?.takeRetainedValue() else {
            return nil
        }
        let snapshot = cfSnapshot as NSArray
        let target = appURL.standardizedFileURL
        for i in 0 ..< snapshot.count {
            // 스냅샷 원소는 항상 `LSSharedFileListItem`이므로 `as!` 사용(옵셔널 다운캐스트는 컴파일 오류).
            let item = snapshot.object(at: i) as! LSSharedFileListItem
            guard let cfURL = LSSharedFileListItemCopyResolvedURL(item, 0, nil)?.takeRetainedValue() else {
                continue
            }
            let resolved = cfURL as URL
            if resolved.standardizedFileURL == target {
                return item
            }
        }
        return nil
    }
}
