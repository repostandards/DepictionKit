# Showing a Depiction

Decode a depiction and show it in your app.

## Create the view

``NativeDepictionView`` is as tall as its content and doesn't scroll, so put it in a scroll view and set its width:

```swift
import DepictionKit
import UIKit

final class DepictionViewController: UIViewController {

    private let scrollView = UIScrollView()
    private lazy var depictionView = NativeDepictionView(
        theme: NativeDepictionTheme(textColor: .label, separatorColor: .separator),
        delegate: self
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(depictionView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            depictionView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            depictionView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            depictionView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            depictionView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            depictionView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

}
```

## Load a depiction

``NativeDepiction`` is decodable. Set ``NativeDepictionView/depiction`` to show it:

```swift
let (data, _) = try await URLSession.shared.data(from: url)
depictionView.depiction = try JSONDecoder().decode(NativeDepiction.self, from: data)
```

## Handle actions

Buttons and links are sent to your ``NativeDepictionDelegate`` as a ``DepictionAction``. Return whether you handled it:

```swift
extension DepictionViewController: NativeDepictionDelegate {

    func depictionView(_ depictionView: NativeDepictionView, handle action: DepictionAction) -> Bool {
        switch action {
        case .openURL(let url, _):
            UIApplication.shared.open(url)
            return true
        default:
            return false
        }
    }

}
```
