//
//  OnboardingViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 13.10.25.
//

import UIKit

class OnboardingViewController: BaseViewController {
    
    var root = OnboardingView()
    var nextPageHandler: (() -> Void)?
    
    var isThird: Bool = false {
        didSet {
            root.isThird = isThird
        }
    }
    
    override func loadView() {
        view = root
        
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .primary:
                nextPageHandler?()
            case .terms:
                presentTermsOfUse()
            case .privacy:
                presentPrivacyPolicy()
            case .restore:
                restore()
            }
        }
    }
}
