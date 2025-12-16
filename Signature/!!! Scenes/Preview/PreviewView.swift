//
//  PreviewView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 23.09.25.
//

import UIKit

final class PreviewView: BaseRootViewWithNavigation {
    
    enum ActionChild {
        case selectedImage(Int)
        case plus
        
        case setStamp
        case setSignature
        case setInitials
        
        case save
        case cancel
    }
    
    var actionHandlerChild: (ActionChild) -> Void = { _ in }
    
    struct Model {
        let needToHideBackButton: Bool
        let needToHideTitle: Bool
        let needToHideRightButton: Bool
        let setTextTitle: String?
        let setNameImgRightButton: String?
        
        var images: [UIImage]
    }
    
    var viewModel: Model? {
        didSet {
            guard let viewModel else { return }
            
            needToHideBackButton = viewModel.needToHideBackButton
            needToHideTopTitle = viewModel.needToHideTitle
            needToHideRightButton = viewModel.needToHideRightButton
            
            if let topTitle = viewModel.setTextTitle {
                setTextTitle = topTitle
            }
            if let rightButtonName = viewModel.setNameImgRightButton {
                setRightButtonImg = rightButtonName
            }
            
            let imagePlus = UIImage(
                systemName: "plus.circle.fill")!
                .withTintColor(
                    #colorLiteral(red: 0.001365496079, green: 0.4794376493, blue: 1, alpha: 1),
                    renderingMode: .alwaysOriginal
                )
            var imgs = viewModel.images
            imgs.append(imagePlus)
            scanedPictures = imgs
            
            thumbnailsCollection.reloadData()
        }
    }
    
    var mode: Mode = .latestFiles {
        didSet {
            switch mode {
            case .latestFiles:
                thumbnailsCollection.isHidden = false
                tabView.isHidden = false
            case .stamp, .signature:
                thumbnailsCollection.isHidden = true
                tabView.isHidden = true
            case .initials:
                break
            }
        }
    }
    
    private var scanedPictures: [UIImage] = []
    
    var selectedImage: Int? {
        didSet {
            if let selectedImage, let viewModel {
                previewImage.image = viewModel.images[selectedImage]
            }
        }
    }
    
    var showCustomMenu: Bool = false {
        didSet {
            customMenu.isHidden = !showCustomMenu
        }
    }
    
    private lazy var customMenu: CustomMenu = {
        let view = CustomMenu()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor ~= 160
        view.heightAnchor ~= 90
        view.buttons = [TextForModalMenuScene.save, TextForModalMenuScene.cancel]
        view.isHidden = true
        view.actionHandler = { [weak self] index in
            guard let self else { return }
            if index == 0 {
                self.actionHandlerChild(.save)
            }
            else if index == 1 {
                self.actionHandlerChild(.cancel)
            }
        }
        return view
    }()
    
    lazy var previewImage: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.backgroundColor = .white
        view.isUserInteractionEnabled = true
        return view
    }()
    
    private lazy var thumbnailsCollection: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.itemSize = .init(width: 60, height: 80)
        
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.showsHorizontalScrollIndicator = false
        view.backgroundColor = .clear
        view.delegate = self
        view.dataSource = self
        view.register(PreviewCell.self, forCellWithReuseIdentifier: "ThumbnailCell")
        return view
    }()
    
    private lazy var tabView: PreviewTabView = {
        let view = PreviewTabView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.actionHandlerPreviewTab = { [weak self] action in
            guard let self else { return }
            
            switch action {
            case .stamp:
                self.actionHandlerChild(.setStamp)
            case .signature:
                self.actionHandlerChild(.setSignature)
            case .initials:
                self.actionHandlerChild(.setInitials)
            }
        }
        return view
    }()
    
    override func setupContent() {
        super.setupContent()
        addSubview(thumbnailsCollection)
        addSubview(previewImage)
        addSubview(tabView)
        addSubview(customMenu)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        thumbnailsCollection.leadingAnchor ~= leadingAnchor + 16
        thumbnailsCollection.trailingAnchor ~= trailingAnchor - 16
        thumbnailsCollection.heightAnchor ~= 100
        thumbnailsCollection.bottomAnchor ~= bottomAnchor - 110
        
        previewImage.topAnchor ~= backButton.bottomAnchor + 5
        previewImage.leftAnchor ~= leftAnchor
        previewImage.rightAnchor ~= rightAnchor
        previewImage.bottomAnchor ~= thumbnailsCollection.topAnchor - 15
        
        tabView.centerXAnchor ~= centerXAnchor
        tabView.bottomAnchor ~= bottomAnchor - 30
        
        customMenu.topAnchor ~= rightButton.bottomAnchor - 5
        customMenu.rightAnchor ~= rightButton.centerXAnchor
    }
}

extension PreviewView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return scanedPictures.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "ThumbnailCell",
            for: indexPath
        ) as! PreviewCell
        
        if scanedPictures != [] {
            let image = scanedPictures[indexPath.item]
            cell.image = image
        }
        return cell
    }
}

extension PreviewView: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if indexPath.item == scanedPictures.count - 1 {
            self.actionHandlerChild(.plus)
            return
        }
           
        if let cell = collectionView.cellForItem(at: indexPath) {
            cell.isSelected = true
            self.actionHandlerChild(.selectedImage(indexPath.item))
        }
        
        // если нужно снять выделение по повторному тапу
//        if let selected = collectionView.indexPathsForSelectedItems,
//           selected.contains(indexPath) {
//            collectionView.deselectItem(at: indexPath, animated: true)
//        }
    }
}
