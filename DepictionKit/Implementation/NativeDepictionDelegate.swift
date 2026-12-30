import UIKit

@MainActor public protocol NativeDepictionDelegate: AnyObject {
    
    func depictionView(_ depictionView: NativeDepictionView, handle action: DepictionAction) -> Bool
    
    func depictionView(_ depictionView: NativeDepictionView, cachedImageDataFor url: URL) async -> Data?
    
    func depictionView(_ depictionView: NativeDepictionView, present viewController: UIViewController)
    
    func depictionViewDidFinishLayout(_ depictionView: NativeDepictionView)
    
}

public extension NativeDepictionDelegate {
    
    func depictionView(_ depictionView: NativeDepictionView, cachedImageDataFor url: URL) async -> Data? {
        nil
    }
    
    func depictionView(_ depictionView: NativeDepictionView, present viewController: UIViewController) {
        depictionView.nearestViewController?.present(viewController, animated: true)
    }
    
    func depictionViewDidFinishLayout(_ depictionView: NativeDepictionView) {}
    
}
