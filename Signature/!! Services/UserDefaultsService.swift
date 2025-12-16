//
//  UserDefaultsService.swift
//  AutoClicker
//
//  Created by Вадим Игнатенко on 19.09.25.
//

import Foundation

final class UserDefaultsService {
    
    static let shared = UserDefaultsService()
    private init() {}
    
    private let onboardingKey = "hasSeenOnboarding"

    var hasSeenOnboarding: Bool {
        get {
            UserDefaults.standard.bool(forKey: onboardingKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: onboardingKey)
        }
    }
    
    // MARK: limit
    
    private let limitKey = "diagnosticsLimit"
    
    var diagnosticsLimit: Int {
        get {
            UserDefaults.standard.integer(forKey: limitKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: limitKey)
        }
    }
    
    func canUseApp() -> Bool {
        
        if diagnosticsLimit >= 6 && ProFeatureService.shared.getHasActiveSubscription() == false {
            return false
        }
        else {
            return true
        }
    }
}
