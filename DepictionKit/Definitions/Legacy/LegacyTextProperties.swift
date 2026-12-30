import Foundation

struct LegacyHeaderProperties: LegacyViewProperties {
    
    static let className = "DepictionHeaderView"
    
    let title: String
    let useMargins: Bool
    let useBottomMargin: Bool
    let useBoldText: Bool
    let alignment: LegacyAlignment
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        title = try values.require(values.string("title"), "title")
        useMargins = values.bool("useMargins") ?? true
        useBottomMargin = values.bool("useBottomMargin") ?? true
        useBoldText = values.bool("useBoldText") ?? true
        alignment = values.alignment()
    }
    
}

struct LegacySubheaderProperties: LegacyViewProperties {
    
    static let className = "DepictionSubheaderView"
    
    let title: String
    let useMargins: Bool
    let useBottomMargin: Bool
    let useBoldText: Bool
    let alignment: LegacyAlignment
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        title = try values.require(values.string("title"), "title")
        useMargins = values.bool("useMargins") ?? true
        useBottomMargin = values.bool("useBottomMargin") ?? true
        useBoldText = values.bool("useBoldText") ?? false
        alignment = values.alignment()
    }
    
}

struct LegacyLabelProperties: LegacyViewProperties {
    
    static let className = "DepictionLabelView"
    
    let text: String
    let margins: LegacyInsets?
    let useMargins: Bool
    let usePadding: Bool
    let fontWeight: String?
    let fontSize: Double
    let textColor: LegacyColor?
    let alignment: LegacyAlignment
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        text = try values.require(values.string("text"), "text")
        margins = values.value("margins")
        useMargins = values.bool("useMargins") ?? true
        usePadding = values.bool("usePadding") ?? true
        fontWeight = values.string("fontWeight")
        fontSize = values.number("fontSize") ?? 14
        textColor = values.color("textColor")
        alignment = values.alignment()
    }
    
}

struct LegacyMarkdownProperties: LegacyViewProperties {
    
    static let className = "DepictionMarkdownView"
    
    let markdown: String
    let useSpacing: Bool
    let useMargins: Bool
    let useRawFormat: Bool
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        markdown = try values.require(values.string("markdown"), "markdown")
        useSpacing = values.bool("useSpacing") ?? true
        useMargins = values.bool("useMargins") ?? true
        useRawFormat = values.bool("useRawFormat") ?? false
    }
    
}
