import ApplicationServices
import CoreGraphics

struct AccessibilityWindowFrameResolver {
    func resolveFrame(positionValue: CFTypeRef?, sizeValue: CFTypeRef?) -> CGRect? {
        guard
            let positionValue,
            let sizeValue,
            CFGetTypeID(positionValue) == AXValueGetTypeID(),
            CFGetTypeID(sizeValue) == AXValueGetTypeID()
        else {
            return nil
        }

        let positionAXValue = unsafeBitCast(positionValue, to: AXValue.self)
        let sizeAXValue = unsafeBitCast(sizeValue, to: AXValue.self)

        guard
            AXValueGetType(positionAXValue) == .cgPoint,
            AXValueGetType(sizeAXValue) == .cgSize
        else {
            return nil
        }

        var position = CGPoint.zero
        var size = CGSize.zero
        guard
            AXValueGetValue(positionAXValue, .cgPoint, &position),
            AXValueGetValue(sizeAXValue, .cgSize, &size),
            size.width > 0,
            size.height > 0
        else {
            return nil
        }

        return CGRect(origin: position, size: size)
    }
}
