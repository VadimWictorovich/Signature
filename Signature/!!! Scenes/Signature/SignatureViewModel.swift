//
//  SignatureViewModel.swift
//  Signature
//
//  Created by Вадим Игнатенко on 9.10.25.
//

import Foundation
import UIKit

final class SignatureViewModel {
    
    private(set) var signatures: [ SignatureView.SignatureItem ] = []
    
    func getContent(completion: @escaping () -> Void) {
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchSugnatures()
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.signatures = array.compactMap { dataSignature in
                    var image: UIImage {
                        if let data = dataSignature.signatureImage, let img = UIImage(data: data) {
                            return img
                        }
                        return UIImage(systemName: "signature")!
                    }
                    return .init(
                        id: dataSignature.uuid ?? UUID(),
                        title: dataSignature.name ?? "No value",
                        date: dataSignature.date ?? "01.01.1970",
                        image: image
                    )
                }
                completion()
            }
        }
    }
    
    func removeContent(id: UUID) {
        signatures.removeAll {
            $0.id == id
        }
        CoreDataService.shared.removeSignature(withId: id)
    }
}
