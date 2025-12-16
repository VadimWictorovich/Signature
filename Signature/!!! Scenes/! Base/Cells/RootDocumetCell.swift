//
//  RootDocumetCell.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit

// MARK: - Documents cell

final class RootDocumentCell: UICollectionViewCell {
    
    var viewModel: RootViewWithCollection.DocumentItem? {
        didSet { content.viewModel = viewModel }
    }
    
    var actionHandler: (DocumentCellContent.Action) -> Void {
        get { content.actionHandler }
        set { content.actionHandler = newValue }
    }
    
    private lazy var content: DocumentCellContent = {
        let view = DocumentCellContent()
        contentView.addSubview(view)
        view.pinToSuperview()
        return view
    }()
}

// MARK: - Documents content


final class DocumentCellContent: View {
    
    struct Appearance {
        let backgroundColor: UIColor = .white
        let cornerRadius: CGFloat = 18
    }
    
    enum Action {
        case more
    }
    var actionHandler: (Action) -> Void = { _ in }
    
    var viewModel: RootViewWithCollection.DocumentItem? {
        didSet {
            guard let vm = viewModel else { return }
            previewImageView.image = vm.previewImage
            titleLabel.text = vm.title
            sheetsLabel.text = vm.sheets
            dateLabel.text = vm.date
            sizeLabel.text = vm.size
            trailingButton.setImage(
                UIImage(systemName: vm.trailingIconSystemName),
                for: .normal
            )
        }
    }
    
    private let appearance = Appearance()
    
    // MARK: UI
    private lazy var containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = appearance.backgroundColor
        view.layer.cornerRadius = appearance.cornerRadius
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        view.backgroundColor = #colorLiteral(red: 0.9008976817, green: 0.9008975625, blue: 0.9008976221, alpha: 1)
        return view
    }()
    
    private lazy var previewImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFill
        view.layer.cornerRadius = 12
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        view.widthAnchor ~= 60
        view.heightAnchor ~= 60
        view.backgroundColor = .white
        return view
    }()
    
    private lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.textColor = .black
        view.numberOfLines = 1
        return view
    }()
    
    private lazy var sheetsLabel: UILabel = makeMetaLabel()
    private lazy var dateLabel: UILabel = makeMetaLabel()
    private lazy var sizeLabel: UILabel = makeMetaLabel()
    
    private lazy var metaStack: UIStackView = {
        let view = UIStackView(arrangedSubviews: [sheetsLabel, dateLabel, sizeLabel])
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .horizontal
        view.spacing = 12
        view.alignment = .leading
        return view
    }()
    
    private lazy var trailingButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.setImage(UIImage(systemName: "chevron.right"), for: .normal)
        view.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                self.actionHandler(.more)
            },
            for: .touchUpInside
        )
        view.widthAnchor ~= 18
        view.heightAnchor ~= 18
        return view
    }()
    
    override func setupContent() {
        super.setupContent()
        
        addSubview(containerView)
        containerView.addSubview(previewImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(metaStack)
        containerView.addSubview(trailingButton)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        containerView.pinToSuperview()
        
        previewImageView.topAnchor ~= containerView.topAnchor + 6
        previewImageView.leftAnchor ~= containerView.leftAnchor + 6
        previewImageView.bottomAnchor ~= containerView.bottomAnchor - 6
        
        trailingButton.centerYAnchor ~= containerView.centerYAnchor
        trailingButton.rightAnchor ~= containerView.rightAnchor - 16
        
        titleLabel.topAnchor ~= previewImageView.topAnchor + 6
        titleLabel.leftAnchor ~= previewImageView.rightAnchor + 16
        titleLabel.rightAnchor ~= trailingButton.leftAnchor - 12
        
        metaStack.topAnchor ~= titleLabel.bottomAnchor + 8
        metaStack.leftAnchor ~= titleLabel.leftAnchor
        metaStack.rightAnchor <= trailingButton.leftAnchor - 12
        metaStack.bottomAnchor ~= containerView.bottomAnchor - 12
    }
    
    private func makeMetaLabel() -> UILabel {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 13, weight: .regular)
        view.textColor = .systemGray
        view.numberOfLines = 1
        return view
    }
}
