//
//  AppDelegate.swift
//  ExampleApp
//
//  Created by Andromeda on 01/08/2021.
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let navigationController = UINavigationController(rootViewController: MainViewController())
        let depictionLaunchArgument = UserDefaults.standard.string(forKey: "depiction")
        if let url = depictionLaunchArgument.flatMap(URL.init(string:)) {
            navigationController.pushViewController(DepictionViewController(url: url), animated: false)
        }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        self.window = window
    }
    
}
