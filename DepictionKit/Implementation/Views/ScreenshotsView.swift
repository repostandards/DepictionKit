import UIKit

internal struct ScreenshotItem {
    let url: URL
    let altText: String
    var isVideo = false
    var fullSizeURL: URL?
}

internal final class ScreenshotsView: DepictionView {
    
    static let defaultItemSize = CGSize(width: 160, height: 346)
    
    override var hasHorizontalMargins: Bool { false }
    
    private let items: [ScreenshotItem]
    private let itemSize: CGSize
    private let cornerRadius: CGFloat
    
    init(items: [ScreenshotItem], itemSize: CGSize = ScreenshotsView.defaultItemSize, cornerRadius: Double, context: DepictionContext) {
        self.items = items
        self.itemSize = itemSize
        self.cornerRadius = CGFloat(max(cornerRadius, 0))
        super.init(context: context)
        guard !items.isEmpty else {
            heightAnchor.constraint(equalToConstant: 0).isActive = true
            return
        }
        
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.decelerationRate = .fast
        scrollView.scrollsToTop = false
        scrollView.contentInsetAdjustmentBehavior = .never
        addSubview(scrollView)
        scrollView.pinEdges(to: self)
        
        let stackView = UIStackView()
        stackView.spacing = Self.horizontalMargin
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        let contentView = UIView()
        contentView.addSubview(stackView)
        scrollView.addSubview(contentView)
        contentView.pinEdges(to: scrollView)
        NSLayoutConstraint.activate([
            scrollView.heightAnchor.constraint(equalTo: stackView.heightAnchor, constant: Self.horizontalMargin * 2),
            contentView.heightAnchor.constraint(equalTo: scrollView.heightAnchor),
            contentView.widthAnchor.constraint(greaterThanOrEqualTo: scrollView.widthAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor).priority(.defaultLow),
            stackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stackView.leftAnchor.constraint(greaterThanOrEqualTo: contentView.leftAnchor, constant: Self.horizontalMargin)
        ])
        
        for (index, item) in items.enumerated() {
            let view = makeItemView(item, index: index)
            stackView.addArrangedSubview(view)
            NSLayoutConstraint.activate([
                view.heightAnchor.constraint(lessThanOrEqualToConstant: itemSize.height),
                view.heightAnchor.constraint(equalToConstant: itemSize.height).priority(.defaultHigh),
                view.widthAnchor.constraint(lessThanOrEqualTo: scrollView.widthAnchor, constant: -Self.horizontalMargin * 2)
            ])
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func makeItemView(_ item: ScreenshotItem, index: Int) -> UIView {
        let heightToWidthRatio = itemSize.height / itemSize.width
        if item.isVideo {
            let player = VideoPlayerView(url: item.url, autoplay: .disabled, showsControls: true)
            player.clipsToBounds = true
            player.layer.cornerRadius = cornerRadius
            player.layer.cornerCurve = .continuous
            player.translatesAutoresizingMaskIntoConstraints = false
            player.heightToWidthRatioConstraint(heightToWidthRatio).isActive = true
            return player
        }
        let control = HighlightingControl()
        control.tag = index
        control.addTarget(self, action: #selector(screenshotPressed), for: .touchUpInside)
        control.isAccessibilityElement = true
        control.accessibilityTraits = [.button, .image]
        control.accessibilityLabel = item.altText.isEmpty ? NSLocalizedString("Screenshot", comment: "") : item.altText
        let maximumHeight = itemSize.height
        let imageView = ScreenshotImageView(url: item.url,
                                            placeholderHeightToWidthRatio: heightToWidthRatio,
                                            cornerRadius: cornerRadius,
                                            context: context) { [context] in
            CGSize(width: (context.host?.availableWidth ?? 0) - Self.horizontalMargin * 2, height: maximumHeight)
        }
        imageView.isUserInteractionEnabled = false
        control.addSubview(imageView)
        imageView.pinEdges(to: control)
        return control
    }
    
    @objc private func screenshotPressed(_ sender: UIControl) {
        let viewController = ScreenshotsViewController(items: items, selectedIndex: sender.tag, cornerRadius: cornerRadius, context: context)
        context.host?.present(UINavigationController(rootViewController: viewController))
    }
    
}

internal final class ScreenshotImageView: DownsampledImageView {
    
    private var heightToWidthRatio: NSLayoutConstraint?
    
    init(url: URL,
         placeholderHeightToWidthRatio: CGFloat,
         cornerRadius: CGFloat,
         context: DepictionContext,
         maximumDisplaySize: @escaping () -> CGSize) {
        super.init(url: url, context: context, maximumDisplaySize: maximumDisplaySize)
        contentMode = .scaleAspectFit
        backgroundColor = context.theme.cardColor
        clipsToBounds = true
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous
        accessibilityIgnoresInvertColors = true
        setHeightToWidthRatio(placeholderHeightToWidthRatio)
        
        onLoad = { [weak self] image in
            self?.replacePlaceholder(with: image)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func replacePlaceholder(with image: UIImage) {
        backgroundColor = .clear
        if let ratio = MediaSize(width: Double(image.size.width), height: Double(image.size.height)).heightToWidthRatio {
            setHeightToWidthRatio(ratio)
        }
    }
    
    private func setHeightToWidthRatio(_ ratio: CGFloat) {
        heightToWidthRatio?.isActive = false
        let constraint = heightToWidthRatioConstraint(ratio)
        constraint.isActive = true
        heightToWidthRatio = constraint
    }
    
}
