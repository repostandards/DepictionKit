import ImageIO
import UIKit
import XCTest
@testable import DepictionKit

@MainActor final class ImageTests: XCTestCase {
    
    private func render(_ json: String, width: CGFloat = 390, imagePixelSize: CGSize) async throws -> DepictionRenderer {
        let renderer = try DepictionRenderer(decode(json), width: width)
        renderer.imageSize = imagePixelSize
        addTeardownBlock { @MainActor in renderer.close() }
        try await renderer.waitUntilFinished()
        return renderer
    }
    
    private func decodedPixelSize(in renderer: DepictionRenderer) async throws -> CGSize {
        let imageView = try renderer.first(DownsampledImageView.self)
        for _ in 0..<200 where imageView.image == nil {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        let image = try XCTUnwrap(imageView.image?.cgImage)
        return CGSize(width: image.width, height: image.height)
    }
    
    private func pixels(_ width: CGFloat, _ height: CGFloat, in renderer: DepictionRenderer) -> CGSize {
        let scale = renderer.view.traitCollection.displayScale
        return CGSize(width: width * scale, height: height * scale)
    }
    
    func testScreenshotIsDecodedAtItsDisplayedSize() async throws {
        let renderer = try await render("""
        {"class": "DepictionScreenshotsView", "itemSize": "{100, 200}", "itemCornerRadius": 0,
        "screenshots": [{"url": "https://example.com/a.png"}]}
        """, imagePixelSize: CGSize(width: 1500, height: 3000))
        let size = try await decodedPixelSize(in: renderer)
        XCTAssertEqual(size, pixels(100, 200, in: renderer))
    }
    
    func testImageWiderThanTheDepictionIsDecodedAtTheAvailableWidth() async throws {
        let renderer = try await render("""
        {"children": [{"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 3580, "height": 1000}}}]}
        """, imagePixelSize: CGSize(width: 3580, height: 1000))
        let size = try await decodedPixelSize(in: renderer)
        XCTAssertEqual(size, pixels(358, 100, in: renderer))
    }
    
    func testFillingImageIsDecodedLargeEnoughToCoverItsFrame() async throws {
        let renderer = try await render(#"{"class": "DepictionImageView", "URL": "https://example.com/a.png", "width": 100, "height": 100}"#,
                                        imagePixelSize: CGSize(width: 2000, height: 1000))
        let size = try await decodedPixelSize(in: renderer)
        XCTAssertEqual(size, pixels(200, 100, in: renderer))
    }
    
    func testTableIconIsDecodedAtItsDisplayedSize() async throws {
        let renderer = try await render("""
        {"children": [{"name": "TableView", "properties": {"elements": [
            {"name": "TableButton", "properties": {"text": "Button", "icon": "https://example.com/a.png", "action": "https://example.com"}}
        ]}}]}
        """, imagePixelSize: CGSize(width: 1024, height: 1024))
        let size = try await decodedPixelSize(in: renderer)
        XCTAssertEqual(size, pixels(30, 30, in: renderer))
    }
    
    func testImageIsDecodedAgainWhenTheDepictionGrows() async throws {
        let renderer = try await render("""
        {"children": [{"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 4000, "height": 1000}}}]}
        """, width: 320, imagePixelSize: CGSize(width: 4000, height: 1000))
        let narrow = try await decodedPixelSize(in: renderer)
        XCTAssertEqual(narrow, pixels(288, 72, in: renderer))
        try await renderer.resize(to: 832)
        let wide = try await decodedPixelSize(in: renderer)
        XCTAssertEqual(wide, pixels(800, 200, in: renderer))
    }
    
    func testSmallImageIsNotEnlarged() async {
        let data = DepictionRenderer.imageData(ofPixelSize: CGSize(width: 20, height: 10))
        let image = await ImageDownsampler.thumbnail(from: data, displayedAt: CGSize(width: 500, height: 500), fillsSize: true)
        XCTAssertEqual(image?.size, CGSize(width: 20, height: 10))
    }
    
    func testRotatedPhotoIsMeasuredUpright() async throws {
        let original = try XCTUnwrap(UIImage(data: DepictionRenderer.imageData(ofPixelSize: CGSize(width: 400, height: 200)))?.cgImage)
        let data = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(data, "public.jpeg" as CFString, 1, nil))
        let orientation = [kCGImagePropertyOrientation: CGImagePropertyOrientation.right.rawValue] as CFDictionary
        CGImageDestinationAddImage(destination, original, orientation)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        
        let image = await ImageDownsampler.thumbnail(from: data as Data, displayedAt: CGSize(width: 50, height: 1000), fillsSize: false)
        XCTAssertEqual(image?.size, CGSize(width: 50, height: 100))
    }
    
    func testDataThatIsNotAnImage() async {
        let image = await ImageDownsampler.thumbnail(from: Data("nope".utf8), displayedAt: CGSize(width: 50, height: 50), fillsSize: false)
        XCTAssertNil(image)
    }
    
}
