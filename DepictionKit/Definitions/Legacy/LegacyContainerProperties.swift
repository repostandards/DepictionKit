import Foundation

struct LegacyStackProperties: LegacyViewProperties {
    
    static let className = "DepictionStackView"
    
    enum Orientation: String, Codable, Sendable {
        case portrait
        case landscape
    }
    
    let views: [View]
    let orientation: Orientation
    let xPadding: Double
    let backgroundColor: LegacyColor?
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        views = try values.require(values.list("views"), "views")
        orientation = values.value("orientation") ?? .portrait
        xPadding = values.number("xPadding") ?? 0
        backgroundColor = values.color("backgroundColor")
    }
    
}

struct LegacyAutoStackProperties: LegacyViewProperties {
    
    static let className = "DepictionAutoStackView"
    
    struct Item: Codable, Sendable {
        
        let view: View
        let preferredWidth: Double
        
        init(from decoder: Decoder) throws {
            let values = try LenientLegacyValues(decoder)
            preferredWidth = try values.require(values.number("preferredWidth"), "preferredWidth")
            view = try View(from: decoder)
        }
        
        func encode(to encoder: Encoder) throws {
            try view.encode(to: encoder)
            var container = encoder.container(keyedBy: LegacyKey.self)
            try container.encode(preferredWidth, forKey: "preferredWidth")
        }
        
    }
    
    let views: [Item]
    let horizontalSpacing: Double
    let backgroundColor: LegacyColor?
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        views = try values.require(values.list("views"), "views")
        horizontalSpacing = values.number("horizontalSpacing") ?? 0
        backgroundColor = values.color("backgroundColor")
    }
    
}

struct LegacyLayerProperties: LegacyViewProperties {
    
    static let className = "DepictionLayerView"
    
    let views: [View]
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        views = try values.require(values.list("views"), "views")
    }
    
}

struct LegacyTabProperties: LegacyViewProperties {
    
    static let className = "DepictionTabView"
    
    struct Tab: Codable, Sendable {
        
        let tabname: String
        let view: View
        
        init(from decoder: Decoder) throws {
            let values = try LenientLegacyValues(decoder)
            tabname = try values.require(values.string("tabname"), "tabname")
            view = try View(from: decoder)
        }
        
        func encode(to encoder: Encoder) throws {
            try view.encode(to: encoder)
            var container = encoder.container(keyedBy: LegacyKey.self)
            try container.encode(tabname, forKey: "tabname")
        }
        
    }
    
    let tabs: [Tab]
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        tabs = try values.require(values.list("tabs"), "tabs")
    }
    
}

struct LegacyButtonProperties: LegacyViewProperties {
    
    static let className = "DepictionButtonView"
    
    let action: String
    let backupAction: String?
    let openExternal: Bool
    let isLink: Bool
    let yPadding: Double
    let text: String?
    let view: View?
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        action = try values.require(values.string("action"), "action")
        backupAction = values.string("backupAction")
        openExternal = values.bool("openExternal") ?? false
        isLink = values.bool("isLink") ?? false
        yPadding = values.number("yPadding") ?? 0
        text = values.string("text")
        view = values.view("view")
    }
    
}

struct LegacyMinVersionProperties: LegacyViewProperties {
    
    static let className = "DepictionMinVersionForceView"
    
    static let implementedSileoVersion = "2.5.1"
    
    let view: View
    let minVersion: String
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        minVersion = try values.require(values.string("minVersion"), "minVersion")
        guard minVersion.compare(Self.implementedSileoVersion, options: .numeric) != .orderedDescending else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Requires version \(minVersion)"))
        }
        view = try values.require(values.view("view"), "view")
    }
    
}
