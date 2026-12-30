//
//  ImageView.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit

internal final class ImageView: DepictionView {
    
    struct Style {
        var size: MediaSize
        var cornerRadius: Double
        var alignment: Alignment
        var inset = DepictionView.horizontalMargin
        var contentMode = UIView.ContentMode.scaleAspectFit
        
        func displaySize(availableWidth: CGFloat) -> CGSize {
            let availableWidth = availableWidth - inset * 2
            let width = CGFloat(size.width)
            let height = CGFloat(size.height)
            if size.heightToWidthRatio != nil {
                let shrinkage = min(1, availableWidth / width)
                return CGSize(width: width * shrinkage, height: height * shrinkage)
            }
            return CGSize(width: width > 0 ? min(width, availableWidth) : availableWidth,
                          height: height > 0 ? height : .infinity)
        }
    }
    
    private let imageView: DownsampledImageView
    private let size: MediaSize
    private var heightUntilImageLoads: NSLayoutConstraint?
    
    override var hasNaturalWidth: Bool { size.width > 0 }
    
    init(url: URL, altText: String, style: Style, context: DepictionContext) {
        self.size = style.size
        self.imageView = DownsampledImageView(url: url, context: context) {
            style.displaySize(availableWidth: context.host?.availableWidth ?? 0)
        }
        super.init(context: context)
        
        let hasRatioOfImage = size.heightToWidthRatio == nil
        imageView.contentMode = hasRatioOfImage ? .scaleAspectFit : style.contentMode
        imageView.clipsToBounds = true
        imageView.layer.cornerCurve = .continuous
        imageView.layer.cornerRadius = CGFloat(style.cornerRadius)
        imageView.isAccessibilityElement = !altText.isEmpty
        imageView.accessibilityLabel = altText
        imageView.accessibilityTraits = .image
        imageView.accessibilityIgnoresInvertColors = true
        
        addSubview(imageView)
        imageView.align(style.alignment, in: self, inset: style.inset)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        if size.width > 0 {
            imageView.widthAnchor.constraint(equalToConstant: CGFloat(size.width)).priority(.mediaWidth).isActive = true
        }
        if let heightToWidthRatio = size.heightToWidthRatio {
            imageView.heightToWidthRatioConstraint(heightToWidthRatio).isActive = true
        } else {
            let height = imageView.heightAnchor.constraint(equalToConstant: CGFloat(max(size.height, 0)))
            height.isActive = true
            heightUntilImageLoads = height
        }
        
        imageView.onLoad = { [weak self] image in
            self?.adoptRatioIfNeeded(of: image)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func adoptRatioIfNeeded(of image: UIImage) {
        guard let heightUntilImageLoads,
              let heightToWidthRatio = MediaSize(width: Double(image.size.width), height: Double(image.size.height)).heightToWidthRatio else { return }
        self.heightUntilImageLoads = nil
        heightUntilImageLoads.isActive = false
        if size.height > 0 {
            imageView.widthAnchor.constraint(equalToConstant: CGFloat(size.height) / heightToWidthRatio).priority(.mediaWidth).isActive = true
        }
        imageView.heightToWidthRatioConstraint(heightToWidthRatio).isActive = true
    }
    
}
