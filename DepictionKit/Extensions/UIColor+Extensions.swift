//
//  UIColor+Extensions.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit

extension UIColor {
    
    public convenience init?(hex: String) {
        var hex = hex
        if hex.first == "#" {
            hex.removeFirst()
        }
        if hex.count == 6 {
            hex += "ff"
        }
        guard hex.count == 8,
              hex.allSatisfy(\.isHexDigit),
              let hexNumber = UInt32(hex, radix: 16) else { return nil }
        self.init(red: CGFloat((hexNumber & 0xff000000) >> 24) / 255,
                  green: CGFloat((hexNumber & 0x00ff0000) >> 16) / 255,
                  blue: CGFloat((hexNumber & 0x0000ff00) >> 8) / 255,
                  alpha: CGFloat(hexNumber & 0x000000ff) / 255)
    }
    
    public var hex: String {
        let (red, green, blue, alpha) = components
        let channels = [red, green, blue, alpha].map { UInt8((min(max($0, 0), 1) * 255).rounded()) }
        return channels.map { String(format: "%02X", $0) }.joined()
    }
    
    internal var cssString: String {
        let (red, green, blue, alpha) = components
        return String(format: "rgba(%.0f, %.0f, %.0f, %.2f)", red * 255, green * 255, blue * 255, alpha)
    }
    
    internal func cssString(for style: UIUserInterfaceStyle) -> String {
        resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).cssString
    }
    
    // swiftlint:disable:next large_tuple
    private var components: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        var red = CGFloat(0)
        var green = CGFloat(0)
        var blue = CGFloat(0)
        var alpha = CGFloat(0)
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return (red, green, blue, alpha)
    }
    
}
