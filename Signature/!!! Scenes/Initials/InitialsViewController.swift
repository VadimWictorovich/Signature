//
//  InitialsViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 8.10.25.
//

import UIKit

final class InitialsViewController: BaseViewController {
    
    private let root = RootViewWithCollection()
    private let viewModel = InitialsViewModel()
    
    override func loadView() {
        view = root
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .back:
                self.navigationController?.popViewController(animated: true)
            case .rightAction:
                UserDefaultsService.shared.canUseApp() ? openCreate() : showPaywall()
            }
        }
        root.actionHandlerParent = { [weak self] action in
            guard let self else { return }
            switch action {
            case .addNew:
                self.openCreate()
            case .openDocument(_):
                break
            case .more(_):
                break
            case .share(let uuid):
                self.shareInitials(uuid: uuid)
            case .delete(let uuid):
                self.deleteInitials(uuid: uuid)
            case .tabToAddFile:
                UserDefaultsService.shared.canUseApp() ? openCreate() : showPaywall()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        root.setTextTitle = TextForHomeScene.initials
        root.setBackButtonImg = "latest_files_bg"
        root.needToHideBackButton = true
        root.needToHideRightButton = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(false, animated: true)  // скрыть
        }
        
        viewModel.getContent { [weak self] in
            guard let self else { return }
            root.viewModel =
                .init(
                    dataIsEmpty: viewModel.initials == [],
                    header:
                            .init(
                                addIconSystemName: "plus",
                                title: TextForLatestFilesScene.addNew
                            ),
                    documents: viewModel.initials
                )
        }
    }
    
    private func shareInitials(uuid: UUID) {
        DispatchQueue.global(qos: .background).async {
            let dataImage = CoreDataService.shared.fetchInitial(id: uuid)?.initialsImage
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                
                if let dataImage, let img = UIImage(data: dataImage) {
                    self.openSharePicker(img, rootView: self.root)
                }
            }
        }
    }
    
    private func openCreate() {
        let vc = CreateInitialsViewController()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func deleteInitials(uuid: UUID) {
        viewModel.removeContent(id: uuid)
        root.viewModel =
            .init(
                dataIsEmpty: viewModel.initials == [],
                header:
                        .init(
                            addIconSystemName: "plus",
                            title: TextForLatestFilesScene.addNew
                        ),
                documents: viewModel.initials
            )
    }
}
