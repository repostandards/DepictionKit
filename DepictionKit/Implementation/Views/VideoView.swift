import AVKit
import UIKit
import WebKit

internal final class VideoView: DepictionView {
    
    struct Style {
        var size: MediaSize
        var cornerRadius: Double
        var alignment: Alignment
        var inset = DepictionView.horizontalMargin
    }
    
    private static let fallbackHeightToWidthRatio: CGFloat = 9 / 16
    
    override var hasNaturalWidth: Bool { true }
    
    init(player: UIView, altText: String?, style: Style, context: DepictionContext) {
        super.init(context: context)
        player.clipsToBounds = true
        player.layer.cornerCurve = .continuous
        player.layer.cornerRadius = CGFloat(style.cornerRadius)
        player.accessibilityLabel = altText
        
        addSubview(player)
        player.align(style.alignment, in: self, inset: style.inset)
        NSLayoutConstraint.activate([
            player.topAnchor.constraint(equalTo: topAnchor),
            player.bottomAnchor.constraint(equalTo: bottomAnchor),
            player.widthAnchor.constraint(equalToConstant: CGFloat(max(style.size.width, 0))).priority(.mediaWidth),
            player.heightToWidthRatioConstraint(style.size.heightToWidthRatio ?? Self.fallbackHeightToWidthRatio)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

internal final class VideoPlayerView: UIView {
    
    private let player = AVQueuePlayer()
    private let looper: AVPlayerLooper?
    private let playerViewController = AVPlayerViewController()
    private let autoplays: Bool
    
    init(url: URL, autoplay: VideoViewProperties.VideoAutoplay, showsControls: Bool) {
        let item = AVPlayerItem(url: url)
        autoplays = autoplay != .disabled
        if autoplay == .loop {
            looper = AVPlayerLooper(player: player, templateItem: item)
        } else {
            looper = nil
            player.insert(item, after: nil)
        }
        super.init(frame: .zero)
        
        player.isMuted = autoplays
        playerViewController.player = player
        let needsControlsToStart = !autoplays
        playerViewController.showsPlaybackControls = showsControls || needsControlsToStart
        playerViewController.updatesNowPlayingInfoCenter = false
        addSubview(playerViewController.view)
        playerViewController.view.pinEdges(to: self)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func embedPlayerInNearestViewController() {
        guard playerViewController.parent == nil, let parent = nearestViewController else { return }
        parent.addChild(playerViewController)
        playerViewController.didMove(toParent: parent)
    }
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            player.pause()
            if playerViewController.parent != nil {
                playerViewController.willMove(toParent: nil)
                playerViewController.removeFromParent()
            }
        } else {
            embedPlayerInNearestViewController()
            if autoplays {
                player.play()
            }
        }
    }
    
}

internal final class WebPlayerView: UIView {
    
    private let webView: WKWebView
    private let url: URL
    private let openLink: (URL) -> Void
    
    init(url: URL, openLink: @escaping (URL) -> Void) {
        self.url = url
        self.openLink = openLink
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.websiteDataStore = .nonPersistent()
        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init(frame: .zero)
        
        backgroundColor = .black
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        addSubview(webView)
        webView.pinEdges(to: self)
        
        var request = URLRequest(url: url)
        if let bundleIdentifier = Bundle.main.bundleIdentifier?.lowercased() {
            let appIdentityRequiredByYouTube = "https://\(bundleIdentifier)"
            request.setValue(appIdentityRequiredByYouTube, forHTTPHeaderField: "Referer")
        }
        webView.load(request)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

extension WebPlayerView: WKNavigationDelegate, WKUIDelegate {
    
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url {
            decisionHandler(.cancel)
            openLink(url)
        } else {
            decisionHandler(.allow)
        }
    }
    
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url, url.scheme == "https" || url.scheme == "http" {
            openLink(url)
        }
        return nil
    }
    
}
