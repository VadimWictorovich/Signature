//
//  SignatureView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit

final class SignatureView: BaseRootViewWithNavigation {
    
    // MARK: - Typealiases
    private typealias DataSource = UICollectionViewDiffableDataSource<SectionItem, CellItem>
    private typealias Snapshot = NSDiffableDataSourceSnapshot<SectionItem, CellItem>
    
    // MARK: - Section & Cell items
    private enum SectionItem: Int, Hashable, CaseIterable {
        case signatures
        case add
    }
    
    private enum CellItem: Hashable {
        case signature(SignatureItem)
        case add(AddSignatureModel)
    }
    
    // MARK: - Model
    struct Model {
        let setTopTitleText: String
        let signatures: [SignatureItem]
        let addSignature: AddSignatureModel
        var isList: Bool = false
    }
    
    struct SignatureItem: Hashable {
        let id: UUID
        let title: String
        let date: String
        let image: UIImage
        let moreIconSystemName: String = "ellipsis"
    }
    
    struct AddSignatureModel: Hashable {
        let id: UUID
        let title: String
        let iconSystemName: String = "plus"
    }
    
    // MARK: - Actions
    enum ActionChild {
        case select(SignatureItem)
        case more(SignatureItem)
        case add
    }
    var actionHandlerChild: (ActionChild) -> Void = { _ in }
    
    // MARK: - ViewModel
    var viewModel: Model? {
        didSet {
            configure(with: viewModel)
        }
    }
    
    // MARK: - UI
    private lazy var collectionView: UICollectionView = {
        let view = UICollectionView(frame: .zero, collectionViewLayout: Self.layout())
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        view.delegate = self
        view.showsVerticalScrollIndicator = false
        view.contentInset = .init(top: 0, left: 0, bottom: 24, right: 0)
        return view
    }()
    
    // MARK: - DataSource
    private lazy var dataSource: DataSource = {
        let signatureRegistration = UICollectionView.CellRegistration<SignatureCell, SignatureItem> { [weak self] cell, _, item in
            cell.viewModel = item
            cell.actionHandler = { action in
                guard let self else { return }
                switch action {
                case .more:
                    self.actionHandlerChild(.more(item))
                }
            }
        }
        
        let addRegistration = UICollectionView.CellRegistration<AddSignatureCell, AddSignatureModel> { cell, _, item in
            cell.viewModel = item
        }
        
        return DataSource(collectionView: collectionView) { collectionView, indexPath, itemIdentifier in
            switch itemIdentifier {
            case .signature(let item):
                return collectionView.dequeueConfiguredReusableCell(using: signatureRegistration, for: indexPath, item: item)
            case .add(let item):
                return collectionView.dequeueConfiguredReusableCell(using: addRegistration, for: indexPath, item: item)
            }
        }
    }()
    
    // MARK: - Lifecycle
    override func setupContent() {
        super.setupContent()
        
        needToHideBg = true
        needToHideBackButton = true
        needToHideRightButton = true
        
        addSubview(collectionView)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        collectionView.topAnchor ~= topTitle.bottomAnchor + 44
        collectionView.leftAnchor ~= leftAnchor + 16
        collectionView.rightAnchor ~= rightAnchor - 16
        collectionView.bottomAnchor ~= safeAreaLayoutGuide.bottomAnchor
    }
    
    // MARK: - Private helpers
    private func configure(with model: Model?) {
        guard let model else {
            applySnapshot(signatures: [], addModel: nil)
            return
        }
        setTextTitle = model.setTopTitleText
        applySnapshot(signatures: model.signatures, addModel: model.isList ? nil : model.addSignature)
    }
    
    private func applySnapshot(signatures: [SignatureItem], addModel: AddSignatureModel?) {
        var snapshot = Snapshot()
        snapshot.appendSections(SectionItem.allCases)
        snapshot.appendItems(signatures.map { CellItem.signature($0) }, toSection: .signatures)
        if let addModel {
            snapshot.appendItems([.add(addModel)], toSection: .add)
        }
        dataSource.apply(snapshot, animatingDifferences: true)
    }
}

// MARK: - UICollectionViewDelegate

extension SignatureView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        switch item {
        case .signature(let signature):
            actionHandlerChild(.select(signature))
        case .add:
            actionHandlerChild(.add)
        }
    }
}

// MARK: - Cells

final class SignatureCell: UICollectionViewCell {
    
    var viewModel: SignatureView.SignatureItem? {
        didSet { content.viewModel = viewModel }
    }
    
    var actionHandler: (SignatureCellContent.Action) -> Void {
        get { content.actionHandler }
        set { content.actionHandler = newValue }
    }
    
    private lazy var content: SignatureCellContent = {
        let view = SignatureCellContent()
        contentView.addSubview(view)
        view.pinToSuperview()
        return view
    }()
}

final class AddSignatureCell: UICollectionViewCell {
    
    var viewModel: SignatureView.AddSignatureModel? {
        didSet { content.viewModel = viewModel }
    }
    
    private lazy var content: AddSignatureCellContent = {
        let view = AddSignatureCellContent()
        contentView.addSubview(view)
        view.pinToSuperview()
        return view
    }()
}

// MARK: - Signature cell content

final class SignatureCellContent: View {
    
