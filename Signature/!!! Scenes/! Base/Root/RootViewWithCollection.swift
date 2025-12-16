//
//  RootViewWithCollection.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit

class RootViewWithCollection: BaseRootViewWithNavigation {
    
    // MARK: - Typealiases
    private typealias DataSource = UICollectionViewDiffableDataSource<SectionItem, CellItem>
    private typealias Snapshot = NSDiffableDataSourceSnapshot<SectionItem, CellItem>
    
    // MARK: - Section & Cell items
    private enum SectionItem: Int, Hashable, CaseIterable {
        case documents
    }
    
    private enum CellItem: Hashable {
        case document(DocumentItem)
    }
    
    // MARK: - Model
    struct Model {
        struct Header: Hashable {
            let addIconSystemName: String
            let title: String
        }
        
        let dataIsEmpty: Bool
        let header: Header
        let documents: [DocumentItem]
    }
    
    struct DocumentItem: Hashable {
        let id: UUID
        let previewImage: UIImage?
        let title: String
        let sheets: String
        let date: String
        let size: String
        let trailingIconSystemName: String = "chevron.right.2"
        
        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
        
        static func == (lhs: DocumentItem, rhs: DocumentItem) -> Bool {
            lhs.id == rhs.id
        }
    }
    
    // MARK: - Actions
    enum ActionParent {
        case addNew
        case openDocument(DocumentItem)
        case more(DocumentItem)
        case share(UUID)
        case delete(UUID)
        case tabToAddFile
    }
    
    var actionHandlerParent: (ActionParent) -> Void = { _ in }
    
    // MARK: - ViewModel
    var viewModel: Model? {
        didSet { configure(with: viewModel) }
    }
    
