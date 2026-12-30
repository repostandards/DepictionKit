import UIKit

internal final class TableView: DepictionView {
    
    init(elements: [TableElement], context: DepictionContext) {
        super.init(context: context)
        var rows = [UIView]()
        for element in elements {
            guard let row = Self.makeRow(for: element, context: context) else { continue }
            if !rows.isEmpty {
                rows.append(SeparatorView(direction: .horizontal, context: context))
            }
            rows.append(row)
        }
        let stackView = UIStackView(arrangedSubviews: rows)
        stackView.axis = .vertical
        addSubview(stackView)
        stackView.pinEdges(to: self)
        if rows.isEmpty {
            heightAnchor.constraint(equalToConstant: 0).isActive = true
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private static func makeRow(for element: TableElement, context: DepictionContext) -> UIView? {
        switch element.properties {
        case let item as TableItem:
            return TableItemView(title: item.title, text: item.text, titleColor: context.textColor, context: context)
        case let button as TableButton:
            return ButtonView(content: TableButtonContentView(title: button.text, icon: button.icon, context: context.tinted(button.tint_override)),
                              style: .init(),
                              action: button.action,
                              external: button.external,
                              context: context)
        default:
            return nil
        }
    }
    
}

internal final class TableItemView: DepictionView {
    
    init(title: String, text: String, titleColor: UIColor, context: DepictionContext) {
        super.init(context: context)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = titleColor
        let textLabel = UILabel()
        textLabel.text = text
        textLabel.textColor = context.theme.textColor
        textLabel.textAlignment = .right
        for label in [titleLabel, textLabel] {
            label.font = .systemFont(ofSize: 17)
            label.numberOfLines = 0
            label.setContentCompressionResistancePriority(.required, for: .vertical)
        }
        titleLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        titleLabel.setContentCompressionResistancePriority(.defaultHigh + 1, for: .horizontal)
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, textLabel])
        stackView.spacing = 12
        stackView.alignment = .firstBaseline
        addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            heightAnchor.constraint(equalToConstant: 44).priority(.defaultLow),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 11),
            stackView.leftAnchor.constraint(equalTo: leftAnchor, constant: Self.horizontalMargin),
            rightAnchor.constraint(equalTo: stackView.rightAnchor, constant: Self.horizontalMargin),
            titleLabel.widthAnchor.constraint(lessThanOrEqualTo: stackView.widthAnchor, multiplier: 0.6)
        ])
        
        isAccessibilityElement = true
        accessibilityLabel = title
        accessibilityValue = text
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

internal final class TableButtonContentView: DepictionView {
    
    init(title: String, icon: URL?, context: DepictionContext) {
        super.init(context: context)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = context.tintColor
        titleLabel.font = .systemFont(ofSize: 17)
        titleLabel.numberOfLines = 0
        titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        
        let chevron = UIImageView(image: UIImage(systemName: "chevron.right", withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)))
        chevron.tintColor = context.tintColor
        chevron.setContentHuggingPriority(.required, for: .horizontal)
        chevron.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, chevron])
        stackView.spacing = 10
        stackView.alignment = .center
        addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            heightAnchor.constraint(equalToConstant: 44).priority(.defaultLow),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 7),
            stackView.leftAnchor.constraint(equalTo: leftAnchor, constant: Self.horizontalMargin),
            rightAnchor.constraint(equalTo: stackView.rightAnchor, constant: Self.horizontalMargin)
        ])
        
        if let icon {
            let iconSize = CGSize(width: 30, height: 30)
            let iconView = DownsampledImageView(url: icon, context: context) { iconSize }
            iconView.contentMode = .scaleAspectFit
            iconView.clipsToBounds = true
            iconView.layer.cornerRadius = 7
            iconView.layer.cornerCurve = .continuous
            NSLayoutConstraint.activate([
                iconView.widthAnchor.constraint(equalToConstant: iconSize.width),
                iconView.heightAnchor.constraint(equalToConstant: iconSize.height)
            ])
            stackView.insertArrangedSubview(iconView, at: 0)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
