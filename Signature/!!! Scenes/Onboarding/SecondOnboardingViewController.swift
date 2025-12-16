//
//  SecondOnboardingViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 13.10.25.
//

import UIKit

final class SecondOnboardingViewController: OnboardingViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        root.viewModel =
            .init(
                topImage: #imageLiteral(resourceName: "onb_2"),
                title: TextForOnboardingScene.usersChoice,
                subtitle: TextForOnboardingScene.usersChoiceSubtitle,
                buttonTitle: TextForOnboardingScene.continue,
                currentPage: 1,
                totalPages: 4
            )
    }
}
