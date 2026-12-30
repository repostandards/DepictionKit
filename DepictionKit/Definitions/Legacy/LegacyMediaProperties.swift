import Foundation

struct LegacyImageProperties: LegacyViewProperties {
    
    static let className = "DepictionImageView"
    
    let url: URL
    let width: Double
    let height: Double
    let cornerRadius: Double
    let alignment: LegacyAlignment
    let xPadding: Double
    let horizontalPadding: Double
    let accessibilityText: String?
    
    private enum CodingKeys: String, CodingKey {
        case url = "URL"
        case width, height, cornerRadius, alignment, xPadding, horizontalPadding, accessibilityText
    }
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        url = try values.require(values.url("URL"), "URL")
        width = max(values.number("width") ?? 0, 0)
        height = max(values.number("height") ?? 0, 0)
        _ = try values.require(width > 0 || height > 0 ? true : nil, "width")
        cornerRadius = values.number("cornerRadius") ?? 0
        alignment = values.alignment()
        xPadding = values.number("xPadding") ?? 0
        horizontalPadding = values.number("horizontalPadding") ?? 0
        accessibilityText = values.string("accessibilityText")
    }
    
}

struct LegacyScreenshot: Codable, Sendable {
    
    let url: URL
    let accessibilityText: String
    let video: Bool
    let fullSizeURL: URL?
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        url = try values.require(values.url("url"), "url")
        accessibilityText = values.string("accessibilityText") ?? ""
        video = values.bool("video") ?? false
        fullSizeURL = values.url("fullSizeURL")
    }
    
}

struct LegacyScreenshotsProperties: LegacyViewProperties {
    
    static let className = "DepictionScreenshotsView"
    
    struct Content: Codable, Sendable {
        
        let itemSize: LegacySize
        let itemCornerRadius: Double
        let screenshots: [LegacyScreenshot]
        
        init(from decoder: Decoder) throws {
            let values = try LenientLegacyValues(decoder)
            itemSize = try values.require(values.value("itemSize"), "itemSize")
            itemCornerRadius = values.number("itemCornerRadius") ?? 0
            screenshots = try values.require(values.list("screenshots"), "screenshots")
        }
        
    }
    
    let contentForAnyDevice: Content?
    let iphone: Content?
    let ipad: Content?
    
    private enum CodingKeys: String, CodingKey {
        case iphone, ipad
    }
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        iphone = values.value("iphone")
        ipad = values.value("ipad")
        do {
            contentForAnyDevice = try Content(from: decoder)
        } catch {
            guard iphone != nil || ipad != nil else { throw error }
            contentForAnyDevice = nil
        }
    }
    
    func encode(to encoder: Encoder) throws {
        try contentForAnyDevice?.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(iphone, forKey: .iphone)
        try container.encodeIfPresent(ipad, forKey: .ipad)
    }
    
}

struct LegacyVideoProperties: LegacyViewProperties {
    
    static let className = "DepictionVideoView"
    
    let url: URL
    let width: Double
    let height: Double
    let cornerRadius: Double
    let alignment: LegacyAlignment
    let autoplay: Bool
    let loop: Bool
    let showPlaybackControls: Bool
    
    private enum CodingKeys: String, CodingKey {
        case url = "URL"
        case width, height, cornerRadius, alignment, autoplay, loop, showPlaybackControls
    }
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        url = try values.require(values.url("URL"), "URL")
        width = try values.require(values.number("width"), "width")
        height = try values.require(values.number("height"), "height")
        cornerRadius = values.number("cornerRadius") ?? 0
        alignment = values.alignment()
        autoplay = values.bool("autoplay") ?? false
        loop = values.bool("loop") ?? false
        showPlaybackControls = values.bool("showPlaybackControls") ?? true
    }
    
}

struct LegacyWebProperties: LegacyViewProperties {
    
    static let className = "DepictionWebView"
    
    private static let allowedDomains = ["youtube.com", "youtube-nocookie.com", "vimeo.com"]
    
    let url: URL
    let width: Double
    let height: Double
    let cornerRadius: Double
    let alignment: LegacyAlignment
    
    private enum CodingKeys: String, CodingKey {
        case url = "URL"
        case width, height, cornerRadius, alignment
    }
    
    init(from decoder: Decoder) throws {
        let values = try LenientLegacyValues(decoder)
        url = try values.require(values.url("URL"), "URL")
        let host = url.host?.lowercased() ?? ""
        guard Self.allowedDomains.contains(where: { host == $0 || host.hasSuffix(".\($0)") }) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Embedding \"\(host)\" is not allowed"))
        }
        width = try values.require(values.number("width"), "width")
        height = try values.require(values.number("height"), "height")
        cornerRadius = values.number("cornerRadius") ?? 0
        alignment = values.alignment()
    }
    
}
