//
//  SceneDelegate.swift
//  Clone-Calculator
//
//  Created by 서상의 on 2020/09/22.
//

import UIKit
import CryptoKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let _ = (scene as? UIWindowScene) else { return }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let keychainPassword = CalciVaultGlobalFunctions.shared.getPassword(userName: "CalciVault")
        
        if keychainPassword.isEmpty {
            // If password doesn't exist, show PasswordInterfaceVC
            let passwordVC = storyboard.instantiateViewController(withIdentifier: "PasswordInterfaceVC") as! PasswordInterfaceVC
            let navController = UINavigationController(rootViewController: passwordVC)
            self.window?.rootViewController = navController
        } else {
            // If password exists, show ExtendedController
            let extendedVC = storyboard.instantiateViewController(withIdentifier: "caculator") as! ExtendedController
//            let extendedVC = storyboard.instantiateViewController(withIdentifier: "mobileViewController") as! MobileNumberViewController
            let navController = UINavigationController(rootViewController: extendedVC)
            self.window?.rootViewController = navController
        }
        let key = SymmetricKey(size: .bits256)
        let KEY_IDENTIFIER = "encryptionKey"
        // Convert the key to Data
        let keyData = key.withUnsafeBytes { Data(Array($0)) }
        
        if !isSymmetricKeyInKeyChain(keyIdentifier: KEY_IDENTIFIER){
            // Save the key to Keychain
            if CalciVaultGlobalFunctions.shared.saveSymmetricKeyToKeychain(key: keyData, forKey: KEY_IDENTIFIER) {
                print("Key saved successfully.")
            } else {
                print("Failed to save key.")
            }
        }
        
        self.window?.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.

    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let extendedVC = storyboard.instantiateViewController(withIdentifier: "caculator") as! ExtendedController
        let navController = UINavigationController(rootViewController: extendedVC)
        self.window?.rootViewController = navController
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }

    
    //MARK: - User Defined Functions
    //Check symmetricKey key is available or not in the keyChain
    func isSymmetricKeyInKeyChain(keyIdentifier: String) -> Bool{
        // Retrieve the key from Keychain
        if CalciVaultGlobalFunctions.shared.getSymmetricKeyFromKeychain(forKey: keyIdentifier) != nil {
            return true
        }
        return false
    }

}

