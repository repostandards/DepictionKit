import UIKit

internal final class FlowView: DepictionView {
    
    private struct Item {
        let view: DepictionView
        let width: CGFloat
    }
    
    private let items: [Item]
    private let spacing: CGFloat
    private let rows = UIStackView()
    private var layoutWidth: CGFloat?
    
    init(children: [(view: View, width: Double)], spacing: Double, backgroundColor: UIColor, context: DepictionContext) {
        self.items = children.map {
            Item(view: $0.view.makeView(context: context.inRow(false)), width: CGFloat(max($0.width, 0)))
        }
        self.spacing = CGFloat(max(spacing, 0))
        super.init(context: context)
        self.backgroundColor = backgroundColor
        rows.axis = .vertical
        rows.alignment = .center
        addSubview(rows)
        rows.pinEdges(to: self)
        heightAnchor.constraint(equalToConstant: 0).priority(.unlessThereIsContent).isActive = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        if bounds.width > 0, layoutWidth != bounds.width {
            layoutWidth = bounds.width
            arrangeRows(width: bounds.width)
        }
        super.layoutSubviews()
    }
    
    private func arrangeRows(width: CGFloat) {
        for row in rows.arrangedSubviews {
            row.removeFromSuperview()
        }
        var row = [Item]()
        var rowWidth = CGFloat(0)
        for item in items {
            let item = Item(view: item.view, width: min(item.width, width))
            if !row.isEmpty, rowWidth + spacing + item.width > width {
                addRow(row)
                row = []
                rowWidth = 0
            }
            rowWidth += item.width + (row.isEmpty ? 0 : spacing)
            row.append(item)
        }
        if !row.isEmpty {
            addRow(row)
        }
    }
    
    private func addRow(_ items: [Item]) {
        let row = UIStackView()
        row.alignment = .top
        row.spacing = spacing
        for item in items {
            let slot = UIView()
            slot.addSubview(item.view)
            item.view.pinEdges(to: slot)
            slot.widthAnchor.constraint(equalToConstant: item.width).priority(.almostRequired).isActive = true
            row.addArrangedSubview(slot)
        }
        rows.addArrangedSubview(row)
    }
    
}
