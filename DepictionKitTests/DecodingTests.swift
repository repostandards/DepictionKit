import UIKit
import XCTest
@testable import DepictionKit

final class DecodingTests: XCTestCase {
    
    func testFixturesAreValid() throws {
        for fixture in Fixture.allCases {
            XCTAssertNoThrow(try fixture.depiction(), fixture.rawValue)
        }
    }
    
    func testFixturesSurviveEncoding() throws {
        for fixture in Fixture.allCases {
            let depiction = try fixture.depiction()
            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys
            let encoded = try encoder.encode(depiction)
            let decoded = try JSONDecoder().decode(NativeDepiction.self, from: encoded)
            XCTAssertEqual(try encoder.encode(decoded), encoded, fixture.rawValue)
            XCTAssertEqual(decoded.children.flatMap(\.names), depiction.children.flatMap(\.names), fixture.rawValue)
            XCTAssertEqual(decoded.is_sileo_format, depiction.is_sileo_format)
            XCTAssertEqual(decoded.header_image, depiction.header_image)
        }
    }
    
    func testElements() throws {
        let depiction = try Fixture.elements.depiction()
        XCTAssertFalse(depiction.is_sileo_format)
        XCTAssertNil(depiction.header_image)
        XCTAssertEqual(depiction.tint_color?.light_theme.hex, "5856D6FF")
        XCTAssertEqual(depiction.tint_color?.dark_theme.hex, "7D7AFFFF")
        let expected: Set = ["HeadingView", "TextView", "VideoView", "ImageView", "ScreenshotsView", "TableView", "Button",
                             "Separator", "Spacer", "TabView", "StackView", "Rating", "Review"]
        XCTAssertEqual(Set(depiction.children.flatMap(\.names)), expected)
    }
    
