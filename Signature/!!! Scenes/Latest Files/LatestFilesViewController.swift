//
//  LatestFilesViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit

final class LatestFilesViewController: BaseViewController {
    
    private let root = RootViewWithCollection()
    private let viewModel = LatestFilesViewModel()
    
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
            case .openDocument(let document):
                self.openDocument(uuid: document.id)
            case .more(_):
                break
            case .share(let uuid):
                self.shareDocument(uuid: uuid)
            case .delete(let uuid):
                self.deleteDocument(uuid: uuid)
            case .tabToAddFile:
                UserDefaultsService.shared.canUseApp() ? showMenu() : showPaywall()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        root.setTextTitle = TextForLatestFilesScene.latestFiles
        root.setBackButtonImg = "latest_files_bg"
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(true, animated: true)  // скрыть
        }
        
        viewModel.getDocumentsFromDataBase { [weak self] in
            guard let self else { return }
            
            let dcumentsMapping: [RootViewWithCollection.DocumentItem] = self.viewModel.documents.compactMap { elenemt in
                
                    .init(
                        id: elenemt.id ?? UUID(),
                        previewImage: PDFService.getPreviewFromPDF(for: elenemt),
                        title: elenemt.title ?? "No value",
                        sheets: "\(elenemt.pageCount) Sheet",
                        date: elenemt.createdAt ?? "No value",
                        size: PDFService.prettySize(elenemt.fileSize)
                    )
            }
            
            self.root.viewModel =
                .init(
                    dataIsEmpty: dcumentsMapping == [],
                    header:
                            .init(
                                addIconSystemName: "plus",
                                title: TextForLatestFilesScene.addNew
                            ),
                    documents: dcumentsMapping
                )
        }
        print("🍀 navigationController - \(String(describing: self.navigationController))")

    }
    
    private func showMenu() {
        let vc = ModalMenuViewController()
        vc.viewModel =
            .init(
                textTitle: nil,
                items: [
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
    
    private func openDocument(uuid: UUID) {
                
        DispatchQueue.global(qos: .userInitiated).async {
            let documentData = CoreDataService.shared.fetchDocument(id: uuid)
            
            DispatchQueue.main.async { [weak self] in
                guard let self, let path = documentData?.filePath else { return }
                
                let fileURL = FileManager.default
                    .urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent(path)
                let images = PDFService.extractImages(from: fileURL)
                let preview = PreviewViewController()
                preview.mode = .latestFiles
                preview.oldDocumentUUID = uuid
                preview.viewModel =
                    .init(
                        needToHideBackButton: false,
                        needToHideTitle: false,
                        needToHideRightButton: false,
                        setTextTitle: "latest_files".localized,
                        setNameImgRightButton: nil,
                        images: images
                    )
                self.navigationController?.pushViewController(preview, animated: true)
            }
        }
    }
    
    private func shareDocument(uuid: UUID) {
        DispatchQueue.global(qos: .background).async {
            let documentData = CoreDataService.shared.fetchDocument(id: uuid)
            
            DispatchQueue.main.async { [weak self] in
                guard let self, let path = documentData?.filePath else { return }
                let fileURL = FileManager.default
                    .urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent(path)
                self.openSharePicker(fileURL, rootView: self.root)
            }
        }
    }
    
    private func deleteDocument(uuid: UUID) {
        
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self else { return }
            let documentData = CoreDataService.shared.fetchDocument(id: uuid)
            
            if let path = documentData?.filePath {
                
                let fileURL = FileManager.default
                    .urls(for: .documentDirectory, in: .userDomainMask)[0]
                    .appendingPathComponent(path)
                
                if FileManager.default.fileExists(atPath: fileURL.path) {
                    do {
                        try FileManager.default.removeItem(at: fileURL)
                        print("🗑️ Файл удалён: \(fileURL.lastPathComponent)")
                    } catch {
                        print("🚨 Ошибка удаления файла:", error)
                    }
                }
            }
            self.viewModel.removeContent(id: uuid)
            
            DispatchQueue.main.async {
                let dcumentsMapping: [RootViewWithCollection.DocumentItem] = self.viewModel.documents.compactMap { elenemt in
                    
                        .init(
                            id: elenemt.id ?? UUID(),
                            previewImage: PDFService.getPreviewFromPDF(for: elenemt),
                            title: elenemt.title ?? "No value",
                            sheets: "\(elenemt.pageCount) Sheet",
                            date: elenemt.createdAt ?? "No value",
                            size: PDFService.prettySize(elenemt.fileSize)
                        )
                }
                self.root.viewModel =
                    .init(
                        dataIsEmpty: self.viewModel.documents == [],
                        header:
                                .init(
                                    addIconSystemName: "plus",
                                    title: TextForLatestFilesScene.addNew
                                ),
                        documents: dcumentsMapping
                    )
            }
        }
    }
}
