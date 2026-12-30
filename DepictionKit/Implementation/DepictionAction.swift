import Foundation

public enum DepictionAction: Equatable, Sendable {
    
    case openURL(url: URL, external: Bool)
    
    case openDepiction(url: URL)
    
    case openPackage(bundle: String)
    
    case addRepo(url: URL)
    
    case openForm(url: URL)
    
    case showInstalledContents
    
    case showRepoContext
    
    case custom(action: URL)
    
    case actionError(error: String, action: String)
    
    internal init(rawAction: String, external: Bool) {
        switch rawAction {
        case "showInstalledContents":
            self = .showInstalledContents
            return
        case "showRepoContext":
            self = .showRepoContext
            return
        default: break
        }
        
        if rawAction.hasPrefix("nd://") {
            self.init(nativeAction: rawAction.dropFirst("nd://".count), rawAction: rawAction)
            return
        }
        guard let url = URL(escapingInvalidCharactersIn: rawAction) else {
            self = .actionError(error: "Action not a URL", action: rawAction)
            return
        }
        guard let scheme = url.scheme?.lowercased() else {
            self = .actionError(error: "URL has no scheme", action: rawAction)
            return
        }
        
        switch scheme {
        case "http", "https":
            self = .openURL(url: url, external: external)
        case "mailto":
            self = .openURL(url: url, external: true)
        case "depiction-https", "form-https":
            guard let separator = rawAction.firstIndex(of: "-"),
                  let target = URL(escapingInvalidCharactersIn: String(rawAction[rawAction.index(after: separator)...])) else {
                self = .actionError(error: "Action has invalid URL", action: rawAction)
                return
            }
            self = scheme == "form-https" ? .openForm(url: target) : .openDepiction(url: target)
        default:
            self = .custom(action: url)
        }
    }
    
    private init(nativeAction: Substring, rawAction: String) {
        let keyAndValue = nativeAction.split(separator: "=", maxSplits: 1).map(String.init)
        guard keyAndValue.count == 2 else {
            self = .actionError(error: "Action has no value", action: rawAction)
            return
        }
        let key = keyAndValue[0]
        let value = keyAndValue[1]
        
        switch key {
        case "open-package":
            self = .openPackage(bundle: value)
        case "open-depiction", "add-repo":
            guard let url = URL(escapingInvalidCharactersIn: value) else {
                self = .actionError(error: "Action \(key) has invalid URL", action: rawAction)
                return
            }
            self = key == "add-repo" ? .addRepo(url: url) : .openDepiction(url: url)
        default:
            self = .actionError(error: "Unknown Action", action: rawAction)
        }
    }
    
}