    func testDefaults() throws {
        let view: View = try decode(#"{"name": "HeadingView", "properties": {"text": "Title"}}"#)
        let heading = try XCTUnwrap(view.properties as? HeadingViewProperties)
        XCTAssertEqual(heading.level, 1)
        XCTAssertTrue(heading.auto_wrap)
        XCTAssertEqual(heading.font_weight, .semibold)
        XCTAssertEqual(heading.alignment, .left)
        let stack: View = try decode(#"{"name": "StackView", "properties": {"children": []}}"#)
        let stackProperties = try XCTUnwrap(stack.properties as? StackViewProperties)
        XCTAssertEqual(stackProperties.orientation, .vertical)
        XCTAssertFalse(stackProperties.columns_on_pad)
        XCTAssertNil(stackProperties.scrolling_item_width)
    }
    
    func testInvalidDepictionsAreRejected() {
        let invalid = [
            "Not JSON": "nope",
            "Not a dictionary": "[]",
            "Neither format": "{}",
            "Unknown view": ##"{"tint_color": "#fff000", "children": [{"name": "NopeView", "properties": {}}]}"##,
            "Missing property": ##"{"tint_color": "#fff000", "children": [{"name": "HeadingView", "properties": {}}]}"##,
            "Heading level": ##"{"tint_color": "#fff000", "children": [{"name": "HeadingView", "properties": {"text": "", "level": 4}}]}"##,
            "Rating": ##"{"tint_color": "#fff000", "children": [{"name": "Rating", "properties": {"rating": 6}}]}"##,
            "Color": ##"{"tint_color": "#nothex", "children": []}"##,
            "Unknown class": ##"{"class": "DepictionNopeView"}"##,
            "Missing legacy property": ##"{"class": "DepictionStackView"}"##
        ]
        for (name, json) in invalid {
            XCTAssertThrowsError(try decode(json, as: NativeDepiction.self), name)
        }
    }
    
    func testLegacyRoot() throws {
        let depiction = try Fixture.chariz.depiction()
        XCTAssertTrue(depiction.is_sileo_format)
        XCTAssertEqual(depiction.header_image?.absoluteString, "https://example.com/header.png")
        XCTAssertEqual(depiction.min_sileo_version, "0.7.1")
        XCTAssertEqual(depiction.tint_color?.light_theme.hex, "FF4DAFFF")
        XCTAssertNil(try Fixture.havoc.depiction().tint_color)
    }
    
    func testLegacyElements() throws {
        let names = try Fixture.legacyElements.depiction().children.flatMap(\.names)
        let expected: Set = ["DepictionHeaderView", "DepictionSubheaderView", "DepictionLabelView", "DepictionMarkdownView",
                             "DepictionImageView", "DepictionScreenshotsView", "DepictionVideoView", "DepictionWebView",
                             "DepictionStackView", "DepictionAutoStackView", "DepictionLayerView", "DepictionTabView",
                             "DepictionButtonView", "DepictionMinVersionForceView", "DepictionTableTextView",
                             "DepictionTableButtonView", "DepictionSeparatorView", "DepictionSpacerView",
                             "DepictionRatingView", "DepictionReviewView"]
        XCTAssertEqual(Set(names), expected)
        XCTAssertEqual(names.filter { $0 == "DepictionMinVersionForceView" }.count, 1, "Views for a future version should be skipped")
        XCTAssertEqual(names.filter { $0 == "DepictionWebView" }.count, 1, "Sites that aren't allowed should be skipped")
    }
    
    func testLegacyViewsThatCannotBeShownAreSkipped() throws {
        let view: View = try decode("""
        {"class": "DepictionStackView", "views": [
            {"class": "DepictionLabelView", "text": "Valid"},
            {"class": "DepictionLabelView"},
            {"class": "DepictionImageView", "width": 24, "height": 24, "cornerRadius": 4},
            {"class": "FeaturedBannersView"},
            {"title": "No class"},
            "Not a view"
        ]}
        """)
        let stack = try XCTUnwrap(view.properties as? LegacyStackProperties)
        XCTAssertEqual(stack.views.map(\.name), ["DepictionLabelView"])
    }
    
    func testLegacyValuesOfTheWrongTypeAreIgnored() throws {
        let view: View = try decode("""
        {"class": "DepictionLabelView", "text": "Text", "fontSize": "large", "alignment": 7, "useMargins": 0, "textColor": "nope", "margins": 3}
        """)
        let label = try XCTUnwrap(view.properties as? LegacyLabelProperties)
        XCTAssertEqual(label.fontSize, 14)
        XCTAssertEqual(label.alignment, .left)
        XCTAssertFalse(label.useMargins)
        XCTAssertNil(label.textColor)
        XCTAssertNil(label.margins)
    }
    
    func testLegacyGeometry() throws {
        let label: LegacyLabelProperties = try decode(#"{"text": "", "margins": "{2, 32, 4, 15}"}"#)
        XCTAssertEqual(label.margins?.insets, UIEdgeInsets(top: 2, left: 32, bottom: 4, right: 15))
        let screenshots: LegacyScreenshotsProperties = try decode(#"{"itemSize": "{160, 346}", "itemCornerRadius": 8, "screenshots": []}"#)
        XCTAssertEqual(screenshots.contentForAnyDevice?.itemSize.size, CGSize(width: 160, height: 346))
        XCTAssertThrowsError(try decode(#"{"itemSize": "160x346", "screenshots": []}"#, as: LegacyScreenshotsProperties.self))
    }
    
    func testLegacyWebViewsAreLimitedToVideoSites() throws {
        func url(_ url: String) throws -> URL {
            try decode(#"{"URL": "\#(url)", "width": 16, "height": 9}"#, as: LegacyWebProperties.self).url
        }
        XCTAssertNoThrow(try url("https://www.youtube.com/embed/1"))
        XCTAssertNoThrow(try url("https://player.vimeo.com/video/1"))
        XCTAssertThrowsError(try url("https://notyoutube.com/embed/1"))
        XCTAssertThrowsError(try url("https://example.com/youtube.com"))
    }
    
    func testLegacyURLsWithInvalidCharacters() throws {
        let image: LegacyImageProperties = try decode(#"{"URL": " https://example.com/an image.png?a=%20b ", "width": 1, "height": 1}"#)
        XCTAssertEqual(image.url.absoluteString, "https://example.com/an%20image.png?a=%20b")
    }
    
    func testHexColors() {
        XCTAssertEqual(UIColor(hex: "#ff8000")?.hex, "FF8000FF")
        XCTAssertEqual(UIColor(hex: "ff800080")?.hex, "FF800080")
        for invalid in ["", "#fff", "12345z", "+12345", "#1234567"] {
            XCTAssertNil(UIColor(hex: invalid), invalid)
        }
    }
    
    func testCSSColors() {
        let colors = [
            "#f80": "FF8800FF",
            "#f808": "FF880088",
            "#ff8000": "FF8000FF",
            " RebeccaPurple ": "663399FF",
            "transparent": "00000000",
            "rgb(255, 128, 0)": "FF8000FF",
            "rgba(255, 128, 0, 0.5)": "FF800080",
            "rgb(100% 0% 0% / 50%)": "FF000080",
            "hsl(120, 100%, 25%)": "008000FF",
            "hsl(0, 0%, 100%)": "FFFFFFFF",
            "hsla(240deg, 100%, 50%, 1)": "0000FFFF"
        ]
        for (css, hex) in colors {
            XCTAssertEqual(UIColor(css: css)?.hex, hex, css)
        }
        for invalid in ["", "nope", "rgb(1, 2)", "rgb(a, b, c)", "cmyk(1, 2, 3, 4)"] {
            XCTAssertNil(UIColor(css: invalid), invalid)
        }
    }
    
}

private extension View {
    
    var names: [String] {
        let children: [View]
        switch properties {
        case let properties as StackViewProperties: children = properties.children
        case let properties as ButtonProperties: children = properties.children
        case let properties as TabViewProperties: children = properties.tabs.flatMap(\.children)
        case let properties as LegacyStackProperties: children = properties.views
        case let properties as LegacyLayerProperties: children = properties.views
        case let properties as LegacyAutoStackProperties: children = properties.views.map(\.view)
        case let properties as LegacyTabProperties: children = properties.tabs.map(\.view)
        case let properties as LegacyButtonProperties: children = [properties.view].compactMap { $0 }
        case let properties as LegacyMinVersionProperties: children = [properties.view]
        default: children = []
        }
        return [name] + children.flatMap(\.names)
    }
    
}
