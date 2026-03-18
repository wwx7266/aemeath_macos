import AppKit
import ImageIO

struct GIFFrames {
    let images: [NSImage]
    let frameDelay: TimeInterval
}

struct GIFFrameLoader {
    let bundle: Bundle
    let basePaths: [String]

    init(bundle: Bundle = .main, basePaths: [String] = ["GIFs", "Resources/GIFs"]) {
        self.bundle = bundle
        self.basePaths = basePaths
    }

    func loadFrames(named resourceName: String) throws -> GIFFrames {
        let url = basePaths.compactMap { basePath in
            bundle.url(forResource: resourceName, withExtension: "gif", subdirectory: basePath)
        }.first

        guard let url else {
            throw GIFFrameLoaderError.missingResource(resourceName)
        }

        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            throw GIFFrameLoaderError.unreadableResource(resourceName)
        }

        let frames: [NSImage] = (0 ..< Int(CGImageSourceGetCount(source))).compactMap { index in
            guard let image = CGImageSourceCreateImageAtIndex(source, index, nil) else {
                return nil
            }
            return NSImage(cgImage: image, size: .zero)
        }

        guard !frames.isEmpty else {
            throw GIFFrameLoaderError.noFrames(resourceName)
        }

        return GIFFrames(
            images: frames,
            frameDelay: frameDelay(from: source)
        )
    }

    private func frameDelay(from source: CGImageSource) -> TimeInterval {
        guard
            let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
            let gifProperties = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any]
        else {
            return 1.0 / 12.0
        }

        if let unclamped = gifProperties[kCGImagePropertyGIFUnclampedDelayTime] as? Double, unclamped > 0 {
            return unclamped
        }

        if let delay = gifProperties[kCGImagePropertyGIFDelayTime] as? Double, delay > 0 {
            return delay
        }

        return 1.0 / 12.0
    }
}

enum GIFFrameLoaderError: Error, Equatable {
    case missingResource(String)
    case unreadableResource(String)
    case noFrames(String)
}
