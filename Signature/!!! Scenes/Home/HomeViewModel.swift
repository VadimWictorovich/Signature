//
//  HomeViewModel.swift
//  Signature
//
//  Created by Вадим Игнатенко on 10.10.25.
//

import UIKit

final class HomeViewModel {
    
    static let shared = HomeViewModel()
    private init() {}
    
    private(set) var firstDocument: HomeView.Model.LatestFile?
    private(set) var documentUUID: UUID?
    
    func getContent(completion: @escaping () -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchDocuments()
            
            guard let element = array.first else {
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    self.firstDocument = .placeholderHomeDocument
                    completion()
                }
                return
            }
            let previewImage = PDFService.getPreviewFromPDF(for: element)

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                
                self.firstDocument =
                    .init(
                        previewImage: previewImage,
                        badgeTitle: nil,
                        badgeBackgroundColor: .clear,
                        badgeTitleColor: .clear,
                        title: element.title ?? "No value",
                        meta:
                            [
                                .init(
                                    title: "Sheet",
                                    value: "\(element.pageCount) Sheet"
                                ),
                                .init(
                                    title: "Date",
                                    value: element.createdAt ?? "01.01.1970"
                                )
                            ],
                        actions:
                            [
                                .init(
                                    icon: #imageLiteral(resourceName: "glaz"),
                                    tintColor: .black,
                                    backgroundColor: .white,
                                    accessibilityLabel: nil
                                ),
                                .init(
                                    icon: #imageLiteral(resourceName: "share_with"),
                                    tintColor: .clear,
                                    backgroundColor: .white,
                                    accessibilityLabel: nil
                                )
                            ]
                    )
                self.documentUUID = element.id
                completion()
            }
        }
    }
}


extension HomeView.Model.LatestFile {
    
    static let placeholderHomeDocument = Self (
        previewImage: UIImage(systemName: "document.badge.plus.fill")!,
        badgeTitle: nil,
        badgeBackgroundColor: .clear,
        badgeTitleColor: .clear,
        title: "start_scanning_documents".localized,
        meta: [],
        actions: [],
        isPlaceholder: true
    )
}
