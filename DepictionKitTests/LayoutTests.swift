import UIKit
import WebKit
import XCTest
@testable import DepictionKit

@MainActor final class LayoutTests: XCTestCase {
    
    private static let smallestPhoneToLargestPadWidths: [CGFloat] = [320, 390, 1024]
    
    private func render(_ json: String, width: CGFloat = 390, imageSize: CGSize? = nil) async throws -> DepictionRenderer {
        let renderer = try DepictionRenderer(decode(json), width: width)
        if let imageSize {
            renderer.imageSize = imageSize
        }
        addTeardownBlock { @MainActor in renderer.close() }
        try await renderer.waitUntilFinished()
        return renderer
    }
    
    private func validate(_ fixture: Fixture, file: StaticString = #filePath, line: UInt = #line) async throws {
        let renderer = try DepictionRenderer(fixture.depiction(), width: Self.smallestPhoneToLargestPadWidths[0])
        defer { renderer.close() }
        try await renderer.waitUntilFinished()
        for width in Self.smallestPhoneToLargestPadWidths {
            try await renderer.resize(to: width)
            for tabs in renderer.all(TabView.self).prefix(1) {
                for index in 0..<tabs.tabCount {
                    tabs.select(index)
                    try await renderer.waitUntilLayoutIsStable()
                    let problems = renderer.layoutProblems()
                    XCTAssertEqual(problems, [], "\(fixture) tab \(index) at \(width)", file: file, line: line)
                    try saveIfRequested(renderer, name: "\(fixture.rawValue)-\(index)-\(Int(width))")
                }
            }
            XCTAssertEqual(renderer.layoutProblems(), [], "\(fixture) at \(width)", file: file, line: line)
            try saveIfRequested(renderer, name: "\(fixture.rawValue)-\(Int(width))")
        }
    }
    
    func testElements() async throws {
        try await validate(.elements)
    }
    
    func testLegacyElements() async throws {
        try await validate(.legacyElements)
    }
    
    func testChariz() async throws {
        try await validate(.chariz)
    }
    
    func testHavoc() async throws {
        try await validate(.havoc)
    }
    
