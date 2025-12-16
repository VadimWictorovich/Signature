//
//  FirstOnboardingViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 13.10.25.
//

import UIKit
import AdSupport
import AppTrackingTransparency
import ApphudSDK

final class FirstOnboardingViewController: OnboardingViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        root.viewModel =
            .init(
                topImage: #imageLiteral(resourceName: "onb_1"),
                title: TextForOnboardingScene.signDocuments,
                subtitle: TextForOnboardingScene.signDocumentsSubtitle,
                buttonTitle: TextForOnboardingScene.continue,
                currentPage: 0,
                totalPages: 4
            )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.requestTrackingPermission()
        }
    }
    
    private func requestTrackingPermission() {
        ATTrackingManager.requestTrackingAuthorization { status in
            switch status {
            case .notDetermined:
                print("notDetermined")
            case .restricted:
                print("restricted")
            case .denied:
                print("denied")
            case .authorized:
                let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
                let idfv = UIDevice.current.identifierForVendor?.uuidString
                Apphud.setDeviceIdentifiers(idfa: idfa, idfv: idfv)
            @unknown default:
                print("@unknown")
            }
        }
    }
}
