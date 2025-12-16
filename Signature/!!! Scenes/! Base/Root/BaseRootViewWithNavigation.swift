//
//  BaseRootViewWithNavigation.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit

class BaseRootViewWithNavigation: BaseRootView {
    
    // MARK: Actions
    
    enum Action {
        case back
        case rightAction
    }
    
    var actionHandler: (Action) -> Void = { _ in }
    
    // MARK: Set value
    
    
    var setTextTitle: String? {
        didSet {
            if let setTextTitle {
                topTitle.text = setTextTitle
            }
        }
    }
    
    var setBgImage: String? {
        didSet {
            if let setBgImage {
                bgImage.image = UIImage(named: setBgImage)
            }
        }
    }
    
    var setBackButtonImg: String = "chevron.left" {
        didSet {
            backButton.setBackgroundImage(UIImage(systemName: setBackButtonImg), for: .normal)
            
        }
    }
    
    var setRightButtonImg: String = "ellipsis" {
        didSet {
            rightButton.setBackgroundImage(UIImage(systemName: setRightButtonImg), for: .normal)
        }
    }
    
    // MARK: Hide
    
    var needToHideBackButton: Bool = false {
        didSet {
            if needToHideBackButton == true {
                backButton.isHidden = true
            }
        }
    }
    
    var needToHideTopTitle: Bool = false {
        didSet {
            if needToHideTopTitle == true {
                topTitle.isHidden = true
            }
        }
    }
    
    var needToHideRightButton: Bool = false {
        didSet {
            if needToHideRightButton == true {
                rightButton.isHidden = true
            }
        }
    }
    
    var needToHideBg: Bool = false {
        didSet {
            if needToHideBg == true {
                bgImage.isHidden = true
            }
        }
    }

    // MARK: UI elements
    
    private(set) lazy var backButton: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.imageView?.contentMode = .scaleAspectFit
        view.setImage(
            UIImage(systemName: setBackButtonImg),
            for: .normal
        )
        view.tintColor = #colorLiteral(red: 0.2316927612, green: 0.4989597201, blue: 0.9967083335, alpha: 1)
        view.addAction(
            UIAction(
                handler: { [weak self] _ in
                    guard let self else { return }
                    self.actionHandler(.back)
            }),
            for: .touchUpInside
        )
        view.widthAnchor ~= 50
        view.heightAnchor ~= 50
        if let image = view.imageView?.image {
            let resizedImage = image.withConfiguration(
                UIImage.SymbolConfiguration(pointSize: 25)
            )
            view.setImage(resizedImage, for: .normal)
        }

        return view
    }()
    
    private(set) lazy var topTitle: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = .black
        view.font = .systemFont(ofSize: 22, weight: .semibold)
        view.textAlignment = .center
        return view
    }()
    
    private(set) lazy var rightButton: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.imageView?.contentMode = .scaleAspectFit
        view.tintColor = .black
        view.setImage(
            UIImage(systemName: setRightButtonImg), for: .normal
        )
        view.addAction(
            UIAction(
                handler: { [weak self] _ in
                    guard let self else { return }
                    self.actionHandler( .rightAction )
            }),
            for: .touchUpInside
        )
        view.widthAnchor ~= 50
        view.heightAnchor ~= 50
        if let image = view.imageView?.image {
            let resizedImage = image.withConfiguration(
                UIImage.SymbolConfiguration(pointSize: 25)
            )
            view.setImage(resizedImage, for: .normal)
        }
        return view
    }()
    
    private(set) lazy var bgImage: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
//        view.contentMode = .scaleAspectFit
        view.widthAnchor ~= 150
        view.heightAnchor ~= 300
        return view
    }()
    
    // MARK: Override meth
    
    override func setupContent() {
        super.setupContent()
        
        addSubview(backButton)
        addSubview(topTitle)
        addSubview(rightButton)
        addSubview(bgImage)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        backButton.topAnchor ~= topAnchor + 70
        backButton.leftAnchor ~= leftAnchor + 16
        
        topTitle.centerYAnchor ~= backButton.centerYAnchor
        topTitle.centerXAnchor ~= centerXAnchor
        
        rightButton.centerYAnchor ~= backButton.centerYAnchor
        rightButton.rightAnchor ~= rightAnchor - 16
        
        bgImage.topAnchor ~= topTitle.bottomAnchor + 100
        bgImage.centerXAnchor ~= centerXAnchor
    }
}