    func testCorpus() async throws {
        let environment = ProcessInfo.processInfo.environment
        guard let path = environment["DEPICTION_CORPUS"] else {
            throw XCTSkip("DEPICTION_CORPUS is not set")
        }
        let shard = environment["DEPICTION_SHARD"]?.split(separator: "/").compactMap { Int($0) } ?? [1, 1]
        let files = try FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: path), includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.path < $1.path }
        XCTAssertFalse(files.isEmpty)
        for (index, file) in files.enumerated() where index % shard[1] == shard[0] - 1 {
            let name = file.deletingPathExtension().lastPathComponent
            do {
                let depiction = try JSONDecoder().decode(NativeDepiction.self, from: Data(contentsOf: file))
                let renderer = try DepictionRenderer(depiction)
                try await renderer.waitUntilFinished()
                XCTAssertEqual(renderer.layoutProblems(), [], name)
                try saveIfRequested(renderer, name: name)
                if let tabs = renderer.all(TabView.self).first {
                    for tab in 1..<max(tabs.tabCount, 1) {
                        tabs.select(tab)
                        try await renderer.waitUntilLayoutIsStable()
                        XCTAssertEqual(renderer.layoutProblems(), [], "\(name) tab \(tab)")
                        try saveIfRequested(renderer, name: "\(name)-\(tab)")
                    }
                }
                renderer.close()
            } catch {
                XCTFail("\(name): \(error)")
            }
        }
    }
    
    private func saveIfRequested(_ renderer: DepictionRenderer, name: String) throws {
        guard let path = ProcessInfo.processInfo.environment["DEPICTION_RENDERS"] else { return }
        let url = URL(fileURLWithPath: path).appendingPathComponent(name).appendingPathExtension("png")
        try renderer.image().pngData()?.write(to: url)
    }
    
    func testTextHeightFollowsWidth() async throws {
        let text = String(repeating: "Lorem ipsum dolor sit amet. ", count: 20)
        let renderer = try await render(#"{"children": [{"name": "TextView", "properties": {"content": "\#(text)"}}]}"#, width: 700)
        let wide = renderer.view.bounds.height
        try await renderer.resize(to: 320)
        let narrow = renderer.view.bounds.height
        XCTAssertGreaterThan(narrow, wide * 1.5)
        try await renderer.resize(to: 700)
        XCTAssertEqual(renderer.view.bounds.height, wide, accuracy: 1, "Empty space was left behind")
    }
    
    func testTextRecoversFromATerminatedWebProcess() async throws {
        let renderer = try await render(#"{"children": [{"name": "TextView", "properties": {"content": "One\n\nTwo"}}]}"#)
        let height = renderer.view.bounds.height
        let textView = try renderer.first(TextView.self)
        textView.webViewWebContentProcessDidTerminate(try renderer.first(WKWebView.self))
        XCTAssertTrue(textView.isLoading)
        try await renderer.waitUntilLayoutIsStable()
        XCTAssertFalse(textView.isLoading)
        XCTAssertEqual(renderer.view.bounds.height, height)
    }
    
    func testMarkdownContainsHTML() {
        let html = TextView.Content(text: "**a** <u>b</u> é", format: .markdown).html
        XCTAssertEqual(html, "<p><strong>a</strong> <u>b</u> é</p>\n")
    }
    
    func testLabelsWrapInsteadOfBeingCutOff() async throws {
        let renderer = try await render(#"{"class": "DepictionLabelView", "text": "A label that is much too long to fit on a single line at this width"}"#, width: 200)
        let label = try renderer.first(UILabel.self)
        XCTAssertGreaterThan(label.bounds.height, 40)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testImageThatFits() async throws {
        let expected: [String: CGFloat] = ["left": 16, "center": 145, "right": 274]
        for (alignment, minX) in expected {
            let renderer = try await render("""
            {"children": [{"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "",
            "image_size": {"width": 100, "height": 50}, "alignment": "\(alignment)"}}]}
            """)
            XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)), CGRect(x: minX, y: 0, width: 100, height: 50), alignment)
            XCTAssertEqual(renderer.view.bounds.height, 50)
        }
    }
    
    func testImageThatIsTooWideKeepsItsAspectRatio() async throws {
        let renderer = try await render("""
        {"children": [{"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 3580, "height": 1000}}}]}
        """)
        XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)), CGRect(x: 16, y: 0, width: 358, height: 100))
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testImageWithoutAnUsableSizeDoesNotBreakTheLayout() async throws {
        let renderer = try await render("""
        {"children": [{"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 0, "height": 0}}},
        {"name": "HeadingView", "properties": {"text": "Text"}}]}
        """)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testLegacyImageDimensionIsTakenFromTheImage() async throws {
        let renderer = try await render(#"{"class": "DepictionImageView", "URL": "https://example.com/a.png", "height": 50, "cornerRadius": 0}"#,
                                        imageSize: CGSize(width: 400, height: 200))
        XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)), CGRect(x: 0, y: 0, width: 100, height: 50))
    }
    
    private func renderScreenshots(_ count: Int, imageSize: CGSize) async throws -> DepictionRenderer {
        let screenshot = #"{"url": "https://example.com/a.png", "accessibilityText": ""}"#
        let screenshots = Array(repeating: screenshot, count: count).joined(separator: ",")
        return try await render("""
        {"class": "DepictionScreenshotsView", "itemSize": "{100, 200}", "itemCornerRadius": 8, "screenshots": [\(screenshots)]}
        """, imageSize: imageSize)
    }
    
    func testFewScreenshotsAreCentered() async throws {
        let renderer = try await renderScreenshots(2, imageSize: CGSize(width: 300, height: 600))
        XCTAssertEqual(renderer.view.bounds.height, 232)
        XCTAssertEqual(renderer.all(ScreenshotImageView.self).map(renderer.frame), [
            CGRect(x: 87, y: 16, width: 100, height: 200),
            CGRect(x: 203, y: 16, width: 100, height: 200)
        ])
    }
    
    func testManyScreenshotsScroll() async throws {
        let renderer = try await renderScreenshots(5, imageSize: CGSize(width: 300, height: 600))
        XCTAssertEqual(renderer.frame(try renderer.first(ScreenshotImageView.self)).minX, 16)
        XCTAssertEqual(try renderer.first(UIScrollView.self).contentSize.width, 5 * 116 + 16)
    }
    
    func testLandscapeScreenshotFitsTheWidthWithoutEmptySpace() async throws {
        let renderer = try await renderScreenshots(1, imageSize: CGSize(width: 600, height: 300))
        XCTAssertEqual(renderer.frame(try renderer.first(ScreenshotImageView.self)), CGRect(x: 16, y: 16, width: 358, height: 179))
        XCTAssertEqual(renderer.view.bounds.height, 211)
    }
    
    func testNoScreenshotsTakeUpNoSpace() async throws {
        let renderer = try await renderScreenshots(0, imageSize: .zero)
        XCTAssertEqual(renderer.view.bounds.height, 0)
    }
    
    func testLegacyLayers() async throws {
        let renderer = try await render("""
        {"class": "DepictionLayerView", "views": [
            {"class": "DepictionLabelView", "text": "Text", "margins": "{2, 32, 2, 15}"},
            {"class": "DepictionImageView", "URL": "https://example.com/a.png", "width": 24, "height": 24, "cornerRadius": 12},
            {"class": "DepictionSpacerView", "spacing": 32}
        ]}
        """)
        XCTAssertEqual(renderer.view.bounds.height, 32)
        XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)), CGRect(x: 0, y: 0, width: 24, height: 24))
        XCTAssertEqual(renderer.frame(try renderer.label("Text")), CGRect(x: 32, y: 2, width: 343, height: 20))
    }
    
    func testLegacyRowsAreDividedEqually() async throws {
        let renderer = try await render("""
        {"class": "DepictionStackView", "orientation": "landscape", "xPadding": 15, "views": [
            {"class": "DepictionLabelView", "text": "A", "useMargins": false},
            {"class": "DepictionSubheaderView", "title": "A title that is a lot longer", "useMargins": false}
        ]}
        """)
        XCTAssertEqual(renderer.frame(try renderer.label("A")).minX, 15)
        XCTAssertEqual(renderer.frame(try renderer.label("A")).width, 180)
        XCTAssertEqual(renderer.frame(try renderer.label("A title that is a lot longer")).minX, 195)
    }
    
    func testLegacyAutoStackStartsNewRows() async throws {
        let item = #"{"class": "DepictionLabelView", "text": "Text", "preferredWidth": 150, "useMargins": false}"#
        let renderer = try await render(#"{"class": "DepictionAutoStackView", "horizontalSpacing": 10, "views": [\#(item), \#(item), \#(item)]}"#)
        XCTAssertEqual(renderer.all(UILabel.self).map(renderer.frame), [
            CGRect(x: 40, y: 0, width: 150, height: 20),
            CGRect(x: 200, y: 0, width: 150, height: 20),
            CGRect(x: 120, y: 20, width: 150, height: 20)
        ])
        try await renderer.resize(to: 500)
        XCTAssertEqual(renderer.view.bounds.height, 20)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testRowKeepsNaturalWidths() async throws {
        let renderer = try await render("""
        {"children": [{"name": "StackView", "properties": {"orientation": "horizontal", "children": [
            {"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 60, "height": 60}}},
            {"name": "HeadingView", "properties": {"text": "Text"}}
        ]}}]}
        """)
        XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)), CGRect(x: 16, y: 0, width: 60, height: 60))
        let label = renderer.frame(try renderer.label("Text"))
        XCTAssertEqual(label.minX, 92)
        XCTAssertEqual(label.maxX, 374)
        XCTAssertEqual(label.midY, 30, accuracy: 0.5)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testRowWithTooMuchContent() async throws {
        let renderer = try await render("""
        {"children": [{"name": "StackView", "properties": {"orientation": "horizontal", "children": [
            {"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 600, "height": 300}}},
            {"name": "HeadingView", "properties": {"text": "Text", "level": 3}},
            {"name": "Spacer", "properties": {"spacing": 20}},
            {"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 100, "height": 100}}}
        ]}}]}
        """)
        XCTAssertEqual(renderer.layoutProblems(), [])
        XCTAssertGreaterThan(try renderer.label("Text").bounds.width, 40)
        for imageView in renderer.all(UIImageView.self) {
            XCTAssertGreaterThan(imageView.bounds.width, 0)
        }
    }
    
    func testColumnsOnPad() async throws {
        func traits(_ idiom: UIUserInterfaceIdiom, _ sizeClass: UIUserInterfaceSizeClass) -> UITraitCollection {
            UITraitCollection(traitsFrom: [UITraitCollection(userInterfaceIdiom: idiom), UITraitCollection(horizontalSizeClass: sizeClass)])
        }
        let renderer = try DepictionRenderer(decode("""
        {"children": [{"name": "StackView", "properties": {"columns_on_pad": true, "children": [
            {"name": "StackView", "properties": {"children": [
                {"name": "Spacer", "properties": {"spacing": 100}},
                {"name": "HeadingView", "properties": {"text": "A"}}
            ]}},
            {"name": "HeadingView", "properties": {"text": "B"}}
        ]}}]}
        """), width: 800, traits: traits(.pad, .regular))
        addTeardownBlock { @MainActor in renderer.close() }
        try await renderer.waitUntilFinished()
        let first = try renderer.label("A")
        let second = try renderer.label("B")
        
        XCTAssertEqual(renderer.frame(first).minX, 16)
        XCTAssertEqual(renderer.frame(second).minX, 416)
        XCTAssertEqual(renderer.frame(second).minY, 0)
        XCTAssertEqual(renderer.view.bounds.height, renderer.frame(first).maxY)
        XCTAssertEqual(renderer.layoutProblems(), [])
        
        for stacked in [traits(.pad, .compact), traits(.phone, .regular), traits(.phone, .compact)] {
            try await renderer.override(stacked)
            XCTAssertEqual(renderer.frame(second).minX, 16)
            XCTAssertEqual(renderer.frame(second).minY, renderer.frame(first).maxY)
            XCTAssertEqual(renderer.layoutProblems(), [])
        }
        
        try await renderer.override(traits(.pad, .regular))
        XCTAssertEqual(renderer.frame(second).minX, 416)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    private static func scrollingRow(itemWidth: Int, titles: [String]) -> String {
        let items = titles.map { title in
            """
            {"name": "Button", "properties": {"action": "https://example.com", "children": [
                {"name": "ImageView", "properties": {"url": "https://example.com/a.png", "alt_text": "", "image_size": {"width": 200, "height": 100}}},
                {"name": "HeadingView", "properties": {"text": "\(title)", "auto_wrap": false}}
            ]}}
            """
        }
        return """
        {"children": [
            {"name": "StackView", "properties": {"orientation": "horizontal", "scrolling_item_width": \(itemWidth), "children": [\(items.joined(separator: ","))]}},
            {"name": "HeadingView", "properties": {"text": "Below"}}
        ]}
        """
    }
    
    func testScrollingRow() async throws {
        let longTitle = String(repeating: "Long title ", count: 10)
        let renderer = try await render(Self.scrollingRow(itemWidth: 200, titles: ["A", longTitle, "C"]))
        let images = renderer.all(UIImageView.self).map(renderer.frame)
        XCTAssertEqual(images, [16, 232, 448].map { CGRect(x: $0, y: 0, width: 200, height: 100) })
        XCTAssertEqual(renderer.frame(try renderer.label(longTitle)).width, 200)
        
        let scrollView = try renderer.first(UIScrollView.self)
        XCTAssertEqual(scrollView.contentSize.width, 664)
        XCTAssertEqual(scrollView.contentSize.height, scrollView.bounds.height)
        XCTAssertEqual(renderer.frame(try renderer.label("Below")).minY, renderer.frame(scrollView).maxY)
        XCTAssertGreaterThanOrEqual(renderer.frame(scrollView).maxY, renderer.frame(try renderer.label("A")).maxY)
        XCTAssertTrue(scrollView.touchesShouldCancel(in: try renderer.first(HighlightingControl.self)))
        XCTAssertEqual(renderer.layoutProblems(), [])
        
        try await renderer.resize(to: 180)
        XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)), CGRect(x: 16, y: 0, width: 148, height: 74))
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testScrollingRowStartsAtTheFirstItemInRightToLeftLanguages() async throws {
        let renderer = try DepictionRenderer(decode(Self.scrollingRow(itemWidth: 200, titles: ["A", "B", "C"])),
                                             traits: UITraitCollection(layoutDirection: .rightToLeft))
        addTeardownBlock { @MainActor in renderer.close() }
        try await renderer.waitUntilFinished()
        XCTAssertEqual(renderer.frame(try renderer.first(UIImageView.self)).maxX, 374)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testEmptyScrollingRowTakesUpNoSpace() async throws {
        let renderer = try await render(Self.scrollingRow(itemWidth: 200, titles: []))
        XCTAssertEqual(renderer.frame(try renderer.label("Below")).minY, 0)
    }
    
    func testVerticalSeparatorIsAsHighAsItsRow() async throws {
        let renderer = try await render("""
        {"children": [{"name": "StackView", "properties": {"orientation": "horizontal", "children": [
            {"name": "HeadingView", "properties": {"text": "A"}},
            {"name": "Separator", "properties": {"direction": "vertical"}},
            {"name": "HeadingView", "properties": {"text": "B"}}
        ]}}]}
        """)
        let separator = renderer.frame(try renderer.first(SeparatorView.self))
        XCTAssertEqual(separator.width, 1)
        XCTAssertEqual(separator.height, renderer.view.bounds.height)
        XCTAssertEqual(separator.midX, 195, accuracy: 0.5)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testTabsOnlyShowTheSelectedContent() async throws {
        let renderer = try await render("""
        {"children": [{"name": "TabView", "properties": {"tabs": [
            {"title": "One", "children": [{"name": "Spacer", "properties": {"spacing": 100}}]},
            {"title": "Two", "children": [{"name": "Spacer", "properties": {"spacing": 20}}]}
        ]}}]}
        """)
        XCTAssertEqual(renderer.view.bounds.height, 140)
        let buttons = renderer.all(UIControl.self)
        XCTAssertEqual(buttons.map { renderer.frame($0).width }, [195, 195])
        buttons[1].sendActions(for: .touchUpInside)
        try await renderer.waitUntilLayoutIsStable()
        XCTAssertEqual(renderer.view.bounds.height, 60)
        XCTAssertTrue(buttons[1].accessibilityTraits.contains(.selected))
        XCTAssertFalse(buttons[0].accessibilityTraits.contains(.selected))
    }
    
    func testTableRowsGrowWithTheirText() async throws {
        let long = "A value that is so long that it has no chance of fitting on a single line"
        let renderer = try await render("""
        {"children": [{"name": "TableView", "properties": {"elements": [
            {"name": "TableItem", "properties": {"title": "Short", "text": "1.0"}},
            {"name": "TableItem", "properties": {"title": "Long", "text": "\(long)"}}
        ]}}]}
        """)
        let heights = renderer.all(TableItemView.self).map(\.bounds.height)
        XCTAssertEqual(heights[0], 44)
        XCTAssertGreaterThan(heights[1], 60)
        XCTAssertEqual(renderer.layoutProblems(), [])
    }
    
    func testTintColorAndTheme() throws {
        let theme = NativeDepictionTheme(textColor: .label, separatorColor: .separator, tintColor: .systemGreen, darkMode: true)
        let view = NativeDepictionView(theme: theme, delegate: nil)
        XCTAssertEqual(view.effectiveTintColor, .systemGreen)
        XCTAssertEqual(view.overrideUserInterfaceStyle, .dark)
        view.depiction = try Fixture.elements.depiction()
        let dark = view.effectiveTintColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        XCTAssertEqual(dark.hex, "7D7AFFFF")
        view.theme = NativeDepictionTheme(textColor: .label, separatorColor: .separator, darkMode: nil)
        XCTAssertEqual(view.overrideUserInterfaceStyle, .unspecified)
    }
    
}
