import UIKit

internal final class ButtonView: DepictionView {
    
    struct Style {
        var backgroundColor = UIColor.clear
        var cornerRadius: CGFloat = 0
        var outerInsets = UIEdgeInsets.zero
        var contentInsets = UIEdgeInsets.zero
    }
    
    private let action: String
    private let backupAction: String?
    private let external: Bool
    
    init(content: UIView, style: Style, action: String, backupAction: String? = nil, external: Bool, context: DepictionContext) {
        self.action = action
        self.backupAction = backupAction
        self.external = external
        super.init(context: context)
        
        let control = HighlightingControl()
        control.backgroundColor = style.backgroundColor
        control.layer.cornerRadius = style.cornerRadius
        control.layer.cornerCurve = .continuous
        control.addTarget(self, action: #selector(pressed), for: .touchUpInside)
        control.isAccessibilityElement = true
        control.accessibilityTraits = .button
        control.accessibilityLabel = content.textReadByVoiceOver
        addSubview(control)
        control.pinEdges(to: self, insets: style.outerInsets)
        
        content.isUserInteractionEnabled = false
        control.addSubview(content)
        content.pinEdges(to: control, insets: style.contentInsets)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func pressed() {
        context.host?.perform(action: action, backupAction: backupAction, external: external)
    }
    
}

internal final class HighlightingControl: UIControl {
    
    override var isHighlighted: Bool {
        didSet {
            guard isHighlighted != oldValue else { return }
            UIView.animate(withDuration: isHighlighted ? 0.05 : 0.2, delay: 0, options: [.beginFromCurrentState, .allowUserInteraction]) {
                self.alpha = self.isHighlighted ? 0.5 : 1
            }
        }
    }
    
}

private extension UIView {
    
    var textReadByVoiceOver: String? {
        if let label = (self as? UILabel)?.text ?? accessibilityLabel, !label.isEmpty {
            return label
        }
        let labels = subviews.compactMap(\.textReadByVoiceOver)
        return labels.isEmpty ? nil : labels.joined(separator: ", ")
    }
    
}
