//
//  UIView+Extensions.swift
//  DepictionKit
//
//  Created by Andromeda on 02/08/2021.
//

import UIKit

internal extension UIView {
    
    func heightToWidthRatioConstraint(_ ratio: CGFloat) -> NSLayoutConstraint {
        NSLayoutConstraint(item: self,
                           attribute: .height,
                           relatedBy: .equal,
                           toItem: self,
                           attribute: .width,
                           multiplier: ratio,
                           constant: 0)
    }
    
    func pinEdges(to view: UIView, insets: UIEdgeInsets = .zero) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: view.topAnchor, constant: insets.top),
            leftAnchor.constraint(equalTo: view.leftAnchor, constant: insets.left),
            view.bottomAnchor.constraint(equalTo: bottomAnchor, constant: insets.bottom),
            view.rightAnchor.constraint(equalTo: rightAnchor, constant: insets.right)
        ])
    }
    
    func align(_ alignment: Alignment, in view: UIView, inset: CGFloat) {
        translatesAutoresizingMaskIntoConstraints = false
        let containerHugsView = view.widthAnchor.constraint(equalTo: widthAnchor, constant: inset * 2).priority(.aboveTextHugging)
        
        let position: NSLayoutConstraint
        switch alignment {
        case .left: position = leftAnchor.constraint(equalTo: view.leftAnchor, constant: inset)
        case .center: position = centerXAnchor.constraint(equalTo: view.centerXAnchor)
        case .right: position = view.rightAnchor.constraint(equalTo: rightAnchor, constant: inset)
        }
        NSLayoutConstraint.activate([
            leftAnchor.constraint(greaterThanOrEqualTo: view.leftAnchor, constant: inset),
            view.rightAnchor.constraint(greaterThanOrEqualTo: rightAnchor, constant: inset),
            position,
            containerHugsView
        ])
    }
    
    func ignoreIntrinsicContentSize() {
        for axis in [NSLayoutConstraint.Axis.horizontal, .vertical] {
            setContentHuggingPriority(.fittingSizeLevel, for: axis)
            setContentCompressionResistancePriority(.fittingSizeLevel, for: axis)
        }
    }
    
    var nearestViewController: UIViewController? {
        var responder: UIResponder? = self
        while let current = responder {
            if let viewController = current as? UIViewController {
                return viewController
            }
            responder = current.next
        }
        return nil
    }
    
}

internal extension UILayoutPriority {
    
    static let almostRequired = UILayoutPriority.required - 1
    static let mediaWidth = UILayoutPriority.defaultHigh
    static let aboveMediaWidth = mediaWidth + 1
    static let aboveTextHugging = UILayoutPriority.defaultLow + 1
    static let unlessThereIsContent = UILayoutPriority(1)
    
}

internal extension NSLayoutConstraint {
    
    func priority(_ priority: UILayoutPriority) -> NSLayoutConstraint {
        self.priority = priority
        return self
    }
    
}

internal extension MediaSize {
    
    var heightToWidthRatio: CGFloat? {
        guard width > 0, height > 0, (height / width).isFinite else { return nil }
        return CGFloat(height / width)
    }
    
}
