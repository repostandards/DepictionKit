//
//  TableButton.swift
//  DepictionKit
//
//  Created by Amy While on 26/11/2022.
//

import Foundation

public struct TableButton: TableElementProperties {
    
    let text: String
    
    let icon: URL?
    
    let action: String
    
    let external: Bool
    
    let tint_override: Color?
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.text = try container.decode(String.self, forKey: .text)
        self.icon = try container.decodeIfPresent(URL.self, forKey: .icon)
        self.action = try container.decode(String.self, forKey: .action)
        self.external = try container.decodeIfPresent(Bool.self, forKey: .external) ?? false
        self.tint_override = try container.decodeIfPresent(Color.self, forKey: .tint_override)
    }
    
    public init(text: String, icon: URL? = nil, action: String, external: Bool = false, tint_override: Color? = nil) {
        self.text = text
        self.icon = icon
        self.action = action
        self.external = external
        self.tint_override = tint_override
    }
    
}
