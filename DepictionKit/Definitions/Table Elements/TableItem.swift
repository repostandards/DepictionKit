//
//  TableItem.swift
//  DepictionKit
//
//  Created by Amy While on 26/11/2022.
//

import Foundation

public struct TableItem: TableElementProperties {
    
    let title: String
    
    let text: String
    
    public init(title: String, text: String) {
        self.title = title
        self.text = text
    }
    
}
