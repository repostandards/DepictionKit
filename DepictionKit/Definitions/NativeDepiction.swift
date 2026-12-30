//
//  NativeDepiction.swift
//  DepictionKit
//
//  Created by Amy While on 26/11/2022.
//

import Foundation

public final class NativeDepiction: Codable, Sendable {
    
    public let tint_color: Color?
    
    public let header_image: URL?
    
    public let min_sileo_version: String?
    
    public let is_sileo_format: Bool
    
    let children: [View]
    
    private enum CodingKeys: String, CodingKey {
        case tint_color
        case children
    }
    
    private static let legacyClass: LegacyKey = "class"
    private static let legacyTint: LegacyKey = "tintColor"
    private static let legacyHeader: LegacyKey = "headerImage"
    private static let legacyMinVersion: LegacyKey = "minVersion"
    
    public init(tint_color: Color?, children: [View]) {
        self.tint_color = tint_color
        self.children = children
        self.header_image = nil
        self.min_sileo_version = nil
        self.is_sileo_format = false
    }
    
    public init(from decoder: Decoder) throws {
        let legacy = try LenientLegacyValues(decoder)
        if legacy.string(Self.legacyClass) != nil {
            self.tint_color = legacy.color(Self.legacyTint)?.color
            self.header_image = legacy.url(Self.legacyHeader)
            self.min_sileo_version = legacy.string(Self.legacyMinVersion)
            self.is_sileo_format = true
            self.children = [try View(from: decoder)]
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.tint_color = try container.decodeIfPresent(Color.self, forKey: .tint_color)
        self.children = try container.decode([View].self, forKey: .children)
        self.header_image = nil
        self.min_sileo_version = nil
        self.is_sileo_format = false
    }
    
    public func encode(to encoder: Encoder) throws {
        if is_sileo_format, let root = children.first {
            try root.encode(to: encoder)
            var container = encoder.container(keyedBy: LegacyKey.self)
            try container.encodeIfPresent((tint_color?.light_theme.hex).map { "#" + $0 }, forKey: Self.legacyTint)
            try container.encodeIfPresent(header_image, forKey: Self.legacyHeader)
            try container.encodeIfPresent(min_sileo_version, forKey: Self.legacyMinVersion)
            return
        }
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(tint_color, forKey: .tint_color)
        try container.encode(children, forKey: .children)
    }
    
}
