//
//  NativeDepictionTheme.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit

/// An object passed into `NativeDepictionView` that represents the theme of the parent application.
/// If parameters change you should make a new theme object and pass that into the view, instead of modifying an existing object.
/// It is recommended to use UIColors with dynamic providers for these properties to maximise performance
public final class NativeDepictionTheme: Sendable {
    
    internal let textColor: UIColor
    internal let separatorColor: UIColor
    internal let tintColor: UIColor
    internal let darkMode: Bool?
    
    /// Create a theme object to be used in `NativeDepictionView`
    /// - Parameters:
    ///   - textColor: This is the color that will be used to render text in the depiction
    ///   - separatorColor: The fill color for separator objects
    ///   - tintColor: The tint color for depictions that don't have their own
    ///   - darkMode: If the parent application is currently in an overriden darkmode. Leave this property nil if you wish to rely on the UITraitCollection
    public init(textColor: UIColor, separatorColor: UIColor, tintColor: UIColor = .systemBlue, darkMode: Bool? = nil) {
        self.textColor = textColor
        self.separatorColor = separatorColor
        self.tintColor = tintColor
        self.darkMode = darkMode
    }
    
    internal var secondaryTextColor: UIColor {
        textColor.withDynamicAlpha(0.6)
    }
    
    internal var cardColor: UIColor {
        textColor.withDynamicAlpha(0.06)
    }
    
    internal var interfaceStyle: UIUserInterfaceStyle {
        switch darkMode {
        case true?: return .dark
        case false?: return .light
        case nil: return .unspecified
        }
    }
    
}

private extension UIColor {
    
    func withDynamicAlpha(_ alpha: CGFloat) -> UIColor {
        UIColor { self.resolvedColor(with: $0).withAlphaComponent(alpha) }
    }
    
}
