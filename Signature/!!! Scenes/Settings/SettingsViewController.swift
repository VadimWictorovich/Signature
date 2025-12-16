//
//  SettingsViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 9.10.25.
//

import UIKit
import MessageUI
import StoreKit

final class SettingsViewController: BaseViewController, MFMailComposeViewControllerDelegate {
    
    private let root = SettingsView()
    
    override func loadView() {
        view = root
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .select(let id):
                self.handleOptionSelection(id)
            case .showPaywall:
                self.showPaywall()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(false, animated: true)  // скрыть
        }
    }
    
    private func configureView() {
        root.viewModel = .init(
            options: [
                .init(
                    id: .privacy,
                    iconName: "set_1",
                    title: TextForSettingsScene.privacy
                ),
                .init(
                    id: .terms,
                    iconName: "set_2",
                    title: TextForSettingsScene.terms
                ),
                .init(
                    id: .rate,
                    iconName: "set_3",
                    title: TextForSettingsScene.rate
                ),
                .init(
                    id: .support,
                    iconName: "set_4",
                    title: TextForSettingsScene.support
                )
            ]
        )
    }
    
    private func handleOptionSelection(_ id: SettingsView.OptionID) {
        switch id {
        case .privacy:
            self.presentPrivacyPolicy()
        case .terms:
            self.presentTermsOfUse()
        case .rate:
            self.showRateUs()
        case .support:
            SupportService.shared.presentSupport(from: self)
        }
    }
    
    private func showRateUs() {
        if let windowScene = view.window?.windowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        } else {
            SKStoreReviewController.requestReview()
        }
    }
}
