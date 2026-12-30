import UIKit

protocol LegacyViewProperties: ViewProperties {
    static var className: String { get }
}

struct LegacyKey: CodingKey, ExpressibleByStringLiteral {
    
    let stringValue: String
    var intValue: Int? { nil }
    
    init(stringValue: String) {
        self.stringValue = stringValue
    }
    
    init?(intValue: Int) {
        return nil
    }
    
    init(stringLiteral value: String) {
        self.stringValue = value
    }
    
}

enum LegacyViewDecoder {
    
    private static let types: [String: any LegacyViewProperties.Type] = {
        let types: [any LegacyViewProperties.Type] = [
            LegacyHeaderProperties.self,
            LegacySubheaderProperties.self,
            LegacyLabelProperties.self,
            LegacyMarkdownProperties.self,
            LegacyImageProperties.self,
            LegacyScreenshotsProperties.self,
            LegacyVideoProperties.self,
            LegacyWebProperties.self,
            LegacyStackProperties.self,
            LegacyAutoStackProperties.self,
            LegacyLayerProperties.self,
            LegacyTabProperties.self,
            LegacyButtonProperties.self,
            LegacyMinVersionProperties.self,
            LegacyTableTextProperties.self,
            LegacyTableButtonProperties.self,
            LegacySeparatorProperties.self,
            LegacySpacerProperties.self,
            LegacyRatingProperties.self,
            LegacyReviewProperties.self
        ]
        return Dictionary(uniqueKeysWithValues: types.map { ($0.className, $0) })
    }()
    
    static func decodePropertiesIfLegacy(from decoder: Decoder) throws -> (any LegacyViewProperties)? {
        guard let className = try LenientLegacyValues(decoder).string("class") else { return nil }
        guard let type = types[className] else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "The view class \"\(className)\" is not implemented in this version."))
        }
        return try type.init(from: decoder)
    }
    
}

struct LenientLegacyValues {
    
    private let container: KeyedDecodingContainer<LegacyKey>
    
    init(_ decoder: Decoder) throws {
        container = try decoder.container(keyedBy: LegacyKey.self)
    }
    
    func value<T: Decodable>(_ key: LegacyKey, as type: T.Type = T.self) -> T? {
        try? container.decode(T.self, forKey: key)
    }
    
    func string(_ key: LegacyKey) -> String? {
        value(key)
    }
    
    func number(_ key: LegacyKey) -> Double? {
        value(key)
    }
    
    func bool(_ key: LegacyKey) -> Bool? {
        value(key) ?? value(key, as: Int.self).map { $0 != 0 }
    }
    
    func color(_ key: LegacyKey) -> LegacyColor? {
        value(key)
    }
    
    func url(_ key: LegacyKey) -> URL? {
        string(key).flatMap(URL.init(escapingInvalidCharactersIn:))
    }
    
    func alignment(_ key: LegacyKey = "alignment") -> LegacyAlignment {
        value(key) ?? .left
    }
    
    func view(_ key: LegacyKey) -> View? {
        value(key)
    }
    
    func list<T: Decodable>(_ key: LegacyKey, of type: T.Type = T.self) -> [T]? {
        value(key, as: ArraySkippingInvalidElements<T>.self)?.elements
    }
    
    func require<T>(_ value: T?, _ key: LegacyKey) throws -> T {
        guard let value else {
            throw DecodingError.keyNotFound(key, .init(codingPath: container.codingPath,
                                                       debugDescription: "Missing or invalid required property \"\(key.stringValue)\""))
        }
        return value
    }
    
}

private struct ArraySkippingInvalidElements<Element: Decodable>: Decodable {
    
    let elements: [Element]
    
    init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        var elements = [Element]()
        while !container.isAtEnd {
            let child = try container.superDecoder()
            if let element = try? Element(from: child) {
                elements.append(element)
            }
        }
        self.elements = elements
    }
    
}

enum LegacyAlignment: Int, Codable, Sendable {
    case left = 0
    case center = 1
    case right = 2
    
    var alignment: Alignment {
        switch self {
        case .left: return .left
        case .center: return .center
        case .right: return .right
        }
    }
}

struct LegacyInsets: Codable, Sendable {
    
    let insets: UIEdgeInsets
    
    init(from decoder: Decoder) throws {
        insets = NSCoder.uiEdgeInsets(for: try decoder.singleValueContainer().decode(String.self))
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(NSCoder.string(for: insets))
    }
    
}

struct LegacySize: Codable, Sendable {
    
    let size: CGSize
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        size = NSCoder.cgSize(for: try container.decode(String.self))
        guard size.width > 0, size.height > 0 else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid size")
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(NSCoder.string(for: size))
    }
    
}

extension URL {
    
    init?(escapingInvalidCharactersIn string: String) {
        let string = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !string.isEmpty else { return nil }
        if let url = URL(string: string) {
            self = url
        } else if let escaped = string.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed.union(.init(charactersIn: "%#"))),
                  let url = URL(string: escaped) {
            self = url
        } else {
            return nil
        }
    }
    
}
