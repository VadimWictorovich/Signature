//
//  ThirdOnboardingViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 13.10.25.
//

final class ThirdOnboardingViewController: OnboardingViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        root.viewModel =
            .init(
                topImage: #imageLiteral(resourceName: "onb_3"),
                title: TextForOnboardingScene.scanAndSign,
                subtitle: TextForOnboardingScene.scanAndSignSubtitle,
                buttonTitle: TextForOnboardingScene.continue,
                currentPage: 2,
                totalPages: 4
            )
        isThird = true
    }
}