    // MARK: - UI
    private lazy var contentContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = false
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = .init(width: 0, height: 8)
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.black.withAlphaComponent(0.08).cgColor
        return view
    }()
    
    private lazy var controlsContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor ~= 44
        return view
    }()
    
    private lazy var addButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = .black
        view.backgroundColor = .white
        view.layer.cornerRadius = 21
        view.layer.cornerCurve = .continuous
        view.widthAnchor ~= 42
        view.heightAnchor ~= 42
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 4
        view.layer.shadowOffset = .init(width: 1, height: 3)
        view.setImage(UIImage(systemName: "plus"), for: .normal)
        view.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                self.actionHandlerParent(.addNew)
            },
            for: .touchUpInside
        )
        return view
    }()
    
    private lazy var addTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 18, weight: .semibold)
        view.textColor = .black
        view.text = "Add new"
        return view
    }()
    
    private lazy var tabToAddFile: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = #colorLiteral(red: 0.9008976817, green: 0.9008975625, blue: 0.9008976221, alpha: 1)
        view.isHidden = true
        view.heightAnchor ~= 80
        view.layer.cornerRadius = 12
        
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = TextForLatestFilesScene.tabToAddFile
        label.textColor = .black
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        view.addSubview(label)
        label.centerYAnchor ~= view.centerYAnchor
        label.centerXAnchor ~= view.centerXAnchor + 10
        
        let img = UIImageView()
        img.translatesAutoresizingMaskIntoConstraints = false
        img.image = #imageLiteral(resourceName: "latest_files_bg")
        img.widthAnchor ~= 40
        img.heightAnchor ~= 40
        view.addSubview(img)
        img.centerYAnchor ~= label.centerYAnchor
        img.rightAnchor ~= label.leftAnchor - 10
        
        view.addAction(UIAction(handler: { [weak self] _ in
            guard let self else { return }
            self.actionHandlerParent(.tabToAddFile)
        }), for: .touchUpInside)
        return view
    }()
    
    private lazy var collectionView: UICollectionView = {
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout())
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        view.delegate = self
        view.showsVerticalScrollIndicator = false
        view.alwaysBounceVertical = true
        view.contentInset = .init(top: 0, left: 0, bottom: 24, right: 0)
        return view
    }()
    
    // MARK: - DataSource
    private lazy var dataSource: DataSource = {
        let documentRegistration = UICollectionView.CellRegistration<RootDocumentCell, DocumentItem> { [weak self] cell, _, item in
            cell.viewModel = item
            cell.actionHandler = { action in
                guard let self else { return }
                switch action {
                case .more:
                    self.actionHandlerParent(.more(item))
                }
            }
        }
        
        return DataSource(collectionView: collectionView) { collectionView, indexPath, itemIdentifier in
            switch itemIdentifier {
            case .document(let item):
                return collectionView.dequeueConfiguredReusableCell(
                    using: documentRegistration,
                    for: indexPath,
                    item: item
                )
            }
        }
    }()
    
    // MARK: - Lifecycle
    override func setupContent() {
        super.setupContent()
        
        addSubview(contentContainer)
        
        contentContainer.addSubview(controlsContainer)
        contentContainer.addSubview(collectionView)
        contentContainer.addSubview(tabToAddFile)
        
        controlsContainer.addSubview(addButton)
        controlsContainer.addSubview(addTitleLabel)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        contentContainer.topAnchor ~= topTitle.bottomAnchor + 150
        contentContainer.leftAnchor ~= leftAnchor + 16
        contentContainer.rightAnchor ~= rightAnchor - 16
        contentContainer.bottomAnchor ~= safeAreaLayoutGuide.bottomAnchor - 16
        
        controlsContainer.topAnchor ~= contentContainer.topAnchor + 20
        controlsContainer.leftAnchor ~= contentContainer.leftAnchor + 20
        controlsContainer.rightAnchor ~= contentContainer.rightAnchor - 20
        
        tabToAddFile.topAnchor ~= contentContainer.topAnchor + 20
        tabToAddFile.leftAnchor ~= contentContainer.leftAnchor + 20
        tabToAddFile.rightAnchor ~= contentContainer.rightAnchor - 20
        
        addButton.topAnchor ~= controlsContainer.topAnchor
        addButton.leftAnchor ~= controlsContainer.leftAnchor
        
        addTitleLabel.centerYAnchor ~= addButton.centerYAnchor
        addTitleLabel.leftAnchor ~= addButton.rightAnchor + 12
        
        collectionView.topAnchor ~= controlsContainer.bottomAnchor + 10
        collectionView.leftAnchor ~= contentContainer.leftAnchor
        collectionView.rightAnchor ~= contentContainer.rightAnchor
        collectionView.bottomAnchor ~= contentContainer.bottomAnchor
    }
    
    // MARK: - Private helpers
    private func configure(with model: Model?) {
        guard let model else {
            applySnapshot(with: [])
            print("❗️ [RootViewWithCollection] метод `\(#function)` - модель равна nil \n")
            return
        }
        guard model.dataIsEmpty == false else {
            controlsContainer.isHidden = true
            collectionView.isHidden = true
            tabToAddFile.isHidden = false
            print("❗️ [RootViewWithCollection] метод `\(#function)` - во View передан пустой массив с данными \n")
            return
        }
        controlsContainer.isHidden = false
        collectionView.isHidden = false
        tabToAddFile.isHidden = true

        addTitleLabel.text = model.header.title
        addButton.setImage(
            UIImage(systemName: model.header.addIconSystemName),
            for: .normal
        )
        applySnapshot(with: model.documents)
    }
    
    private func applySnapshot(with documents: [DocumentItem]) {
        var snapshot = Snapshot()
        snapshot.appendSections(SectionItem.allCases)
        snapshot.appendItems(documents.map { CellItem.document($0) }, toSection: .documents)
        dataSource.apply(snapshot, animatingDifferences: true)
    }
}

// MARK: - Layout

