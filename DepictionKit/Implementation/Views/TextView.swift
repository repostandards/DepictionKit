//
//  TextView.swift
//  DepictionKit
//
//  Created by Amy While on 27/11/2022.
//

import UIKit
import WebKit
import SafariServices
// Not Down, whose Swift module can't be imported below iOS 15 as that's the minimum Xcode builds packages for.
import libcmark

internal final class TextView: DepictionView {
    
    struct Content {
        let text: String
        let format: TextFormatting
        
        var html: String {
            switch format {
            case .html:
                return text
            case .markdown:
                guard let html = cmark_markdown_to_html(text, text.utf8.count, CMARK_OPT_UNSAFE) else { return "" }
                defer { free(html) }
                return String(cString: html)
            }
        }
    }
    
    static let defaultInsets = UIEdgeInsets(top: 13, left: DepictionView.horizontalMargin, bottom: 13, right: DepictionView.horizontalMargin)
    
    private static let contentSecurityPolicy = "default-src data:; style-src data: 'unsafe-inline'; script-src 'none'; child-src 'none'"
    
    private static let webViewConfiguration: WKWebViewConfiguration = {
        // Configures the web view to restrict all but the primary purpose of this feature.
        // - No network requests are allowed. Resources can only be loaded from data: URLs, or
        //   inline CSS.
        // - Caching and data storage is in-memory only, in a data store that is only used for this.
        // - Navigation within the web view is not allowed.
        // - JavaScript can only be executed by code injected by DepictionKit.
        // Note: The CSP has "allow-scripts", which might seem contradictory, but this is only to
        // allow our own injected JavaScript to execute. The webpage still can’t run its own JS.
        // "allow-popups" ensures only navigation to a new “popup” window is allowed, which we catch
        // and open natively.
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.mediaTypesRequiringUserActionForPlayback = .all
        configuration.ignoresViewportScaleLimits = false
        configuration.dataDetectorTypes = []
        configuration.setPrivateValueIfSupported("\(contentSecurityPolicy); sandbox allow-scripts allow-popups", forKey: "overrideContentSecurityPolicy")
        if #available(iOS 14, *) {
            configuration.setPrivateValueIfSupported(false, forKey: "loadsSubresources")
            configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        }
        if #available(iOS 15, *) {
            configuration.setPrivateValueIfSupported(Set<String>(), forKey: "allowedNetworkHosts")
        } else if #available(iOS 14, *) {
            configuration.setPrivateValueIfSupported(false, forKey: "loadsFromNetwork")
        }
        return configuration
    }()
    
    private static weak var webViewSharingItsProcess: WKWebView?
    
    private static func makeWebViewSharingProcess() -> WKWebView {
        let configuration = webViewConfiguration.copy() as? WKWebViewConfiguration ?? webViewConfiguration
        if let webViewSharingItsProcess {
            configuration.setPrivateValueIfSupported(webViewSharingItsProcess, forKey: "relatedWebView")
        }
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webViewSharingItsProcess = webView
        return webView
    }
    
    private let webView: WKWebView
    private let html: String
    private let insets: UIEdgeInsets
    private var contentHeight: NSLayoutConstraint?
    private var contentSizeObservation: NSKeyValueObservation?
    private var hasLoaded = false
    private(set) var isLoading = true
    
    init(content: Content, insets: UIEdgeInsets = TextView.defaultInsets, context: DepictionContext) {
        self.html = content.html
        self.insets = insets
        self.webView = Self.makeWebViewSharingProcess()
        super.init(context: context)
        
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.scrollsToTop = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.uiDelegate = self
        webView.navigationDelegate = self
        addSubview(webView)
        webView.pinEdges(to: self)
        
        let contentHeight = webView.heightAnchor.constraint(equalToConstant: 1)
        contentHeight.isActive = true
        self.contentHeight = contentHeight
        
        contentSizeObservation = webView.scrollView.observe(\.contentSize) { [weak self] _, _ in
            MainActor.assumeIsolated {
                self?.updateHeight()
            }
        }
        
        context.host?.hideDepiction(untilLoaded: self)
        webView.loadHTMLString(document, baseURL: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var document: String {
        """
        <!DOCTYPE html>
        <html theme="\(interfaceStyleName)">
        <head>
        <meta charset="utf-8">
        <meta http-equiv="Content-Security-Policy" content="\(Self.contentSecurityPolicy)">
        <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
        <meta name="color-scheme" content="light dark">
        <base target="_blank">
        <style>
        :root {
            \(cssVariables(for: .light))
        }
        @media (prefers-color-scheme: dark) {
            :root {
                \(cssVariables(for: .dark))
            }
        }
        html, body {
            background: var(--background-color);
        }
        body {
            margin: \(insets.cssString);
            font: -apple-system-body;
            color: var(--label-color);
            overflow-wrap: break-word;
            -webkit-text-size-adjust: none;
        }
        pre, xmp, plaintext, listing, tt, code, kbd, samp {
            font-family: ui-monospace, Menlo, monospace;
            font-size: 0.9em;
        }
        pre {
            white-space: pre-wrap;
        }
        a {
            text-decoration: none;
            color: var(--tint-color);
        }
        h1 { font-size: 1.65em; }
        h2 { font-size: 1.4em; }
        h3 { font-size: 1.15em; }
        h4, h5, h6 { font-size: 1em; }
        p, h1, h2, h3, h4, h5, h6, ul, ol, pre, blockquote, table {
            margin: 0 0 16px 0;
        }
        li > p, li > ul, li > ol {
            margin-bottom: 0;
        }
        ul, ol {
            padding-left: 1.5em;
        }
        blockquote {
            padding-left: 12px;
            border-left: 3px solid var(--separator-color);
        }
        hr {
            border: none;
            border-top: 1px solid var(--separator-color);
            margin: 16px 0;
        }
        img, table {
            max-width: 100%;
        }
        img {
            height: auto;
        }
        body > :last-child, body > div:last-child > :last-child {
            margin-bottom: 0;
        }
        </style>
        </head>
        <body>\(html)</body>
        </html>
        """
    }
    
    private func cssVariables(for style: UIUserInterfaceStyle) -> String {
        // Not all are used by DepictionKit. Some are provided for HTML depictions to take advantage of.
        """
        --tint-color: \(context.tintColor.cssString(for: style));
        --background-color: transparent;
        --content-background-color: \(context.theme.cardColor.cssString(for: style));
        --highlight-color: \(context.tintColor.cssString(for: style));
        --separator-color: \(context.theme.separatorColor.cssString(for: style));
        --label-color: \(context.textColor.cssString(for: style));
        """
    }
    
    private var interfaceStyleName: String {
        traitCollection.userInterfaceStyle == .dark ? "dark" : "light"
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if hasLoaded {
            webView.evaluateJavaScript("document.documentElement.setAttribute('theme', '\(interfaceStyleName)')", completionHandler: nil)
        }
    }
    
    private func updateHeight() {
        guard hasLoaded, webView.bounds.width > 0 else { return }
        webView.evaluateJavaScript("Math.ceil(document.documentElement.getBoundingClientRect().height)") { [weak self] result, _ in
            guard let self else { return }
            if let height = result as? Double, height.isFinite {
                self.setHeight(CGFloat(height))
                self.isLoading = false
            }
            self.context.host?.didFinishLoading(self)
        }
    }
    
    private func setHeight(_ height: CGFloat) {
        guard let contentHeight, contentHeight.constant != height else { return }
        contentHeight.constant = height
    }
    
}

extension TextView: WKUIDelegate {
    
    func webView(_ webView: WKWebView,
                 contextMenuConfigurationForElement elementInfo: WKContextMenuElementInfo,
                 completionHandler: @escaping @MainActor (UIContextMenuConfiguration?) -> Void) {
        guard let url = elementInfo.linkURL, url.scheme == "http" || url.scheme == "https" else {
            let defaultMenu: UIContextMenuConfiguration? = nil
            completionHandler(defaultMenu)
            return
        }
        let tintColor = context.tintColor
        completionHandler(UIContextMenuConfiguration(identifier: nil, previewProvider: {
            let configuration = SFSafariViewController.Configuration()
            configuration.barCollapsingEnabled = false
            let viewController = SFSafariViewController(url: url, configuration: configuration)
            viewController.preferredControlTintColor = tintColor
            return viewController
        }, actionProvider: { actions in
            UIMenu(children: actions)
        }))
    }
    
    func webView(_ webView: WKWebView,
                 contextMenuForElement elementInfo: WKContextMenuElementInfo,
                 willCommitWithAnimator animator: any UIContextMenuInteractionCommitAnimating) {
        guard let url = elementInfo.linkURL else { return }
        animator.addCompletion { [weak self] in
            self?.context.host?.perform(action: url.absoluteString, backupAction: nil, external: false)
        }
    }
    
}

extension TextView: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        let url = navigationAction.request.url
        switch navigationAction.navigationType {
        case .linkActivated, .formSubmitted:
            // User tapped a link inside the web view.
            decisionHandler(.cancel)
            if let url {
                context.host?.perform(action: url.absoluteString, backupAction: nil, external: false)
            }
        case .other where url?.absoluteString == "about:blank":
            // The navigation type will be .other and URL will be about:blank when loading an
            // HTML string.
            decisionHandler(.allow)
        default:
            decisionHandler(.cancel)
        }
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        hasLoaded = true
        let isLaidOut = webView.bounds.width > 0
        if isLaidOut {
            updateHeight()
        } else {
            context.host?.didFinishLoading(self)
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
        context.host?.didFinishLoading(self)
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
        context.host?.didFinishLoading(self)
    }
    
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        hasLoaded = false
        isLoading = true
        webView.loadHTMLString(document, baseURL: nil)
    }
    
}

private extension WKWebViewConfiguration {
    
    func setPrivateValueIfSupported(_ value: Any, forKey key: String) {
        let setter = "_set\(key.prefix(1).uppercased())\(key.dropFirst()):"
        guard responds(to: NSSelectorFromString(setter)) else { return }
        setValue(value, forKey: key)
    }
    
}
