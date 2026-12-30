import UIKit
import WebKit
import XCTest
@testable import DepictionKit

enum Fixture: String, CaseIterable {
    case elements = "Elements"
    case legacyElements = "LegacyElements"
    case chariz = "Chariz"
    case havoc = "Havoc"
    
    private final class BundleToken {}
    
    func data() throws -> Data {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle(for: BundleToken.self)
        #endif
        let url = try XCTUnwrap(bundle.url(forResource: rawValue, withExtension: "json", subdirectory: "Fixtures"))
        return try Data(contentsOf: url)
    }
    
    func depiction() throws -> NativeDepiction {
        try JSONDecoder().decode(NativeDepiction.self, from: data())
    }
}

func decode<T: Decodable>(_ json: String, as type: T.Type = T.self) throws -> T {
    try JSONDecoder().decode(T.self, from: Data(json.utf8))
}

@MainActor final class DepictionRenderer: NativeDepictionDelegate {
    
    let view: NativeDepictionView
    private(set) var actions = [DepictionAction]()
    var handlesActions = true
    var imageSize = CGSize(width: 160, height: 346)
    
    private let window: UIWindow
    private let container = UIViewController()
    private let viewController = UIViewController()
    private let widthConstraint: NSLayoutConstraint
    private var hasFinishedLayout = false
    private let brokenConstraintRecorder = BrokenConstraintRecorder()
    
    init(_ depiction: NativeDepiction, width: CGFloat = 390, style: UIUserInterfaceStyle = .light, traits: UITraitCollection? = nil) throws {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        #if SWIFT_PACKAGE
        guard !scenes.isEmpty else {
            throw XCTSkip("Rendering needs an app, which tests of packages don't have. Use the Xcode project instead.")
        }
        #endif
        let scene = try XCTUnwrap(scenes.first)
        let theme = NativeDepictionTheme(textColor: .label, separatorColor: .separator, darkMode: style == .dark)
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 1100, height: 6000)
        view = NativeDepictionView(theme: theme, delegate: nil)
        widthConstraint = view.widthAnchor.constraint(equalToConstant: width)
        
