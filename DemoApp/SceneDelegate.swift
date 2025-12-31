//
//  SceneDelegate.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import UIKit
import GoogleSignIn

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)
        
        // Check if user is already logged in
        let isLoggedIn = UserDefaults.standard.bool(forKey: "is_logged_in")
        
        if isLoggedIn {
            let storyboard = UIStoryboard(name: Constants.Storyboards.gallery, bundle: nil)
            if let galleryNavController = storyboard.instantiateInitialViewController() {
                window?.rootViewController = galleryNavController
            }
        } else {
            let storyboard = UIStoryboard(name: Constants.Storyboards.auth, bundle: nil)
            if let loginVC = storyboard.instantiateViewController(withIdentifier: "Authscreen") as? LoginViewController {
                window?.rootViewController = loginVC
            }
        }
        
        window?.makeKeyAndVisible()
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        GIDSignIn.sharedInstance.handle(url)
    }
    

    func sceneDidDisconnect(_ scene: UIScene) {
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
    }

    func sceneWillResignActive(_ scene: UIScene) {

    }

    func sceneWillEnterForeground(_ scene: UIScene) {
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }
}

