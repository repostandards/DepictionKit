//
//  NativeDepictionView.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit

public final class NativeDepictionView: UIView {
    
    private static let maximumNanosecondsHiddenWhileLoading: UInt64 = 2_000_000_000
    
    public weak var delegate: (any NativeDepictionDelegate)?
    
    public var depiction: NativeDepiction? {
        didSet { reload() }
    }
    
    public var theme: NativeDepictionTheme {
        didSet { themeDidChange(from: oldValue) }
    }
    
    public var effectiveTintColor: UIColor {
        depiction?.tint_color?.dynamicColor ?? theme.tintColor
    }
    
    private var contentView: UIView?
    private var loadingViews = Set<ObjectIdentifier>()
    private var isLoading = false
    
    public init(depiction: NativeDepiction? = nil, theme: NativeDepictionTheme, delegate: (any NativeDepictionDelegate)?) {
        self.depiction = depiction
        self.theme = theme
        self.delegate = delegate
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        overrideUserInterfaceStyle = theme.interfaceStyle
        reload()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func themeDidChange(from oldTheme: NativeDepictionTheme) {
        overrideUserInterfaceStyle = theme.interfaceStyle
        let hasDifferentColors = theme.textColor != oldTheme.textColor
            || theme.separatorColor != oldTheme.separatorColor
            || theme.tintColor != oldTheme.tintColor
        if hasDifferentColors {
            reload()
        }
    }
    
    private func reload() {
        contentView?.removeFromSuperview()
        contentView = nil
        loadingViews.removeAll()
        tintColor = effectiveTintColor
        guard let depiction else { return }
        
        isLoading = true
        let context = DepictionContext(theme: theme, tintColor: effectiveTintColor, host: self)
        let contentView = StackView(children: depiction.children, axis: .vertical, context: context)
        contentView.alpha = 0
        addSubview(contentView)
        contentView.pinEdges(to: self)
        self.contentView = contentView
        
        let nanosecondsHidden = loadingViews.isEmpty ? 0 : Self.maximumNanosecondsHiddenWhileLoading
        Task { [weak self, weak contentView] in
            try? await Task.sleep(nanoseconds: nanosecondsHidden)
            self?.finishLoading(contentView)
        }
    }
    
    private func finishLoading(_ view: UIView?) {
        guard isLoading, let view, view === contentView else { return }
        isLoading = false
        UIView.animate(withDuration: 0.2) {
            view.alpha = 1
        }
        delegate?.depictionViewDidFinishLayout(self)
    }
    
}

extension NativeDepictionView: DepictionHost {
    
    var availableWidth: CGFloat {
        bounds.width > 0 ? bounds.width : window?.bounds.width ?? 0
    }
    
    func imageData(for url: URL) async -> Data? {
        if let data = await delegate?.depictionView(self, cachedImageDataFor: url) {
            return data
        }
        return await ImageLoader.data(for: url)
    }
    
    func perform(action: String, backupAction: String?, external: Bool) {
        guard let delegate else { return }
        let handled = delegate.depictionView(self, handle: DepictionAction(rawAction: action, external: external))
        if !handled, let backupAction, !backupAction.isEmpty {
            _ = delegate.depictionView(self, handle: DepictionAction(rawAction: backupAction, external: external))
        }
    }
    
    func present(_ viewController: UIViewController) {
        viewController.overrideUserInterfaceStyle = theme.interfaceStyle
        if let delegate {
            delegate.depictionView(self, present: viewController)
        } else {
            nearestViewController?.present(viewController, animated: true)
        }
    }
    
    func hideDepiction(untilLoaded view: DepictionView) {
        guard isLoading else { return }
        loadingViews.insert(ObjectIdentifier(view))
    }
    
    func didFinishLoading(_ view: DepictionView) {
        guard loadingViews.remove(ObjectIdentifier(view)) != nil, loadingViews.isEmpty else { return }
        finishLoading(contentView)
    }
    
}
