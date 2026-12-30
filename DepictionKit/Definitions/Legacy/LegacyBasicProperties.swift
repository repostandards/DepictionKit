import Foundation

struct LegacyTableTextProperties: LegacyViewProperties {
    
    static let className = "DepictionTableTextView"
    
    let title: String
    let text: String
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        title = try values.require(values.string("title"), "title")
        text = try values.require(values.string("text"), "text")
    }
    
}

struct LegacyTableButtonProperties: LegacyViewProperties {
    
    static let className = "DepictionTableButtonView"
    
    let title: String
    let action: String
    let backupAction: String?
    let openExternal: Bool
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        title = try values.require(values.string("title"), "title")
        action = try values.require(values.string("action"), "action")
        backupAction = values.string("backupAction")
        openExternal = values.bool("openExternal") ?? false
    }
    
}

struct LegacySeparatorProperties: LegacyViewProperties {
    
    static let className = "DepictionSeparatorView"
    
}

struct LegacySpacerProperties: LegacyViewProperties {
    
    static let className = "DepictionSpacerView"
    
    let spacing: Double
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        spacing = max(try values.require(values.number("spacing"), "spacing"), 0)
    }
    
}

struct LegacyRatingProperties: LegacyViewProperties {
    
    static let className = "DepictionRatingView"
    
    let rating: Double
    let alignment: LegacyAlignment
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        rating = min(max(try values.require(values.number("rating"), "rating"), 0), 5)
        alignment = values.alignment()
    }
    
}

struct LegacyReviewProperties: LegacyViewProperties {
    
    static let className = "DepictionReviewView"
    
    let title: String
    let author: String
    let markdown: String
    let rating: Double?
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        title = try values.require(values.string("title"), "title")
        author = try values.require(values.string("author"), "author")
        markdown = try values.require(values.string("markdown"), "markdown")
        rating = values.number("rating").map { min(max($0, 0), 5) }
    }
    
}
