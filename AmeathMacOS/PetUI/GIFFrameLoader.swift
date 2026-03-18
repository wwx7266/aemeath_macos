import AppKit
import ImageIO

struct GIFFrameLoader {
    let bundle: Bundle
    let basePaths: [String]

    init(bundle: Bundle = .main, basePaths: [String] = ["GIFs", "Resources/GIFs"]) {
        self.bundle = bundle
        self.basePaths = basePaths
    }

    func loadFrames(named resourceName: String) throws -> [NSImage] {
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

        return frames
    }
}

enum GIFFrameLoaderError: Error, Equatable {
    case missingResource(String)
    case unreadableResource(String)
    case noFrames(String)
}
