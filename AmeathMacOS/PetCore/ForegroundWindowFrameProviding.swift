import AppKit
import ApplicationServices
import CoreGraphics

protocol ForegroundWindowFrameProviding {
    func frontmostWindowFrame() -> CGRect?
}

struct FrontmostWindowFrameProvider: ForegroundWindowFrameProviding {
    private let accessibilityResolver = AccessibilityWindowFrameResolver()

    func frontmostWindowFrame() -> CGRect? {
        guard let frontmostApplication = NSWorkspace.shared.frontmostApplication else {
            return nil
        }

        let targetPID = frontmostApplication.processIdentifier

        if
            let windowInfoList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]],
            let frame = windowFrame(from: windowInfoList, targetPID: targetPID)
        {
            return frame
        }

        return accessibilityWindowFrame(for: targetPID)
    }

    func windowFrame(from windowInfoList: [[String: Any]], targetPID: pid_t) -> CGRect? {
        for windowInfo in windowInfoList {
            guard
                let ownerPID = windowInfo[kCGWindowOwnerPID as String] as? pid_t,
                ownerPID == targetPID,
                let layer = windowInfo[kCGWindowLayer as String] as? Int,
                layer == 0,
                let rawBounds = windowInfo[kCGWindowBounds as String],
                let bounds = CGRect(dictionaryRepresentation: rawBounds as! CFDictionary),
                bounds.width > 0,
                bounds.height > 0
            else {
                continue
            }

            return bounds
        }

        return nil
    }

    private func accessibilityWindowFrame(for processIdentifier: pid_t) -> CGRect? {
        let applicationElement = AXUIElementCreateApplication(processIdentifier)
        let candidateAttributes = [
            kAXFocusedWindowAttribute as CFString,
            kAXMainWindowAttribute as CFString
        ]

        for attribute in candidateAttributes {
            var windowValue: CFTypeRef?
            let status = AXUIElementCopyAttributeValue(applicationElement, attribute, &windowValue)
            guard status == .success, let windowValue else {
                continue
            }

            let windowElement = unsafeBitCast(windowValue, to: AXUIElement.self)
            var positionValue: CFTypeRef?
            var sizeValue: CFTypeRef?
            let positionStatus = AXUIElementCopyAttributeValue(windowElement, kAXPositionAttribute as CFString, &positionValue)
            let sizeStatus = AXUIElementCopyAttributeValue(windowElement, kAXSizeAttribute as CFString, &sizeValue)

            guard positionStatus == .success, sizeStatus == .success else {
                continue
            }

            if let frame = accessibilityResolver.resolveFrame(positionValue: positionValue, sizeValue: sizeValue) {
                return frame
            }
        }

        return nil
    }
}
