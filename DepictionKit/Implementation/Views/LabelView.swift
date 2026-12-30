//
//  LabelView.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit

internal final class LabelView: DepictionView {
    
    struct Style {
        var font: UIFont
        var color: UIColor
        var alignment: Alignment = .left
        var insets = UIEdgeInsets(top: 0, left: DepictionView.horizontalMargin, bottom: 0, right: DepictionView.horizontalMargin)
        var minimumTextHeight: CGFloat = 0
        var wraps = true
        var isHeading = false
    }
    
    init(text: String, style: Style, context: DepictionContext) {
        super.init(context: context)
        
        let label = UILabel()
        label.text = text
        label.font = style.font
        label.textColor = style.color
        label.textAlignment = style.alignment.textAlignment
        if style.wraps {
            label.numberOfLines = 0
        } else {
            label.numberOfLines = 1
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.3
            label.baselineAdjustment = .alignCenters
        }
        if style.isHeading {
            label.accessibilityTraits.insert(.header)
        }
        label.setContentHuggingPriority(.defaultHigh, for: .vertical)
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        addSubview(label)
        label.pinEdges(to: self, insets: style.insets)
        label.heightAnchor.constraint(greaterThanOrEqualToConstant: style.minimumTextHeight).isActive = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
