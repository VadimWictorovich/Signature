//
//  InitialsViewModel.swift
//  Signature
//
//  Created by Вадим Игнатенко on 9.10.25.
//

import Foundation
import UIKit

final class InitialsViewModel {
    
    private(set) var initials: [RootViewWithCollection.DocumentItem] = []
    
    func getContent(completion: @escaping () -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchInitialsSet()
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                
                self.initials = array.compactMap { dataInitial in
                    
                    var image: UIImage {
                        if let data = dataInitial.initialsImage, let img = UIImage(data: data) {
                            return img
                        }
                        return UIImage(systemName: "text.word.spacing")!
                    }
                    return
                        .init(
                            id: dataInitial.id ?? UUID(),
                            previewImage: image,
                            title: dataInitial.name ?? "No value",
                            sheets: "1 Sheet",
                            date: dataInitial.date ?? "",
                            size: ""
                        )
                }
                completion()
            }
        }
    }
    
    func removeContent(id: UUID) {
        initials.removeAll {
            $0.id == id
        }
        CoreDataService.shared.removeInitials(withId: id)
    }
}
