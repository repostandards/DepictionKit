import UIKit

internal final class ScrollingRowView: DepictionView {
    
    override var hasHorizontalMargins: Bool { false }
    
    init(children: [View], itemWidth: CGFloat, context: DepictionContext) {
        super.init(context: context)
        let views = children.map { $0.makeView(context: context.inRow(false)) }
        guard !views.isEmpty else {
            heightAnchor.constraint(equalToConstant: 0).isActive = true
            return
        }
        
        let scrollView = RowScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.decelerationRate = .fast
        scrollView.scrollsToTop = false
        scrollView.contentInsetAdjustmentBehavior = .never
        if #available(iOS 26.0, *) {
            for effect in [scrollView.topEdgeEffect, scrollView.leftEdgeEffect, scrollView.bottomEdgeEffect, scrollView.rightEdgeEffect] {
                effect.isHidden = true
            }
        }
        addSubview(scrollView)
        scrollView.pinEdges(to: self)
        
        let stackView = UIStackView(arrangedSubviews: views)
        stackView.alignment = .top
        scrollView.addSubview(stackView)
        stackView.pinEdges(to: scrollView)
        stackView.heightAnchor.constraint(equalTo: scrollView.heightAnchor).isActive = true
        
        for view in views {
            let margins = view.hasHorizontalMargins ? Self.horizontalMargin * 2 : 0
            NSLayoutConstraint.activate([
                view.widthAnchor.constraint(equalToConstant: itemWidth + margins).priority(.defaultHigh),
                view.widthAnchor.constraint(lessThanOrEqualTo: scrollView.widthAnchor)
            ])
        }
        for (view, next) in zip(views, views.dropFirst()) where view.hasHorizontalMargins && next.hasHorizontalMargins {
            let overlapOfAdjacentMargins = -Self.horizontalMargin
            stackView.setCustomSpacing(overlapOfAdjacentMargins, after: view)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

private final class RowScrollView: UIScrollView {
    
    private var hasScrolledToFirstItem = false
    
    override func touchesShouldCancel(in view: UIView) -> Bool {
        true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let maximumOffset = contentSize.width - bounds.width
        guard !hasScrolledToFirstItem, bounds.width > 0, maximumOffset > 0 else { return }
        hasScrolledToFirstItem = true
        if effectiveUserInterfaceLayoutDirection == .rightToLeft {
            contentOffset.x = maximumOffset
        }
    }
    
}
