import UIKit

internal final class LayerView: DepictionView {
    
    init(children: [View], context: DepictionContext) {
        super.init(context: context)
        for child in children {
            let view = child.makeView(context: context.inRow(false))
            addSubview(view)
            NSLayoutConstraint.activate([
                view.topAnchor.constraint(equalTo: topAnchor),
                view.leftAnchor.constraint(equalTo: leftAnchor),
                view.rightAnchor.constraint(equalTo: rightAnchor),
                view.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor)
            ])
        }
        heightAnchor.constraint(equalToConstant: 0).priority(.unlessThereIsContent).isActive = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}