private extension RootViewWithCollection {
//    static func layout() -> UICollectionViewCompositionalLayout {
//        UICollectionViewCompositionalLayout { _, _ in
//            let itemSize = NSCollectionLayoutSize(
//                widthDimension: .fractionalWidth(1.0),
//                heightDimension: .estimated(50)
//            )
//            let item = NSCollectionLayoutItem(layoutSize: itemSize)
//            let group = NSCollectionLayoutGroup.vertical(
//                layoutSize: itemSize,
//                subitems: [item]
//            )
//            let section = NSCollectionLayoutSection(group: group)
//            section.contentInsets = NSDirectionalEdgeInsets(
//                top: 0,
//                leading: 16,
//                bottom: 0,
//                trailing: 16
//            )
//            section.interGroupSpacing = 22
//            return section
//        }
//    }
    
    func layout() -> UICollectionViewCompositionalLayout {
        var config = UICollectionLayoutListConfiguration(appearance: .plain)
        config.showsSeparators = false
        
        config.trailingSwipeActionsConfigurationProvider = { [weak self] indexPath in
            guard let self,
                  let item = self.dataSource.itemIdentifier(for: indexPath) else { return nil }
            
            switch item {
            case .document(let document):
                
                let shareAction = UIContextualAction(
                    style: .normal,
                    title: nil) { [weak self] _, _, completion in
                        guard let self else { return }
                        self.actionHandlerParent(.share(document.id))
                        completion(true)
                    }
                shareAction.image = UIImage(systemName: "square.and.arrow.up")?
                    .withTintColor(.white, renderingMode: .alwaysOriginal)
                shareAction.backgroundColor = .black
                
                let delete = UIContextualAction(style: .destructive, title: "Delete") { _, _, completion in
                    self.actionHandlerParent(.delete(document.id))
                    var snapshot = self.dataSource.snapshot()
                    snapshot.deleteItems([item])
                    self.dataSource.apply(snapshot, animatingDifferences: true)
                    completion(true)
                }
                delete.image = UIImage(systemName: "trash")
                
                return UISwipeActionsConfiguration(actions: [delete, shareAction ])
            }
        }
        return UICollectionViewCompositionalLayout { _, env in
            
            let section = NSCollectionLayoutSection.list(
                using: config,
                layoutEnvironment: env
            )
            section.interGroupSpacing = 22
            
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 0, leading: 16, bottom: 0, trailing: 16
            )
            return section
        }
    }
}

// MARK: - Delegate

extension RootViewWithCollection: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        switch item {
        case .document(let document):
            actionHandlerParent(.openDocument(document))
        }
    }
    
    // MARK: Swipe Actions

    func collectionView(
            _ collectionView: UICollectionView,
            trailingSwipeActionsConfigurationForItemAt indexPath: IndexPath
            
    ) -> UISwipeActionsConfiguration? {
        
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return nil }
        
        switch item {
            
        case .document(let document):
            let shareAction = UIContextualAction(
                style: .normal,
                title: nil) { [weak self] _, _, completion in
                    guard let self else { return }
                    self.actionHandlerParent(.share(document.id))
                    completion(true)
                }
            shareAction.image = UIImage(systemName: "square.and.arrow.up")?
                .withTintColor(.white, renderingMode: .alwaysOriginal)
            shareAction.backgroundColor = .black
            
            let deleteAction = UIContextualAction(
                style: .destructive,
                title: nil) { [weak self] _, _, completion in
                    guard let self else { return }
                    self.actionHandlerParent(.delete(document.id))
                    
                    var snapshot = self.dataSource.snapshot()
                    snapshot.deleteItems([item])
                    self.dataSource.apply(snapshot, animatingDifferences: true)
                    
                    completion(true)
                }
            deleteAction.image = UIImage(systemName: "deleteAction")?
                .withTintColor(.white, renderingMode: .alwaysOriginal)
            deleteAction.backgroundColor = .red
            
            let conf = UISwipeActionsConfiguration(actions: [ shareAction, deleteAction ])
            conf.performsFirstActionWithFullSwipe = false
            return conf
        }
    }
}




