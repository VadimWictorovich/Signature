//
//  StampViewModel.swift
//  Signature
//
//  Created by Вадим Игнатенко on 10.10.25.
//

import UIKit

final class StampViewModel {
    
    private(set) var stamps: [RootViewWithCollection.DocumentItem] = []
    
    func getContent(completion: @escaping () -> Void) {
        
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchStamps()
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                
                self.stamps = array.compactMap { dataStamp in
                    
                    var image: UIImage {
                        if let data = dataStamp.stampImage, let img = UIImage(data: data) {
                            return img
                        }
                        return UIImage(systemName: "star.circle")!
                    }
                    return
                        .init(
                            id: dataStamp.uuid ?? UUID(),
                            previewImage: image,
                            title: dataStamp.name ?? "No value",
                            sheets: "1 Sheet",
                            date: dataStamp.date ?? "",
                            size: ""
                        )
                }
                completion()
            }
        }
    }
    
    func removeContent(id: UUID) {
        stamps.removeAll {
            $0.id == id
        }
        CoreDataService.shared.removeStamp(withId: id)
    }
}
