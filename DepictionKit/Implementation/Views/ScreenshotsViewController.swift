import UIKit

internal final class ScreenshotsViewController: UIPageViewController {
    
    private let items: [ScreenshotItem]
    private let cornerRadius: CGFloat
    private let context: DepictionContext
    private let pageControl = UIPageControl()
    
    init(items: [ScreenshotItem], selectedIndex: Int, cornerRadius: CGFloat, context: DepictionContext) {
        self.items = items
        self.cornerRadius = cornerRadius
        self.context = context
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal, options: [.interPageSpacing: DepictionView.horizontalMargin])
        dataSource = self
        delegate = self
        pageControl.numberOfPages = items.count
        pageControl.currentPage = selectedIndex
        setViewControllers([makePage(selectedIndex)], direction: .forward, animated: false)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        view.tintColor = context.tintColor
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(close))
        navigationItem.rightBarButtonItem?.tintColor = context.tintColor
        
        pageControl.hidesForSinglePage = true
        pageControl.isUserInteractionEnabled = false
        pageControl.pageIndicatorTintColor = .tertiaryLabel
        pageControl.currentPageIndicatorTintColor = context.tintColor
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pageControl)
        NSLayoutConstraint.activate([
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    @objc private func close() {
        dismiss(animated: true)
    }
    
    private func makePage(_ index: Int) -> UIViewController {
        ScreenshotPageViewController(item: items[index], index: index, cornerRadius: cornerRadius, context: context)
    }
    
}

extension ScreenshotsViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let page = viewController as? ScreenshotPageViewController, page.index > 0 else { return nil }
        return makePage(page.index - 1)
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let page = viewController as? ScreenshotPageViewController, page.index < items.count - 1 else { return nil }
        return makePage(page.index + 1)
    }
    
    func pageViewController(_ pageViewController: UIPageViewController,
                            didFinishAnimating finished: Bool,
                            previousViewControllers: [UIViewController],
                            transitionCompleted completed: Bool) {
        if let page = viewControllers?.first as? ScreenshotPageViewController {
            pageControl.currentPage = page.index
        }
    }
    
}

private final class ScreenshotPageViewController: UIViewController {
    
    private static let placeholderHeightToWidthRatio: CGFloat = 19.5 / 9
    private static let pageControlHeight: CGFloat = 32
    
    let index: Int
    private let item: ScreenshotItem
    private let cornerRadius: CGFloat
    private let context: DepictionContext
    
    init(item: ScreenshotItem, index: Int, cornerRadius: CGFloat, context: DepictionContext) {
        self.item = item
        self.index = index
        self.cornerRadius = cornerRadius
        self.context = context
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let caption = UILabel()
        caption.text = item.altText
        caption.font = .preferredFont(forTextStyle: .footnote)
        caption.textColor = .secondaryLabel
        caption.textAlignment = .center
        caption.numberOfLines = 3
        caption.setContentCompressionResistancePriority(.required, for: .vertical)
        caption.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(caption)
        
        let media: UIView
        if item.isVideo {
            media = VideoPlayerView(url: item.url, autoplay: .disabled, showsControls: true)
            media.translatesAutoresizingMaskIntoConstraints = false
            media.heightToWidthRatioConstraint(Self.placeholderHeightToWidthRatio).isActive = true
        } else {
            media = ScreenshotImageView(url: item.fullSizeURL ?? item.url,
                                        placeholderHeightToWidthRatio: Self.placeholderHeightToWidthRatio,
                                        cornerRadius: cornerRadius,
                                        context: context) { [weak self] in
                self?.view.bounds.size ?? .zero
            }
            media.isAccessibilityElement = true
            media.accessibilityTraits = .image
            media.accessibilityLabel = item.altText
        }
        view.addSubview(media)
        
        let available = UILayoutGuide()
        view.addLayoutGuide(available)
        let safeArea = view.safeAreaLayoutGuide
        let margin = DepictionView.horizontalMargin
        NSLayoutConstraint.activate([
            available.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: margin),
            available.leftAnchor.constraint(equalTo: safeArea.leftAnchor, constant: margin),
            safeArea.rightAnchor.constraint(equalTo: available.rightAnchor, constant: margin),
            caption.topAnchor.constraint(equalTo: available.bottomAnchor, constant: 8),
            caption.leftAnchor.constraint(equalTo: available.leftAnchor),
            caption.rightAnchor.constraint(equalTo: available.rightAnchor),
            safeArea.bottomAnchor.constraint(equalTo: caption.bottomAnchor, constant: Self.pageControlHeight),
            media.centerXAnchor.constraint(equalTo: available.centerXAnchor),
            media.centerYAnchor.constraint(equalTo: available.centerYAnchor),
            media.widthAnchor.constraint(lessThanOrEqualTo: available.widthAnchor),
            media.heightAnchor.constraint(lessThanOrEqualTo: available.heightAnchor),
            media.widthAnchor.constraint(equalTo: available.widthAnchor).priority(.defaultHigh),
            media.heightAnchor.constraint(equalTo: available.heightAnchor).priority(.defaultHigh)
        ])
    }
    
}
