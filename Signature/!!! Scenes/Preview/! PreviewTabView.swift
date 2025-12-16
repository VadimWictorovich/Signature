//
//  PreviewTabView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 24.09.25.
//

import UIKit

final class PreviewTabView: View {
    
    enum ActionPreviewTab {
        case stamp
        case signature
        case initials
    }
    
    var actionHandlerPreviewTab: (ActionPreviewTab) -> Void = { _ in }
    
    private lazy var stack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .horizontal
        view.spacing = 16
        view.distribution = .fillEqually
        return view
    }()
    
    private lazy var stamp: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor ~= 40
        view.heightAnchor ~= 40
        view.layer.cornerRadius = 20
        view.setImage(#imageLiteral(resourceName: "con_10").withTintColor(.blue, renderingMode: .alwaysTemplate)
                                , for: .normal)
        view.addAction(UIAction(handler: { [weak self] _ in
            guard let self else { return }
            self.actionHandlerPreviewTab(.stamp)
        }), for: .touchUpInside
        )
        view.backgroundColor = .white
        view.imageEdgeInsets = .init(top: 10, left: 10, bottom: 10, right: 10)
        return view
    }()
    
    private lazy var signature: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor ~= 40
        view.heightAnchor ~= 40
        view.layer.cornerRadius = 20
        view.setImage(#imageLiteral(resourceName: "con_4").withTintColor(.blue, renderingMode: .alwaysTemplate)
                                , for: .normal)
        view.addAction(UIAction(handler: { [weak self] _ in
            guard let self else { return }
            self.actionHandlerPreviewTab(.signature)
        }), for: .touchUpInside
        )
        view.backgroundColor = .white
        view.imageEdgeInsets = .init(top: 10, left: 10, bottom: 10, right: 10)
        return view
    }()
    
    private lazy var initials: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.widthAnchor ~= 40
        view.heightAnchor ~= 40
        view.layer.cornerRadius = 20
        view.setImage(#imageLiteral(resourceName: "con_9").withTintColor(.blue, renderingMode: .alwaysTemplate)
                                , for: .normal)
        view.addAction(UIAction(handler: { [weak self] _ in
            guard let self else { return }
            self.actionHandlerPreviewTab(.initials)
        }), for: .touchUpInside
        )
        view.imageView?.contentMode = .scaleAspectFit
        view.backgroundColor = .white
        view.imageEdgeInsets = .init(top: 10, left: 10, bottom: 10, right: 10)
        return view
    }()
    
    override func setupContent() {
        backgroundColor = #colorLiteral(red: 0.9008976817, green: 0.9008975625, blue: 0.9008976221, alpha: 1)
        addSubview(stack)
        stack.addArrangedSubview(stamp)
        stack.addArrangedSubview(signature)
        stack.addArrangedSubview(initials)
    }
    
    override func setupLayout() {
        heightAnchor ~= 60
        widthAnchor ~= 200
        layer.cornerRadius = 30
        
//        stack.pinToSuperview(padding: 8)
        stack.centerYAnchor ~= centerYAnchor
        stack.centerXAnchor ~= centerXAnchor
    }
}
