//
//  View.swift
//  DepictionKit
//
//  Created by Amy While on 26/11/2022.
//

import Foundation

public struct View: Codable, Sendable {
    
    let name: String
    
    let properties: any ViewProperties
    
    enum CodingKeys: String, CodingKey {
        case name
        case properties
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if !container.contains(.name),
           let legacy = try LegacyViewDecoder.decodePropertiesIfLegacy(from: decoder) {
            self.name = Swift.type(of: legacy).className
            self.properties = legacy
            return
        }
        self.name = try container.decode(String.self, forKey: .name)
        let type: any ViewProperties.Type
        switch name {
        case "HeadingView": type = HeadingViewProperties.self
        case "TextView": type = TextViewProperties.self
        case "VideoView": type = VideoViewProperties.self
        case "ImageView": type = ImageViewProperties.self
        case "ScreenshotsView": type = ScreenshotsViewProperties.self
        case "TableView": type = TableViewProperties.self
        case "Button": type = ButtonProperties.self
        case "Separator": type = SeparatorProperties.self
        case "Spacer": type = SpacerProperties.self
        case "TabView": type = TabViewProperties.self
        case "StackView": type = StackViewProperties.self
        case "Rating": type = RatingProperties.self
        case "Review": type = ReviewProperties.self
        default: throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                         debugDescription: "The view \"\(name)\" is not implemented in this version."))
        }
        self.properties = try container.decode(type, forKey: .properties)
    }
    
    public init(name: String, properties: any ViewProperties) {
        self.name = name
        self.properties = properties
    }
    
    public func encode(to encoder: Encoder) throws {
        if properties is any LegacyViewProperties {
            try properties.encode(to: encoder)
            var container = encoder.container(keyedBy: LegacyKey.self)
            try container.encode(name, forKey: "class")
            return
        }
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(properties, forKey: .properties)
        try container.encode(name, forKey: .name)
    }
    
}
