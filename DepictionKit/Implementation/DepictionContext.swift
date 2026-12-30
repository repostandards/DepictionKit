import UIKit

@MainActor protocol DepictionHost: AnyObject {
    var availableWidth: CGFloat { get }
    
    func imageData(for url: URL) async -> Data?
    func perform(action: String, backupAction: String?, external: Bool)
    func present(_ viewController: UIViewController)
    
    func hideDepiction(untilLoaded view: DepictionView)
    func didFinishLoading(_ view: DepictionView)
}

@MainActor struct DepictionContext {
    
    let theme: NativeDepictionTheme
    
    var tintColor: UIColor
    
    var legacyButtonTextColor: UIColor?
    
    var isInRow = false
    
    private(set) weak var host: (any DepictionHost)?
    
    init(theme: NativeDepictionTheme, tintColor: UIColor, host: any DepictionHost) {
        self.theme = theme
        self.tintColor = tintColor
        self.host = host
    }
    
    var textColor: UIColor {
        legacyButtonTextColor ?? theme.textColor
    }
    
    func inRow(_ isInRow: Bool) -> DepictionContext {
        var context = self
        context.isInRow = isInRow
        return context
    }
    
    func tinted(_ color: Color?) -> DepictionContext {
        guard let color else { return self }
        var context = self
        context.tintColor = color.dynamicColor
        return context
    }
    
}
