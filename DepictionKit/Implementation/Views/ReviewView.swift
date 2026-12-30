import UIKit

internal final class ReviewView: DepictionView {
    
    init(title: String, author: String?, rating: Double?, ratingColor: UIColor, content: TextView.Content, context: DepictionContext) {
        super.init(context: context)
        let theme = context.theme
        let noInsets = UIEdgeInsets.zero
        
        var heading: [UIView] = [
            LabelView(text: title,
                      style: .init(font: .systemFont(ofSize: 15, weight: .semibold), color: theme.textColor, insets: noInsets, isHeading: true),
                      context: context)
        ]
        if let author, !author.isEmpty {
            heading.append(LabelView(text: String(format: NSLocalizedString("by %@", comment: "Author of a review"), author),
                                     style: .init(font: .systemFont(ofSize: 14), color: theme.secondaryTextColor, insets: noInsets),
                                     context: context))
        }
        let headingStack = UIStackView(arrangedSubviews: heading)
        headingStack.axis = .vertical
        headingStack.spacing = 2
        
        let header = UIStackView(arrangedSubviews: [headingStack])
        header.spacing = 8
        header.alignment = .top
        if let rating {
            let style = RatingView.Style(color: ratingColor, starSize: 16, spacing: 1, alignment: .right, insets: noInsets)
            let ratingView = RatingView(rating: rating, style: style, context: context)
            ratingView.setContentHuggingPriority(.required, for: .horizontal)
            ratingView.widthAnchor.constraint(equalToConstant: 84).isActive = true
            header.addArrangedSubview(ratingView)
        }
        
        let stackView = UIStackView(arrangedSubviews: [header, TextView(content: content, insets: noInsets, context: context)])
        stackView.axis = .vertical
        stackView.spacing = 8
        
        let card = UIView()
        card.backgroundColor = theme.cardColor
        card.layer.cornerRadius = 10
        card.layer.cornerCurve = .continuous
        addSubview(card)
        card.pinEdges(to: self, insets: UIEdgeInsets(top: 8, left: Self.horizontalMargin, bottom: 8, right: Self.horizontalMargin))
        card.addSubview(stackView)
        stackView.pinEdges(to: card, insets: UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12))
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
