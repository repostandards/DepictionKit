import ImageIO
import UIKit

internal enum ImageDownsampler {
    
    static func thumbnail(from data: Data, displayedAt pixelSize: CGSize, fillsSize: Bool) async -> UIImage? {
        await Task.detached(priority: .userInitiated) {
            makeThumbnail(from: data, displayedAt: pixelSize, fillsSize: fillsSize)
        }.value
    }
    
    private static func makeThumbnail(from data: Data, displayedAt pixelSize: CGSize, fillsSize: Bool) -> UIImage? {
        let withoutCachingFullSizeImage = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, withoutCachingFullSizeImage),
              let originalSize = uprightPixelSize(of: source) else { return nil }
        
        let widthScale = pixelSize.width / originalSize.width
        let heightScale = pixelSize.height / originalSize.height
        let scale = min(1, fillsSize ? max(widthScale, heightScale) : min(widthScale, heightScale))
        let longestSide = max(originalSize.width, originalSize.height) * scale
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: max(1, longestSide.rounded(.up))
        ] as CFDictionary
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options).map { UIImage(cgImage: $0) }
    }
    
    private static func uprightPixelSize(of source: CGImageSource) -> CGSize? {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int, width > 0,
              let height = properties[kCGImagePropertyPixelHeight] as? Int, height > 0 else { return nil }
        let orientation = (properties[kCGImagePropertyOrientation] as? UInt32).flatMap(CGImagePropertyOrientation.init(rawValue:))
        switch orientation {
        case .left, .leftMirrored, .right, .rightMirrored: return CGSize(width: height, height: width)
        default: return CGSize(width: width, height: height)
        }
    }
    
}
