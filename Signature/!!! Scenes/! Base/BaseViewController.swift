//
//  BaseViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit
import WebKit

class BaseViewController: UIViewController {
        
    var deleteHadler: () -> () = {}
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    func createDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        let dateString = formatter.string(from: Date())
        return dateString
    }
    
    func showDeleteMenu() {
        let vc = ModalMenuViewController()
        
        vc.viewModel =
            .init(
                textTitle: nil,
                items: [
                    .init(
                        icon: UIImage(systemName: "trash.slash.fill"),
                        title: "delete".localized,
                        action: .deleteItem
                    )
                ]
            )
        vc.deleteHandler = { [weak self] in
            guard let self else { return }
            self.deleteHadler()
        }
        
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true // сверху "ручка"
            sheet.preferredCornerRadius = 24   // скругления
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        self.present(vc, animated: true)
    }
    
    func openSharePicker(_ image: UIImage, rootView: View) {
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        activityVC.popoverPresentationController?.sourceView = rootView
        self.present(activityVC, animated: true)
    }
    
    func openSharePicker(_ url: URL, rootView: View) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        activityVC.popoverPresentationController?.sourceView = rootView
        self.present(activityVC, animated: true)
    }
    
    func presentPrivacyPolicy() {
        guard let url = URL(
            string: "https://docs.google.com/document/d/18DO0Bmz-dlP6WFxs_ZOG5JRmhh9up2hSCvZDcUgWok4/edit?usp=sharing"
        ) else { return }
        
        DispatchQueue.main.async { [weak self] in
            let webVC = UIViewController()
            let webView = WKWebView(frame: .zero)
            webView.translatesAutoresizingMaskIntoConstraints = false
            webVC.view.addSubview(webView)
            webView.pinToSuperview()
            webView.load(URLRequest(url: url))
            self?.present(webVC, animated: true)
        }
    }
    
    func presentTermsOfUse() {
        guard let url = URL(
            string: "https://docs.google.com/document/d/19N8QP0XPyRdlGP-kMAH3-O01rHxn_46GPZyciyVmObg/edit?usp=sharing"
        ) else { return }
        DispatchQueue.main.async { [weak self] in
            let webVC = UIViewController()
            let webView = WKWebView(frame: .zero)
            webView.translatesAutoresizingMaskIntoConstraints = false
            webVC.view.addSubview(webView)
            webView.pinToSuperview()
            webView.load(URLRequest(url: url))
            self?.present(webVC, animated: true)
        }
    }
    
    func restore() {
        ProFeatureService.shared.restorePurchases()
    }
    
    func showPaywall() {
        let vc = PaywallViewController()
        vc.modalPresentationStyle = .overFullScreen
        present(vc, animated: true)
    }
}
