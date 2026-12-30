//
//  DepictionView.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit

internal class DepictionView: UIView {
    
    nonisolated static let horizontalMargin: CGFloat = 16
    
    internal let context: DepictionContext
    
    internal var hasNaturalWidth: Bool { false }
    
    internal var hasHorizontalMargins: Bool { true }
    
    internal init(context: DepictionContext) {
        self.context = context
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        tintColor = context.tintColor
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let view = super.hitTest(point, with: event)
        let isEmptySpace = view === self
        return isEmptySpace ? nil : view
    }
    
}
