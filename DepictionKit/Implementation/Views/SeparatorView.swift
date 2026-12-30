import UIKit

internal final class SeparatorView: DepictionView {
    
    private static let thickness: CGFloat = 1
    
    let direction: Orientation
    
    override var hasNaturalWidth: Bool { direction == .vertical }
    override var hasHorizontalMargins: Bool { direction == .horizontal }
    
    init(direction: Orientation, verticalSpacing: CGFloat = 0, context: DepictionContext) {
        self.direction = direction
        super.init(context: context)
        isUserInteractionEnabled = false
        
        let line = UIView()
        line.backgroundColor = context.theme.separatorColor
        addSubview(line)
        switch direction {
        case .horizontal:
            line.pinEdges(to: self, insets: UIEdgeInsets(top: verticalSpacing, left: Self.horizontalMargin, bottom: verticalSpacing, right: Self.horizontalMargin))
            line.heightAnchor.constraint(equalToConstant: Self.thickness).isActive = true
        case .vertical:
            line.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                line.topAnchor.constraint(equalTo: topAnchor),
                line.bottomAnchor.constraint(equalTo: bottomAnchor),
                line.widthAnchor.constraint(equalToConstant: Self.thickness),
                heightAnchor.constraint(greaterThanOrEqualToConstant: Self.horizontalMargin),
                heightAnchor.constraint(equalToConstant: Self.horizontalMargin).priority(.fittingSizeLevel)
            ])
            line.align(.center, in: self, inset: 0)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
