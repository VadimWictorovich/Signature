//
//  LatestFilesViewModel.swift
//  Signature
//
//  Created by Вадим Игнатенко on 2.10.25.
//

import Foundation

final class LatestFilesViewModel {
    
    private(set) var documents: [ScannedDocument] = []
    
    func getDocumentsFromDataBase(completion: @escaping () -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            do {
                let documents: [ScannedDocument] = try CoreDataService.shared.fetchDocuments()
                DispatchQueue.main.async {
                    self.documents = documents
                    completion()
                }
            }
            catch {
                DispatchQueue.main.async {
                    completion()
                }
            }
        }
    }
    
    func removeContent(id: UUID) {
        documents.removeAll {
            $0.id == id
        }
        CoreDataService.shared.removeDocument(withId: id)
    }
}
