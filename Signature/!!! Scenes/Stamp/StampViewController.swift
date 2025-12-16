//
//  StampViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 24.09.25.
//

import UIKit

final class StampViewController: BaseViewController {
    
    private let root = RootViewWithCollection()
    private let viewModel = StampViewModel()
    
    override func loadView() {
        view = root
        
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .back:
                self.navigationController?.popViewController(animated: true)
            case .rightAction:
                UserDefaultsService.shared.canUseApp() ? showMenu() : showPaywall()
            }
        }
        root.actionHandlerParent = { [weak self] action in
            guard let self else { return }
            switch action {
            case .addNew:
                UserDefaultsService.shared.canUseApp() ? showMenu() : showPaywall()
            case .openDocument(_):
                break
            case .more(_):
                break
            case .share(let id):
                self.shareStamp(uuid: id)
            case .delete(let id):
                self.deleteInitials(uuid: id)
            case .tabToAddFile:
                UserDefaultsService.shared.canUseApp() ? showMenu() : showPaywall()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(true, animated: true)  // скрыть
        }
        root.setTextTitle = TextForStampScene.stamp
        root.setBackButtonImg = "latest_files_bg"
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        viewModel.getContent { [weak self] in
            guard let self else { return }
            root.viewModel =
                .init(
                    dataIsEmpty: viewModel.stamps == [],
                    header:
                            .init(
                                addIconSystemName: "plus",
                                title: TextForLatestFilesScene.addNew
                            ),
                    documents: viewModel.stamps
                )
        }
    }
    
    private func showMenu() {
        let vc = ModalMenuViewController()
        vc.mode = .stamp
        vc.viewModel =
            .init(
                textTitle: nil,
                items: [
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
    
    private func deleteInitials(uuid: UUID) {
        viewModel.removeContent(id: uuid)
        root.viewModel =
            .init(
                dataIsEmpty: viewModel.stamps == [],
                header:
                        .init(
                            addIconSystemName: "plus",
                            title: TextForLatestFilesScene.addNew
                        ),
                documents: viewModel.stamps
            )
    }
    
    private func shareStamp(uuid: UUID) {
        DispatchQueue.global(qos: .background).async {
            let dataImage = CoreDataService.shared.fetchStamp(id: uuid)?.stampImage
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                
                if let dataImage, let img = UIImage(data: dataImage) {
                    self.openSharePicker(img, rootView: self.root)
                }
            }
        }
    }
}
