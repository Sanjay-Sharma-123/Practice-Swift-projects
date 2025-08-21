//
//  AppDelegate.swift
//  Clone-Calculator
//
//  Created by 서상의 on 2020/09/22.
//

import UIKit
import GoogleMobileAds

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    // store the completion handler
    var interstitialAdCompletion: (() -> Void)?
    private var interstitial: GADInterstitialAd?
//    private let testAdUnitID = "ca-app-pub-3156842597135204/6804336321" //monthlysubscription
    private let testAdUnitID = "ca-app-pub-3156842597135204/9165741949" //subscription
//    private let testAdUnitID = "ca-app-pub-3940256099942544/4411468910"
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let key = CalciVaultGlobalFunctions.shared.userDefaultKey
        if let savedData = UserDefaults.standard.data(forKey: key) {
            let decoder = JSONDecoder()
            if let loadedData = try? decoder.decode(ActionButtonData.self, from: savedData) {
                CalciVaultGlobalFunctions.shared.actionButtonData = loadedData
            }
        } else {
            do {
                try CalciVaultGlobalFunctions.shared.saveDataUserDefaults(key: key)
            } catch {
                print("Failed to save initial data to UserDefaults: \(error)")
            }
        }
        
//        // Initialize Google Mobile Ads SDK
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        loadInterstitialAd()
        return true
    }
    
    //MARK: - Interstitial Ads UDF Methods
    func loadInterstitialAd() {
        let request = GADRequest()
        
        GADInterstitialAd.load(withAdUnitID: testAdUnitID, request: request) { [self] ad, error in
            if let error = error {
                print("Failed to load interstitial ad with error: \(error.localizedDescription)")
                return
            }
            interstitial = ad
            interstitial?.fullScreenContentDelegate = self
        }
    }
    
    func showInterstitialAd(viewController: UIViewController, completion: @escaping () -> Void) {
        if let interstitial = interstitial {
            interstitial.present(fromRootViewController: viewController)
            interstitial.fullScreenContentDelegate = self
            self.interstitialAdCompletion = completion
        } else {
            print("Interstitial ad wasn't ready")
            completion()
        }
    }



    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


}



extension AppDelegate: GADFullScreenContentDelegate {
    
    // Called when the ad fails to present full-screen content.
    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad failed to present full-screen content: \(error.localizedDescription)")
    }
    
    // Called before the ad is presented.
    func adWillPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad will present full screen content.")
    }
    
    // Called after the ad is dismissed.
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        print("Ad was dismissed.")
        // Optionally, load a new ad for the next time
        loadInterstitialAd()
        // Call the completion handler
        interstitialAdCompletion?()
        interstitialAdCompletion = nil
    }
}

