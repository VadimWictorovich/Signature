//
//  HomeViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 1.10.25.
//

import UIKit
import StoreKit

final class HomeViewController: BaseViewController {
    
    enum QuickID {        
        case stamp
        case signature
        case initials
        case ocr
        case compress
    }
    
    private let root = HomeView()
    
    override func loadView() {
        view = root
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .seeAllLatest:
                self.openAllLatest()
            case .latestFile:
                self.openFirstDocument()
            case .latestFileAction(index: let index):
                if index == 0 {
                    self.openFirstDocument()
                }
                else if index == 1 {
                    self.shareFirstDocument()
                }
            case .quickAction(let id):
                switch id {
                case .stamp:
                    self.openStamp()
                case .signature:
                    self.tabBarController?.selectedIndex = 1
                case .initials:
                    self.tabBarController?.selectedIndex = 2
                case .ocr:
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                case .compress:
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                }
            case .placeholderAction:
                self.openAllLatest()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.showStoreAlert()
        }
        ProFeatureService.shared.updateStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(false, animated: true)  // скрыть
        }
        
        HomeViewModel.shared.getContent { [weak self] in
            guard let self else { return }
            root.viewModel =
                .init(
                    header:
                            .init(
                                image: #imageLiteral(resourceName: "logo_icon"),
                                title: TextForLatestFilesScene.latestFiles
                            ),
                    latestSectionTitle: TextForLatestFilesScene.latestFiles,
                    latestSectionActionTitle: TextForHomeScene.seeAll,
                    latestFile: HomeViewModel.shared.firstDocument,
                    quickActionsSectionTitle: TextForHomeScene.quickAction,
                    quickActions: [
                        .init(
                            id: .stamp,
                            icon: #imageLiteral(resourceName: "stamp_home"),
                            title: TextForStampScene.stamp,
                            subtitle: TextForHomeScene.TextForQuickActions.stampSubtitle,
                            backgroundColor: #colorLiteral(red: 0.9019607902, green: 0.9019607902, blue: 0.9019607902, alpha: 1),
                            iconBackgroundColor: .clear,
                            titleColor: .black,
                            subtitleColor: #colorLiteral(red: 0.7058823705, green: 0.7058823705, blue: 0.7058823705, alpha: 1),
                            accessoryBackgroundColor: .white,
                            accessoryIcon: nil,
                            style: .primary
                        ),
                        .init(
                            id: .signature,
                            icon: #imageLiteral(resourceName: "pen_home"),
                            title: TextForSignatureScene.signature,
                            subtitle: TextForHomeScene.TextForQuickActions.signatureSubtitle,
                            backgroundColor: #colorLiteral(red: 0.2233313918, green: 0.4804417491, blue: 0.9940077662, alpha: 1),
                            iconBackgroundColor: .clear,
                            titleColor: .white,
                            subtitleColor: #colorLiteral(red: 0.9707722068, green: 0.9807209373, blue: 1, alpha: 1),
                            accessoryBackgroundColor: .white,
                            accessoryIcon: nil,
                            style: .primary
                        ),
                        .init(
                            id: .initials,
                            icon: #imageLiteral(resourceName: "t_icon"),
                            title: TextForHomeScene.initials,
                            subtitle: TextForHomeScene.TextForQuickActions.initialsSubtitle,
                            backgroundColor: #colorLiteral(red: 0.9019607902, green: 0.9019607902, blue: 0.9019607902, alpha: 1),
                            iconBackgroundColor: .clear,
                            titleColor: .black,
                            subtitleColor: #colorLiteral(red: 0.7058823705, green: 0.7058823705, blue: 0.7058823705, alpha: 1),
                            accessoryBackgroundColor: .white,
                            accessoryIcon: nil,
                            style: .secondary
                        ),
                        .init(
                            id: .ocr,
                            icon: #imageLiteral(resourceName: "scan_home"),
                            title: "OCR",
                            subtitle: TextForHomeScene.TextForQuickActions.ocrSubtitle,
                            backgroundColor: #colorLiteral(red: 0.9019607902, green: 0.9019607902, blue: 0.9019607902, alpha: 1),
                            iconBackgroundColor: .clear,
                            titleColor: .black,
                            subtitleColor: #colorLiteral(red: 0.7058823705, green: 0.7058823705, blue: 0.7058823705, alpha: 1),
                            accessoryBackgroundColor: .white,
                            accessoryIcon: nil,
                            style: .secondary
                        ),
                        .init(
                            id: .compress,
                            icon: #imageLiteral(resourceName: "file_home"),
                            title: TextForHomeScene.compress,
                            subtitle: TextForHomeScene.TextForQuickActions.compressSubtitle,
                            backgroundColor: #colorLiteral(red: 0.9019607902, green: 0.9019607902, blue: 0.9019607902, alpha: 1),
                            iconBackgroundColor: .clear,
                            titleColor: .black,
                            subtitleColor: #colorLiteral(red: 0.7058823705, green: 0.7058823705, blue: 0.7058823705, alpha: 1),
                            accessoryBackgroundColor: .white,
                            accessoryIcon: nil,
                            style: .secondary
                        )
                    ]
                )
        }
    }
    
    // MARK: - METHODS
    
    private func openAllLatest() {
        let vc = LatestFilesViewController()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func openStamp() {
        let vc = StampViewController()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func openSignature() {
        let vc = SignatureViewController()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func openInitials() {
        let vc = InitialsViewController()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func openFirstDocument() {
        guard let uuid = HomeViewModel.shared.documentUUID else { return }
        
        DispatchQueue.global(qos: .background).async {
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
    
    private func shareFirstDocument() {
        guard let uuid = HomeViewModel.shared.documentUUID else { return }
        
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
    
    private func showStoreAlert() {
        if let scene = view.window?.windowScene {
            SKStoreReviewController.requestReview(in: scene)
        } else {
            SKStoreReviewController.requestReview()
        }
    }
}

// TODO: Что сделать
/// - логика кнопок на верхней ячейке (3 Вертикальные кнопки)
/// - таббар
/// - логика ячейки инициалов
/// - логика пересохранения старого документа а не сохдание нового
