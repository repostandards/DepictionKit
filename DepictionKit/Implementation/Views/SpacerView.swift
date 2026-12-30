import UIKit

internal final class SpacerView: DepictionView {
    
    override var hasNaturalWidth: Bool { context.isInRow }
    override var hasHorizontalMargins: Bool { false }
    
    init(spacing: Double, context: DepictionContext) {
        super.init(context: context)
        isUserInteractionEnabled = false
        let dimension = context.isInRow ? widthAnchor : heightAnchor
        dimension.constraint(equalToConstant: CGFloat(max(spacing, 0))).priority(.almostRequired).isActive = true
        if context.isInRow {
            heightAnchor.constraint(equalToConstant: 0).priority(.defaultLow).isActive = true
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