        viewController.overrideUserInterfaceStyle = style
        viewController.view.backgroundColor = .systemBackground
        viewController.view.addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: viewController.view.topAnchor),
            view.leftAnchor.constraint(equalTo: viewController.view.leftAnchor),
            widthConstraint
        ])
        container.addChild(viewController)
        container.view.addSubview(viewController.view)
        viewController.view.frame = container.view.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        viewController.didMove(toParent: container)
        container.setOverrideTraitCollection(traits, forChild: viewController)
        window.rootViewController = container
        window.isHidden = false
        view.delegate = self
        view.depiction = depiction
    }
    
    func close() {
        window.isHidden = true
        window.rootViewController = nil
    }
    
    func override(_ traits: UITraitCollection) async throws {
        container.setOverrideTraitCollection(traits, forChild: viewController)
        try await waitUntilLayoutIsStable()
    }
    
    func resize(to width: CGFloat) async throws {
        widthConstraint.constant = width
        try await waitUntilLayoutIsStable()
    }
    
    func waitUntilFinished() async throws {
        let start = Date()
        while !hasFinishedLayout {
            guard Date().timeIntervalSince(start) < 20 else {
                return XCTFail("The depiction didn't finish its layout")
            }
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        try await waitUntilLayoutIsStable()
    }
    
    func waitUntilLayoutIsStable() async throws {
        var lastFrames = [CGRect]()
        var unchanged = 0
        let start = Date()
        let timeoutForBusySimulators: TimeInterval = 20
        while unchanged < 6 {
            guard Date().timeIntervalSince(start) < timeoutForBusySimulators else {
                return XCTFail("The layout didn't settle")
            }
            window.layoutIfNeeded()
            let frames = view.descendants.map(\.frame)
            let isLoading = all(TextView.self).contains { $0.isLoading && $0.bounds.width > 0 }
            unchanged = frames == lastFrames && !isLoading ? unchanged + 1 : 0
            lastFrames = frames
            try await Task.sleep(nanoseconds: 25_000_000)
        }
    }
    
    func all<T: UIView>(_ type: T.Type) -> [T] {
        view.descendants.compactMap { $0 as? T }
    }
    
    func first<T: UIView>(_ type: T.Type, file: StaticString = #filePath, line: UInt = #line) throws -> T {
        try XCTUnwrap(all(type).first, "No \(type)", file: file, line: line)
    }
    
    func label(_ text: String, file: StaticString = #filePath, line: UInt = #line) throws -> UILabel {
        try XCTUnwrap(all(UILabel.self).first { $0.text == text }, "No label \"\(text)\"", file: file, line: line)
    }
    
    func frame(_ subview: UIView) -> CGRect {
        subview.convert(subview.bounds, to: view)
    }
    
    func image() -> UIImage {
        let size = view.bounds.size
        let maximumDrawableHeight: CGFloat = 1000
        let windowFrame = window.frame
        defer {
            view.transform = .identity
            window.frame = windowFrame
        }
        window.frame = CGRect(x: 0, y: 0, width: size.width, height: min(size.height, maximumDrawableHeight))
        let format = UIGraphicsImageRendererFormat()
        format.scale = size.height > 5000 ? 1 : 2
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            for y in stride(from: 0, to: size.height, by: maximumDrawableHeight) {
                view.transform = CGAffineTransform(translationX: 0, y: -y)
                window.layoutIfNeeded()
                window.drawHierarchy(in: window.bounds.offsetBy(dx: 0, dy: y), afterScreenUpdates: true)
            }
        }
    }
    
    func layoutProblems() -> [String] {
        var problems = brokenConstraintRecorder.brokenConstraints.map { "Broken constraint: \($0)" }
        if view.bounds.height <= 0 {
            problems.append("The depiction has no height")
        }
        check(view, into: &problems, isScrollable: false)
        return problems
    }
    
    private func check(_ subview: UIView, into problems: inout [String], isScrollable: Bool) {
        let frame = frame(subview)
        let name = "\(type(of: subview)) \(frame)"
        if [frame.minX, frame.minY, frame.width, frame.height].contains(where: { !$0.isFinite }) {
            problems.append("Not finite: \(name)")
        }
        if !isScrollable, frame.width > 0, frame.minX < -0.5 || frame.maxX > view.bounds.width + 0.5 {
            problems.append("Wider than the depiction: \(name)")
        }
        if frame.height > 0, frame.maxY > view.bounds.height + 0.5 {
            problems.append("Below the end of the depiction: \(name)")
        }
        if subview is DepictionView, subview.hasAmbiguousLayout {
            problems.append("Ambiguous: \(name)")
        }
        if let label = subview as? UILabel, label.numberOfLines == 0, label.text?.isEmpty == false {
            let fitting = label.sizeThatFits(CGSize(width: label.bounds.width, height: .greatestFiniteMagnitude))
            if fitting.height > label.bounds.height + 1 || fitting.width > label.bounds.width + 1 {
                problems.append("Truncated: \(name) needs \(fitting) for \"\(label.text ?? "")\"")
            }
        }
        if let webView = subview as? WKWebView, webView.superview is TextView {
            if webView.bounds.height <= 1 {
                problems.append("Text has no height: \(name)")
            }
            if webView.scrollView.contentSize.height > webView.bounds.height + 1 {
                problems.append("Text is cut off: \(name) needs \(webView.scrollView.contentSize)")
            }
        }
        let isImplementedBySystem = subview is WKWebView || subview is VideoPlayerView || subview is UILabel || subview is UIImageView
        if isImplementedBySystem { return }
        for child in subview.subviews {
            check(child, into: &problems, isScrollable: isScrollable || subview is UIScrollView)
        }
    }
    
    func depictionView(_ depictionView: NativeDepictionView, handle action: DepictionAction) -> Bool {
        actions.append(action)
        return handlesActions
    }
    
    func depictionView(_ depictionView: NativeDepictionView, cachedImageDataFor url: URL) async -> Data? {
        url.scheme == "data" ? nil : Self.imageData(ofPixelSize: imageSize)
    }
    
    private static var imageDataBySize = [String: Data]()
    
    static func imageData(ofPixelSize size: CGSize) -> Data {
        let key = NSCoder.string(for: size)
        if let data = imageDataBySize[key] {
            return data
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let data = UIGraphicsImageRenderer(size: size, format: format).pngData { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        imageDataBySize[key] = data
        return data
    }
    
    func depictionViewDidFinishLayout(_ depictionView: NativeDepictionView) {
        hasFinishedLayout = true
    }
    
}

extension UIView {
    
    var descendants: [UIView] {
        subviews.flatMap { [$0] + $0.descendants }
    }
    
}

@MainActor private final class BrokenConstraintRecorder {
    
    private static var recorded = [String]()
    
    private static let install: Void = {
        let selector = NSSelectorFromString("engine:willBreakConstraint:dueToMutuallyExclusiveConstraints:")
        guard let method = class_getInstanceMethod(UIView.self, selector) else {
            return XCTFail("Broken constraints can't be detected on this version of iOS")
        }
        typealias Function = @convention(c) (UIView, Selector, AnyObject, NSLayoutConstraint, NSArray) -> Void
        let original = unsafeBitCast(method_getImplementation(method), to: Function.self)
        let block: @convention(block) (UIView, AnyObject, NSLayoutConstraint, NSArray) -> Void = { view, engine, constraint, others in
            let involved = others.compactMap { ($0 as? NSLayoutConstraint)?.description }.joined(separator: "\n    ")
            let involvesDepictionKit = involved.contains("DepictionKit")
            if involvesDepictionKit {
                let description = "\(constraint)\n    \(involved)"
                MainActor.assumeIsolated {
                    recorded.append(description)
                }
            }
            original(view, selector, engine, constraint, others)
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
    }()
    
    private let start: Int
    
    init() {
        Self.install
        start = Self.recorded.count
    }
    
    var brokenConstraints: [String] {
        Array(Self.recorded.dropFirst(start))
    }
    
}
