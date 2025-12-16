//
//  PreviewCell.swift
//  Signature
//
//  Created by Вадим Игнатенко on 23.09.25.
//

import UIKit

// ---------------------------------------
// MARK: PreviewCell
// ---------------------------------------

final class PreviewCell: UICollectionViewCell {
    
    var image: UIImage? {
        didSet {
            if let image {
                content.image = image
            }
        }
    }
    
    override var isSelected: Bool {
        didSet {
            content.isSelected = isSelected
        }
    }
    
    private lazy var content: PreviewContent = {
        let view = PreviewContent()
        contentView.addSubview(view)
        view.pinToSuperview()
        return view
    }()
}

// ---------------------------------------
// MARK: PreviewContent
// ---------------------------------------

final class PreviewContent: View {
    
    var image: UIImage? {
        didSet {
            if let image {
                imgView.image = image
            }
        }
    }
    
    var isSelected: Bool = false {
        didSet {
            layer.borderWidth = isSelected ? 3 : 0
        }
    }
    
    private lazy var imgView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
//        view.heightAnchor ~= 56
//        view.layer.cornerRadius = 8
        view.clipsToBounds = true
        return view
    }()
    
    override func setupContent() {
        backgroundColor = .white
        layer.cornerRadius = 8
        layer.borderColor = #colorLiteral(red: 0.05792538077, green: 0.3739779592, blue: 0.9639977813, alpha: 1)
        clipsToBounds = true
        addSubview(imgView)
    }
    
    override func setupLayout() {
        imgView.pinToSuperview()
    }
}