    enum Action {
        case more
    }
    var actionHandler: (Action) -> Void = { _ in }
    
    var viewModel: SignatureView.SignatureItem? {
        didSet {
            guard let vm = viewModel else { return }
            titleLabel.text = vm.title
            dateLabel.text = vm.date
            signatureImageView.image = vm.image
            moreButton.setImage(UIImage(systemName: vm.moreIconSystemName), for: .normal)
        }
    }
    
    // MARK: - UI
    private lazy var containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = #colorLiteral(red: 0.9008976817, green: 0.9008975625, blue: 0.9008976221, alpha: 1)
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.06).cgColor
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = .init(width: 0, height: 4)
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
    
    private lazy var dateLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 13, weight: .regular)
        view.textColor = .systemGray
        view.numberOfLines = 1
        return view
    }()
    
    private lazy var moreButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = .black
        view.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                self.actionHandler(.more)
            },
            for: .touchUpInside
        )
        view.widthAnchor ~= 20
        view.heightAnchor ~= 20
        view.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        return view
    }()
    
    private lazy var signatureImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.layer.cornerRadius = 16
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        view.backgroundColor = .white
        view.heightAnchor ~= 96
        return view
    }()
    
    override func setupContent() {
        super.setupContent()
        
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(dateLabel)
        containerView.addSubview(moreButton)
        containerView.addSubview(signatureImageView)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        containerView.pinToSuperview(padding: 4)
        
        titleLabel.topAnchor ~= containerView.topAnchor + 16
        titleLabel.leftAnchor ~= containerView.leftAnchor + 16
        titleLabel.rightAnchor <= moreButton.leftAnchor - 8
        
        moreButton.centerYAnchor ~= titleLabel.centerYAnchor
        moreButton.rightAnchor ~= containerView.rightAnchor - 12
        
        dateLabel.topAnchor ~= titleLabel.bottomAnchor + 4
        dateLabel.leftAnchor ~= titleLabel.leftAnchor
        dateLabel.rightAnchor <= containerView.rightAnchor - 16
        
        signatureImageView.topAnchor ~= dateLabel.bottomAnchor + 12
        signatureImageView.leftAnchor ~= containerView.leftAnchor + 16
        signatureImageView.rightAnchor ~= containerView.rightAnchor - 16
        signatureImageView.bottomAnchor ~= containerView.bottomAnchor - 16
    }
}

// MARK: - Add signature content

final class AddSignatureCellContent: View {
    
    var viewModel: SignatureView.AddSignatureModel? {
        didSet {
            guard let vm = viewModel else { return }
            titleLabel.text = vm.title
            iconImageView.image = UIImage(systemName: vm.iconSystemName)
        }
    }
    
    // MARK: - UI
    private lazy var containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = #colorLiteral(red: 0.9008976817, green: 0.9008975625, blue: 0.9008976221, alpha: 1)
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        return view
    }()
    
    private lazy var iconBackgroundView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = #colorLiteral(red: 0.8522332311, green: 0.8522331715, blue: 0.8522332311, alpha: 1)
        view.layer.cornerRadius = 36
        view.layer.cornerCurve = .continuous
        view.widthAnchor ~= 72
        view.heightAnchor ~= 72
        return view
    }()
    
    private lazy var iconImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = .white
        view.contentMode = .scaleAspectFit
        view.widthAnchor ~= 40
        view.heightAnchor ~= 40
        view.image = UIImage(systemName: "plus")
        return view
    }()
    
    private lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 22, weight: .bold)
        view.textColor = .systemGray
        view.textAlignment = .center
        view.text = "Add Signature"
        return view
    }()
    
    override func setupContent() {
        super.setupContent()
        
        addSubview(containerView)
        containerView.addSubview(iconBackgroundView)
        iconBackgroundView.addSubview(iconImageView)
        containerView.addSubview(titleLabel)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        containerView.pinToSuperview(padding: 4)
        
        iconBackgroundView.centerXAnchor ~= containerView.centerXAnchor
        iconBackgroundView.topAnchor ~= containerView.topAnchor + 24
        
        iconImageView.centerXAnchor ~= iconBackgroundView.centerXAnchor
        iconImageView.centerYAnchor ~= iconBackgroundView.centerYAnchor
        
        titleLabel.topAnchor ~= iconBackgroundView.bottomAnchor + 16
        titleLabel.centerXAnchor ~= containerView.centerXAnchor
        titleLabel.bottomAnchor ~= containerView.bottomAnchor - 24
    }
}

// MARK: - Layout

private extension SignatureView {
    static func layout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { sectionIndex, _ in
            let section = SectionItem.allCases[sectionIndex]
            switch section {
            case .signatures:
                let itemSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(0.5),
                    heightDimension: .estimated(200)
                )
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                item.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8)
                let groupSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .estimated(220)
                )
                let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item, item])
                group.interItemSpacing = .fixed(0)
                let section = NSCollectionLayoutSection(group: group)
                section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 24, trailing: 0)
                section.interGroupSpacing = 16
                return section
            case .add:
                let itemSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .estimated(200)
                )
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
                let section = NSCollectionLayoutSection(group: group)
                section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                section.interGroupSpacing = 0
                return section
            }
        }
    }
}
