//
//  StackViewProperties.swift
//  DepictionKit
//
//  Created by Amy While on 26/11/2022.
//

import Foundation

public struct StackViewProperties: ViewProperties {
    
    let children: [View]
    
    let orientation: Orientation
    
    let columns_on_pad: Bool
    
    let scrolling_item_width: Double?
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.children = try container.decode([View].self, forKey: .children)
        self.orientation = try container.decodeIfPresent(Orientation.self, forKey: .orientation) ?? .vertical
        self.columns_on_pad = try container.decodeIfPresent(Bool.self, forKey: .columns_on_pad) ?? false
        self.scrolling_item_width = try container.decodeIfPresent(Double.self, forKey: .scrolling_item_width)
    }
    
    public init(children: [View], orientation: Orientation = .vertical, columns_on_pad: Bool = false, scrolling_item_width: Double? = nil) {
        self.children = children
        self.orientation = orientation
        self.columns_on_pad = columns_on_pad
        self.scrolling_item_width = scrolling_item_width
    }
    
}
