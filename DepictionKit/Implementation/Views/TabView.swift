import UIKit

internal final class TabView: DepictionView {
    
    struct Item {
        let title: String
        let children: [View]
    }
    
    private static let barHeight: CGFloat = 40
    
    private let items: [Item]
    private var buttons = [TabButton]()
    private var contentViewsOfVisitedTabs = [Int: UIView]()
    private let bar = UIScrollView()
    private let highlight = UIView()
    private var highlightPosition = [NSLayoutConstraint]()
    private let contentContainer = UIView()
    private(set) var selectedIndex: Int?
    var tabCount: Int { items.count }
    
    init(items: [Item], context: DepictionContext) {
        self.items = items
        super.init(context: context)
        guard !items.isEmpty else {
            heightAnchor.constraint(equalToConstant: 0).isActive = true
            return
        }
        setUpBar()
        
        addSubview(contentContainer)
        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            contentContainer.topAnchor.constraint(equalTo: bar.bottomAnchor),
            contentContainer.leftAnchor.constraint(equalTo: leftAnchor),
            contentContainer.rightAnchor.constraint(equalTo: rightAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        select(0)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setUpBar() {
        let separator = UIView()
        separator.backgroundColor = context.theme.separatorColor
        separator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(separator)
        
        bar.showsHorizontalScrollIndicator = false
        bar.showsVerticalScrollIndicator = false
        bar.alwaysBounceVertical = false
        bar.scrollsToTop = false
        bar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bar)
        
        for (index, item) in items.enumerated() {
            let button = TabButton(title: item.title)
            button.tag = index
            button.addTarget(self, action: #selector(tabPressed), for: .touchUpInside)
            buttons.append(button)
        }
        let stackView = UIStackView(arrangedSubviews: buttons)
        stackView.distribution = .fillEqually
        bar.addSubview(stackView)
        stackView.pinEdges(to: bar)
        
        highlight.backgroundColor = context.tintColor
        highlight.layer.cornerRadius = 1
        highlight.translatesAutoresizingMaskIntoConstraints = false
        bar.addSubview(highlight)
        
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: topAnchor),
            bar.leftAnchor.constraint(equalTo: leftAnchor),
            bar.rightAnchor.constraint(equalTo: rightAnchor),
            bar.heightAnchor.constraint(equalToConstant: Self.barHeight),
            stackView.heightAnchor.constraint(equalTo: bar.heightAnchor),
            stackView.widthAnchor.constraint(greaterThanOrEqualTo: bar.widthAnchor),
            stackView.widthAnchor.constraint(equalTo: bar.widthAnchor).priority(.defaultLow),
            separator.leftAnchor.constraint(equalTo: leftAnchor),
            separator.rightAnchor.constraint(equalTo: rightAnchor),
            separator.bottomAnchor.constraint(equalTo: bar.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1),
            highlight.bottomAnchor.constraint(equalTo: stackView.bottomAnchor),
            highlight.heightAnchor.constraint(equalToConstant: 2)
        ])
    }
    
    @objc private func tabPressed(_ button: TabButton) {
        guard button.tag != selectedIndex else { return }
        select(button.tag)
        UIView.animate(withDuration: 0.25) {
            self.bar.layoutIfNeeded()
            self.bar.scrollRectToVisible(button.frame, animated: false)
        }
    }
    
    func select(_ index: Int) {
        selectedIndex = index
        for button in buttons {
            button.setSelected(button.tag == index, tintColor: context.tintColor)
        }
        
        let title = buttons[index].title
        NSLayoutConstraint.deactivate(highlightPosition)
        highlightPosition = [
            highlight.centerXAnchor.constraint(equalTo: title.centerXAnchor),
            highlight.widthAnchor.constraint(equalTo: title.widthAnchor, constant: 6)
        ]
        NSLayoutConstraint.activate(highlightPosition)
        
        contentContainer.subviews.forEach { $0.removeFromSuperview() }
        let contentView = contentViewsOfVisitedTabs[index] ?? StackView(children: items[index].children, axis: .vertical, context: context.inRow(false))
        contentViewsOfVisitedTabs[index] = contentView
        contentContainer.addSubview(contentView)
        contentView.pinEdges(to: contentContainer)
    }
    
}

private final class TabButton: UIControl {
    
    let title = UILabel()
    
    init(title text: String) {
        super.init(frame: .zero)
        title.text = text
        title.font = .systemFont(ofSize: 17, weight: .medium)
        title.translatesAutoresizingMaskIntoConstraints = false
        addSubview(title)
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: centerXAnchor),
            title.centerYAnchor.constraint(equalTo: centerYAnchor),
            title.leftAnchor.constraint(greaterThanOrEqualTo: leftAnchor, constant: 12)
        ])
        isAccessibilityElement = true
        accessibilityLabel = text
        accessibilityTraits = .button
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setSelected(_ isSelected: Bool, tintColor: UIColor) {
        title.textColor = isSelected ? tintColor : .secondaryLabel
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }
    
}
