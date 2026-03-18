import AppKit
import CoreGraphics

protocol ForegroundWindowFrameProviding {
    func frontmostWindowFrame() -> CGRect?
}

struct FrontmostWindowFrameProvider: ForegroundWindowFrameProviding {
    func frontmostWindowFrame() -> CGRect? {
        guard let frontmostApplication = NSWorkspace.shared.frontmostApplication else {
            return nil
        }

        guard
            let windowInfoList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]
        else {
            return nil
        }

        let targetPID = frontmostApplication.processIdentifier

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
}
