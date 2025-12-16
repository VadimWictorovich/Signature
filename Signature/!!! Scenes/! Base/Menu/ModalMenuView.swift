//
//  ModalMenuView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 23.09.25.
//

import UIKit

// MARK: View

final class ModalMenuView: View {
    
    // MARK: - Actions
    enum Action {
        case scan
        case files
        case galery
        case create
        case deleteItem
    }
    
    var actionHandler: (Action) -> Void = { _ in }
    
    struct Model {
        let textTitle: String?
        let items: [Item]
        
        struct Item {
            let icon: UIImage?
            let title: String
            let action: Action
        }
    }
    
    var viewModel: Model? {
        didSet {
            guard let viewModel else { return }
            
            if let titl = viewModel.textTitle {
                title.text = titl
            }
            
            viewModel.items.forEach { itemModel in
                let item = ModalMenuItem()
                item.viewModel = itemModel
                
                item.actionHandler = { [weak self] action in
                    guard let self else { return }
                    switch action {
                    case .tap:
                        self.actionHandler(itemModel.action)
                    }
                }
                stack.addArrangedSubview(item)
            }
        }
    }
    
    private lazy var title: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.text = TextForLatestFilesScene.chooseOption
        view.textAlignment = .center
        view.textColor = .black
        view.font = .systemFont(ofSize: 18, weight: .semibold)
        view.numberOfLines = 1
        return view
    }()
    
    private lazy var stack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 12
        view.distribution = .fillEqually
        return view
    }()
    
    override func setupContent() {
        backgroundColor = #colorLiteral(red: 0.9008976817, green: 0.9008975625, blue: 0.9008976221, alpha: 1)
        
        addSubview(title)
        addSubview(stack)
    }
    
    override func setupLayout() {
        
        title.topAnchor ~= topAnchor + 30
        title.centerXAnchor ~= centerXAnchor
        
        stack.topAnchor ~= title.bottomAnchor + 20
        stack.leftAnchor ~= leftAnchor + 16
        stack.rightAnchor ~= rightAnchor - 16
    }
}

// MARK: Item

fileprivate final class ModalMenuItem: View {
    
    enum Action {
        case tap
    }
    
    var actionHandler: (Action) -> Void = { _ in }
    
    var viewModel: ModalMenuView.Model.Item? {
        didSet {
            guard let viewModel else { return }
            icon.image = viewModel.icon
            title.text = viewModel.title
        }
    }
    
    private lazy var btn: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.addAction(UIAction(handler: { [weak self] _ in
            guard let self else { return }
            self.actionHandler(.tap)
            
        }), for: .touchUpInside)
//        view.widthAnchor ~= 90
//        view.layer.cornerRadius = 12
        return view
    }()
    
    private lazy var icon: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = .black
        view.widthAnchor ~= 18
        view.heightAnchor ~= 18
        return view
    }()
    
    private lazy var title: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textColor = .black
        view.textAlignment = .left
        view.numberOfLines = 1
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        return view
    }()
    
    private lazy var strl: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.image = UIImage(systemName: "chevron.right")
        view.contentMode = .scaleAspectFit
        view.widthAnchor ~= 18
        view.heightAnchor ~= 18
        return view
    }()
    
    override func setupContent() {
        addSubview(btn)
        addSubview(icon)
        addSubview(title)
        addSubview(strl)
    }
    
    override func setupLayout() {
        heightAnchor ~= 56
        layer.cornerRadius = 12
        clipsToBounds = true
        
        btn.pinToSuperview()
        
        icon.centerYAnchor ~= btn.centerYAnchor
        icon.leftAnchor ~= btn.leftAnchor + 8
        
        title.centerYAnchor ~= btn.centerYAnchor
        title.leftAnchor ~= icon.rightAnchor + 10
        
        strl.centerYAnchor ~= btn.centerYAnchor
        strl.rightAnchor ~= btn.rightAnchor - 8
    }
}
