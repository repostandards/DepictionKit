import UIKit

internal final class StackView: DepictionView {
    
    enum RowLayout {
        case equalWidths
        case naturalWidths
    }
    
    private let stackView: UIStackView
    private let showsColumnsOnPad: Bool
    
    init(children: [View],
         axis: NSLayoutConstraint.Axis,
         rowLayout: RowLayout = .naturalWidths,
         showsColumnsOnPad: Bool = false,
         horizontalPadding: CGFloat = 0,
         backgroundColor: UIColor = .clear,
         context: DepictionContext) {
        let isNaturalRow = axis == .horizontal && rowLayout == .naturalWidths
        let childContext = context.inRow(isNaturalRow)
        let views = children.map { $0.makeView(context: childContext) }
        self.stackView = UIStackView(arrangedSubviews: views)
        self.showsColumnsOnPad = showsColumnsOnPad && axis == .vertical
        super.init(context: context)
        self.backgroundColor = backgroundColor
        
        stackView.axis = axis
        addSubview(stackView)
        stackView.pinEdges(to: self, insets: UIEdgeInsets(top: 0, left: horizontalPadding, bottom: 0, right: horizontalPadding))
        
        if isNaturalRow {
            stackView.alignment = .center
            layOutNaturalRow(views, in: stackView)
        } else if axis == .horizontal {
            stackView.alignment = .top
            stackView.distribution = .fillEqually
        }
        if views.isEmpty {
            heightAnchor.constraint(equalToConstant: 0).isActive = true
        }
        updateColumns()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        updateColumns()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateColumns()
    }
    
    private func updateColumns() {
        guard showsColumnsOnPad else { return }
        let showsColumns = traitCollection.userInterfaceIdiom == .pad && traitCollection.horizontalSizeClass != .compact
        guard showsColumns != (stackView.axis == .horizontal) else { return }
        let views = stackView.arrangedSubviews
        views.forEach { $0.removeFromSuperview() }
        stackView.axis = showsColumns ? .horizontal : .vertical
        stackView.alignment = showsColumns ? .top : .fill
        stackView.distribution = showsColumns ? .fillEqually : .fill
        views.forEach(stackView.addArrangedSubview)
    }
    
    private func layOutNaturalRow(_ views: [DepictionView], in stackView: UIStackView) {
        let flexibleViews = views.filter { !$0.hasNaturalWidth }
        if let first = flexibleViews.first {
            for view in flexibleViews.dropFirst() {
                view.widthAnchor.constraint(equalTo: first.widthAnchor).isActive = true
            }
            let minimumShareOfRow = 1 / CGFloat(views.count + 1)
            first.widthAnchor.constraint(greaterThanOrEqualTo: stackView.widthAnchor, multiplier: minimumShareOfRow)
                .priority(.aboveMediaWidth).isActive = true
        } else {
            let emptySpace = UIView()
            emptySpace.setContentHuggingPriority(.fittingSizeLevel, for: .horizontal)
            stackView.addArrangedSubview(emptySpace)
            emptySpace.heightAnchor.constraint(equalToConstant: 0).isActive = true
        }
        for (view, next) in zip(views, views.dropFirst()) where view.hasHorizontalMargins && next.hasHorizontalMargins {
            let overlapOfAdjacentMargins = -Self.horizontalMargin
            stackView.setCustomSpacing(overlapOfAdjacentMargins, after: view)
        }
        for case let separator as SeparatorView in views where separator.direction == .vertical {
            separator.heightAnchor.constraint(equalTo: stackView.heightAnchor).isActive = true
        }
    }
    
}
