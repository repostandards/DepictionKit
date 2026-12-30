import UIKit
import XCTest
@testable import DepictionKit

final class ActionTests: XCTestCase {
    
    func testActions() throws {
        func url(_ string: String) throws -> URL { try XCTUnwrap(URL(string: string)) }
        let actions: [String: DepictionAction] = [
            "https://example.com/a": .openURL(url: try url("https://example.com/a"), external: false),
            "mailto:a@example.com": .openURL(url: try url("mailto:a@example.com"), external: true),
            "nd://open-package=com.example.package": .openPackage(bundle: "com.example.package"),
            "nd://add-repo=https://repo.example.com": .addRepo(url: try url("https://repo.example.com")),
            "nd://open-depiction=https://example.com/d?a=1&b=2": .openDepiction(url: try url("https://example.com/d?a=1&b=2")),
            "depiction-https://example.com/d.json": .openDepiction(url: try url("https://example.com/d.json")),
            "form-https://example.com/f.json": .openForm(url: try url("https://example.com/f.json")),
            "showInstalledContents": .showInstalledContents,
            "showRepoContext": .showRepoContext,
            "sileo://package/com.example.package": .custom(action: try url("sileo://package/com.example.package"))
        ]
        for (raw, action) in actions {
            XCTAssertEqual(DepictionAction(rawAction: raw, external: false), action, raw)
        }
        XCTAssertEqual(DepictionAction(rawAction: "https://example.com", external: true),
                       .openURL(url: try url("https://example.com"), external: true))
    }
    
    func testInvalidActions() {
        for raw in ["", "example.com", "nd://", "nd://open-package", "nd://open-package=", "nd://nope=1"] {
            guard case .actionError(_, raw) = DepictionAction(rawAction: raw, external: false) else {
                return XCTFail("\(raw) should be invalid")
            }
        }
    }
    
    @MainActor func testBackupActionIsUsedWhenTheActionIsNotHandled() throws {
        let depiction: NativeDepiction = try decode("""
        {"class": "DepictionButtonView", "text": "Button", "action": "showRepoContext", "backupAction": "https://example.com"}
        """)
        let backup = DepictionAction.openURL(url: try XCTUnwrap(URL(string: "https://example.com")), external: false)
        for isHandled in [true, false] {
            let renderer = try DepictionRenderer(depiction)
            defer { renderer.close() }
            renderer.handlesActions = isHandled
            let control = try XCTUnwrap(renderer.all(UIControl.self).first)
            XCTAssertEqual(control.accessibilityLabel, "Button")
            control.sendActions(for: .touchUpInside)
            XCTAssertEqual(renderer.actions, isHandled ? [.showRepoContext] : [.showRepoContext, backup])
        }
    }
    
}
