//
//  SignatureViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 24.09.25.
//

import UIKit

final class SignatureViewController: BaseViewController {
    
    private let root = SignatureView()
    private let viewModel = SignatureViewModel()
    
    let addSignatureViewModel: SignatureView.AddSignatureModel = .init(id: UUID(), title: "add_signature".localized)
    private var deleteItem: UUID?
    
    var content: [SignatureView.SignatureItem] = []
    var topTitle = TextForSignatureScene.signature
    var isList = false
    
    override func loadView() {
        view = root
        
        root.actionHandlerChild = { [weak self] action in
            guard let self else { return }
            switch action {
            case .select(let item):
                if isList == true {
                    selectedImage(image: item.image)
                }
            case .more(let item):
                if isList == false {
                    self.deleteItem = item.id
                    self.showDeleteMenu()
                }
            case .add:
                UserDefaultsService.shared.canUseApp() ? showMenu() : showPaywall()
            }
        }
        self.deleteHadler = { [weak self] in 
            guard let self else { return }
            self.deleteSignature()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(false, animated: true)  // скрыть
        }
        
        if isList == false {
            viewModel.getContent { [weak self] in
                guard let self else { return }
                self.root.viewModel =
                    .init(
                        setTopTitleText: TextForSignatureScene.signature,
                        signatures: viewModel.signatures,
                        addSignature: self.addSignatureViewModel
                    )
            }
        }
        else if isList == true {
            self.root.viewModel =
                .init(
                    setTopTitleText: topTitle,
                    signatures: content,
                    addSignature: self.addSignatureViewModel,
                    isList: true
                )
        }
    }
    
    deinit {
        print("✅ [SignatureViewController] освобожден из памяти")
    }
    
    private func showMenu() {
        let vc = ModalMenuViewController()
        vc.mode = .signature
        vc.viewModel =
            .init(
                textTitle: nil,
                items: [
                    .init(
                        icon: UIImage(systemName: "pencil"),
                        title: TextForModalMenuScene.createSignature,
                        action: .create
                    ),
                    .init(
                        icon: UIImage(systemName: "document.viewfinder"),
                        title: TextForModalMenuScene.scanDocument,
                        action: .scan
                    ),
                    .init(
                        icon: UIImage(systemName: "folder"),
                        title: TextForModalMenuScene.selectFromFiles,
                        action: .files
                    ),
                    .init(
                        icon: UIImage(systemName: "photo"),
                        title: TextForModalMenuScene.gallery,
                        action: .galery
                    )
                ]
            )
        
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true // сверху "ручка"
            sheet.preferredCornerRadius = 24   // скругления
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        self.present(vc, animated: true)
    }
    
    private func deleteSignature() {
        guard let deleteItem else { return }
        
        viewModel.removeContent(id: deleteItem)
        root.viewModel =
            .init(
                setTopTitleText: TextForSignatureScene.signature,
                signatures: viewModel.signatures,
                addSignature: self.addSignatureViewModel
            )
        self.deleteItem = nil
    }
    
    private func selectedImage(image: UIImage) {
        let presenter = resolvePreviewPresenter()
        presenter?.addOverlayCentered(image)
        dismiss(animated: true)
    }
    
    private func resolvePreviewPresenter() -> PreviewViewController? {
        if let preview = presentingViewController as? PreviewViewController {
            return preview
        }
        if let nav = presentingViewController as? UINavigationController,
           let preview = nav.topViewController as? PreviewViewController {
            return preview
        }
        if let tabbar = presentingViewController as? UITabBarController,
           let nav = tabbar.selectedViewController as? UINavigationController,
           let preview = nav.topViewController as? PreviewViewController {
            return preview
        }
        if let tabbar = presentingViewController as? UITabBarController,
           let preview = tabbar.selectedViewController as? PreviewViewController {
            return preview
        }
        if let preview = presentingViewController?.presentingViewController as? PreviewViewController {
            return preview
        }
        return nil
    }
}
