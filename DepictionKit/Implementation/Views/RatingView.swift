import UIKit

internal final class RatingView: DepictionView {
    
    struct Style {
        var color: UIColor
        var starSize: CGFloat = 20
        var spacing: CGFloat = 2.5
        var alignment: Alignment
        var insets = UIEdgeInsets(top: 5, left: DepictionView.horizontalMargin, bottom: 5, right: DepictionView.horizontalMargin)
    }
    
    private static let starCount = 5
    
    override var hasNaturalWidth: Bool { true }
    
    init(rating: Double, style: Style, context: DepictionContext) {
        super.init(context: context)
        let rating = min(max(rating, 0), Double(Self.starCount))
        
        let empty = Self.makeStars(color: style.color.withAlphaComponent(0.25), style: style)
        let filled = Self.makeStars(color: style.color, style: style)
        let clip = UIView()
        clip.clipsToBounds = true
        clip.translatesAutoresizingMaskIntoConstraints = false
        clip.addSubview(filled)
        addSubview(empty)
        addSubview(clip)
        
        let fullStars = rating.rounded(.down)
        let filledWidth = CGFloat(fullStars) * (style.starSize + style.spacing) + CGFloat(rating - fullStars) * style.starSize
        empty.align(style.alignment, in: self, inset: style.insets.left)
        NSLayoutConstraint.activate([
            empty.topAnchor.constraint(equalTo: topAnchor, constant: style.insets.top),
            bottomAnchor.constraint(equalTo: empty.bottomAnchor, constant: style.insets.bottom),
            clip.leftAnchor.constraint(equalTo: empty.leftAnchor),
            clip.topAnchor.constraint(equalTo: empty.topAnchor),
            clip.bottomAnchor.constraint(equalTo: empty.bottomAnchor),
            clip.widthAnchor.constraint(equalToConstant: filledWidth),
            filled.leftAnchor.constraint(equalTo: clip.leftAnchor),
            filled.topAnchor.constraint(equalTo: clip.topAnchor)
        ])
        
        isAccessibilityElement = true
        accessibilityTraits = .image
        accessibilityLabel = String(format: "%g / %d", rating, Self.starCount)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private static func makeStars(color: UIColor, style: Style) -> UIView {
        let stars = (0..<starCount).map { _ -> UIView in
            let star = UIImageView(image: UIImage(systemName: "star.fill"))
            star.contentMode = .scaleAspectFit
            star.tintColor = color
            star.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                star.widthAnchor.constraint(equalToConstant: style.starSize),
                star.heightAnchor.constraint(equalToConstant: style.starSize)
            ])
            return star
        }
        let stackView = UIStackView(arrangedSubviews: stars)
        stackView.spacing = style.spacing
        stackView.semanticContentAttribute = .forceLeftToRight
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }
    
}
