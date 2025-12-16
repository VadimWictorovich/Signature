

import UIKit

final class HomeView: BaseRootView {

    struct Model {
        struct Header {
            let image: UIImage?
            let title: String
        }

        struct LatestFileMeta {
            let title: String
            let value: String
        }

        struct LatestFileActionItem {
            let icon: UIImage?
            let tintColor: UIColor
            let backgroundColor: UIColor
            let accessibilityLabel: String?
        }

        struct LatestFile {
            let previewImage: UIImage?
            let badgeTitle: String?
            let badgeBackgroundColor: UIColor
            let badgeTitleColor: UIColor
            let title: String
            let meta: [LatestFileMeta]
            let actions: [LatestFileActionItem]
            var isPlaceholder: Bool = false
        }

        enum QuickActionStyle {
            case primary
            case secondary
        }

        struct QuickAction {
            let id: HomeViewController.QuickID
            let icon: UIImage?
            let title: String
            let subtitle: String
            let backgroundColor: UIColor
            let iconBackgroundColor: UIColor
            let titleColor: UIColor
            let subtitleColor: UIColor
            let accessoryBackgroundColor: UIColor
            let accessoryIcon: UIImage?
            let style: QuickActionStyle
        }

        let header: Header
        let latestSectionTitle: String
        let latestSectionActionTitle: String
        let latestFile: LatestFile?
        let quickActionsSectionTitle: String
        let quickActions: [QuickAction]
    }

    enum Action {
        case seeAllLatest
        case latestFile
        case latestFileAction(index: Int)
        case quickAction(HomeViewController.QuickID)
        case placeholderAction
    }
    var actionHandler: (Action) -> Void = { _ in }

    var viewModel: Model? {
        didSet {
            configure(with: viewModel)
        }
    }

    // MARK: - UI
    private lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.showsVerticalScrollIndicator = false
        view.alwaysBounceVertical = true
        return view
    }()

    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var stackView: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 24
        view.isLayoutMarginsRelativeArrangement = true
        view.layoutMargins = .init(top: 24, left: 16, bottom: 32, right: 16)
        return view
    }()

    private lazy var headerContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var headerImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        return view
    }()

    private lazy var latestHeaderContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var latestTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 32, weight: .bold)
        view.textColor = .black
        view.numberOfLines = 1
        return view
    }()

    private lazy var latestSeeAllButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setTitleColor(#colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1), for: .normal)
        view.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        view.setTitle("", for: .normal)
        view.setImage(UIImage(systemName: "arrow.right"), for: .normal)
        view.tintColor = #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1)
        view.semanticContentAttribute = .forceRightToLeft
        view.contentHorizontalAlignment = .trailing
        view.addAction(UIAction { [weak self] _ in
            self?.actionHandler(.seeAllLatest)
        }, for: .touchUpInside)
        return view
    }()

    private lazy var latestFileContent: HomeLatestFileContent = {
        let view = HomeLatestFileContent()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .open:
                self.actionHandler(viewModel?.latestFile?.isPlaceholder ?? false ? .placeholderAction : .latestFile)
            case .trailing(let index):
                self.actionHandler(.latestFileAction(index: index))
            }
        }
        return view
    }()

    private lazy var quickActionsTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 28, weight: .bold)
        view.textColor = .black
        view.numberOfLines = 1
        return view
    }()

    private lazy var quickActionsContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var primaryQuickActionsStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 12
        return view
    }()

    private lazy var secondaryQuickActionsStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 12
        return view
    }()

    private lazy var primaryQuickActionsWidthConstraint: NSLayoutConstraint = {
        primaryQuickActionsStack.widthAnchor.constraint(
            equalTo: quickActionsContainer.widthAnchor,
            multiplier: 0.6
        )
    }()

    private lazy var secondaryLeadingWithPrimaryConstraint: NSLayoutConstraint = {
        secondaryQuickActionsStack.leftAnchor.constraint(
            equalTo: primaryQuickActionsStack.rightAnchor,
            constant: 12
        )
    }()

    private lazy var secondaryLeadingWithoutPrimaryConstraint: NSLayoutConstraint = {
        secondaryQuickActionsStack.leftAnchor.constraint(equalTo: quickActionsContainer.leftAnchor)
    }()

    private lazy var primaryTrailingConstraint: NSLayoutConstraint = {
        primaryQuickActionsStack.rightAnchor.constraint(equalTo: quickActionsContainer.rightAnchor)
    }()

    private var quickActionViews: [HomeViewController.QuickID : HomeQuickActionButton] = [:]

    // MARK: - Lifecycle
    override func setupContent() {
        super.setupContent()

        addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)

        stackView.addArrangedSubview(headerContainer)
        stackView.addArrangedSubview(latestHeaderContainer)
        stackView.addArrangedSubview(latestFileContent)
        stackView.addArrangedSubview(quickActionsTitleLabel)
        stackView.addArrangedSubview(quickActionsContainer)

        stackView.setCustomSpacing(32, after: headerContainer)
        stackView.setCustomSpacing(28, after: latestHeaderContainer)
        stackView.setCustomSpacing(24, after: quickActionsTitleLabel)

        headerContainer.addSubview(headerImageView)

        latestHeaderContainer.addSubview(latestTitleLabel)
        latestHeaderContainer.addSubview(latestSeeAllButton)

        quickActionsContainer.addSubview(primaryQuickActionsStack)
        quickActionsContainer.addSubview(secondaryQuickActionsStack)

        primaryQuickActionsStack.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        primaryQuickActionsStack.setContentHuggingPriority(.defaultLow, for: .horizontal)
        secondaryQuickActionsStack.setContentCompressionResistancePriority(.required, for: .horizontal)
        secondaryQuickActionsStack.setContentHuggingPriority(.required, for: .horizontal)
    }

    override func setupLayout() {
        super.setupLayout()

        scrollView.topAnchor ~= safeAreaLayoutGuide.topAnchor
        scrollView.leftAnchor ~= leftAnchor
        scrollView.rightAnchor ~= rightAnchor
        scrollView.bottomAnchor ~= bottomAnchor

        contentView.topAnchor ~= scrollView.topAnchor
        contentView.leftAnchor ~= scrollView.leftAnchor
        contentView.rightAnchor ~= scrollView.rightAnchor
        contentView.bottomAnchor ~= scrollView.bottomAnchor
        contentView.widthAnchor ~= scrollView.widthAnchor

        stackView.topAnchor ~= contentView.topAnchor
        stackView.leftAnchor ~= contentView.leftAnchor
        stackView.rightAnchor ~= contentView.rightAnchor
        stackView.bottomAnchor ~= contentView.bottomAnchor

        headerImageView.topAnchor ~= headerContainer.topAnchor
        headerImageView.leftAnchor ~= headerContainer.leftAnchor
        headerImageView.bottomAnchor ~= latestTitleLabel.topAnchor - 10
        headerImageView.widthAnchor ~= 180
        headerImageView.heightAnchor ~= 70

        latestTitleLabel.topAnchor ~= latestHeaderContainer.topAnchor
        latestTitleLabel.leftAnchor ~= latestHeaderContainer.leftAnchor
        latestTitleLabel.bottomAnchor ~= latestHeaderContainer.bottomAnchor

        latestSeeAllButton.centerYAnchor ~= latestTitleLabel.centerYAnchor
        latestSeeAllButton.rightAnchor ~= latestHeaderContainer.rightAnchor
        latestSeeAllButton.leftAnchor >= latestTitleLabel.rightAnchor + 12

        primaryQuickActionsStack.topAnchor ~= quickActionsContainer.topAnchor
        primaryQuickActionsStack.leftAnchor ~= quickActionsContainer.leftAnchor
        primaryQuickActionsStack.bottomAnchor ~= quickActionsContainer.bottomAnchor

        secondaryQuickActionsStack.topAnchor ~= quickActionsContainer.topAnchor
        secondaryQuickActionsStack.rightAnchor ~= quickActionsContainer.rightAnchor
        secondaryQuickActionsStack.bottomAnchor ~= quickActionsContainer.bottomAnchor

        primaryQuickActionsWidthConstraint.isActive = true
        secondaryLeadingWithPrimaryConstraint.isActive = true

        if viewModel == nil {
            updateQuickActions(with: [])
        }
    }

    // MARK: - Private helpers
    private func configure(with model: Model?) {
        guard let model else {
            headerImageView.image = nil
            latestTitleLabel.text = nil
            latestSeeAllButton.setTitle(nil, for: .normal)
            latestSeeAllButton.isHidden = true
            latestFileContent.viewModel = nil
            quickActionsTitleLabel.text = nil
            updateQuickActions(with: [])
            return
        }

        headerImageView.image = model.header.image
        headerImageView.isHidden = model.header.image == nil

        latestTitleLabel.text = model.latestSectionTitle
        latestSeeAllButton.setTitle(model.latestSectionActionTitle, for: .normal)
        latestSeeAllButton.isHidden = model.latestSectionActionTitle.isEmpty

        if let latestFile = model.latestFile {
            latestFileContent.viewModel = .init(model: latestFile)
            latestFileContent.isHidden = false
        } else {
            latestFileContent.viewModel = nil
            latestFileContent.isHidden = true
        }

        quickActionsTitleLabel.text = model.quickActionsSectionTitle
        quickActionsTitleLabel.isHidden = model.quickActions.isEmpty

        updateQuickActions(with: model.quickActions)
    }

    private func updateQuickActions(with items: [Model.QuickAction]) {
        quickActionViews.values.forEach { $0.removeFromSuperview() }
        quickActionViews.removeAll()

        primaryQuickActionsStack.arrangedSubviews.forEach { view in
            primaryQuickActionsStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        secondaryQuickActionsStack.arrangedSubviews.forEach { view in
            secondaryQuickActionsStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        let primaryItems = items.filter { $0.style == .primary }
        let secondaryItems = items.filter { $0.style == .secondary }

        primaryItems.forEach { item in
            let actionView = makeQuickActionView(for: item)
            primaryQuickActionsStack.addArrangedSubview(actionView)
        }

        secondaryItems.forEach { item in
            let actionView = makeQuickActionView(for: item)
            secondaryQuickActionsStack.addArrangedSubview(actionView)
        }

        primaryQuickActionsStack.isHidden = primaryItems.isEmpty
        secondaryQuickActionsStack.isHidden = secondaryItems.isEmpty

        if items.isEmpty {
            quickActionsContainer.isHidden = true
            primaryQuickActionsWidthConstraint.isActive = false
            secondaryLeadingWithPrimaryConstraint.isActive = false
            secondaryLeadingWithoutPrimaryConstraint.isActive = false
            primaryTrailingConstraint.isActive = false
            return
        }

        quickActionsContainer.isHidden = false

        if primaryItems.isEmpty {
            primaryQuickActionsWidthConstraint.isActive = false
            secondaryLeadingWithPrimaryConstraint.isActive = false
            secondaryLeadingWithoutPrimaryConstraint.isActive = true
            primaryTrailingConstraint.isActive = false
        } else if secondaryItems.isEmpty {
            primaryQuickActionsWidthConstraint.isActive = false
            secondaryLeadingWithPrimaryConstraint.isActive = false
            secondaryLeadingWithoutPrimaryConstraint.isActive = false
            primaryTrailingConstraint.isActive = true
        } else {
            primaryQuickActionsWidthConstraint.isActive = true
            secondaryLeadingWithPrimaryConstraint.isActive = true
            secondaryLeadingWithoutPrimaryConstraint.isActive = false
            primaryTrailingConstraint.isActive = false
        }
    }

    private func makeQuickActionView(for action: Model.QuickAction) -> HomeQuickActionButton {
        let view = HomeQuickActionButton()
        view.viewModel = .init(
            icon: action.icon,
            title: action.title,
            subtitle: action.subtitle,
            backgroundColor: action.backgroundColor,
            iconBackgroundColor: action.iconBackgroundColor,
            titleColor: action.titleColor,
            subtitleColor: action.subtitleColor,
            accessoryBackgroundColor: action.accessoryBackgroundColor,
            accessoryIcon: action.accessoryIcon,
            style: action.style == .primary ? .primary : .secondary
        )
        view.actionHandler = { [weak self] _ in
            self?.actionHandler(.quickAction(action.id))
        }
        quickActionViews[action.id] = view
        return view
    }
}

// MARK: - Latest file content

final class HomeLatestFileContent: View {

    struct Model {
        struct Meta {
            let title: String
            let value: String
        }

        struct ActionItem {
            let icon: UIImage?
            let tintColor: UIColor
            let backgroundColor: UIColor
        }

        let previewImage: UIImage?
        let title: String
        let meta: [Meta]
        let actions: [ActionItem]
    }

    enum Action {
        case open
        case trailing(Int)
    }
    var actionHandler: (Action) -> Void = { _ in }

    var viewModel: Model? {
        didSet {
            configure(with: viewModel)
        }
    }

    private lazy var containerButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = #colorLiteral(red: 0.9019607902, green: 0.9019607902, blue: 0.9019607902, alpha: 1)
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = false
        view.contentEdgeInsets = .init(top: 20, left: 20, bottom: 20, right: 20)
        view.tintColor = .black
        view.adjustsImageWhenHighlighted = false
        view.addAction(UIAction { [weak self] _ in
            self?.actionHandler(.open)
        }, for: .touchUpInside)
        view.heightAnchor ~= 140
        return view
    }()

    private lazy var previewImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFill
        view.layer.cornerRadius = 8
        view.layer.cornerCurve = .continuous
        view.clipsToBounds = true
        return view
    }()

    private lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 18, weight: .semibold)
        view.textColor = .black
        view.numberOfLines = 2
        return view
    }()

    private lazy var metaStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .horizontal
        view.spacing = 8
        return view
    }()

    private lazy var actionsStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 16
        view.distribution = .fillEqually
//        view.alignment = .fill
        return view
    }()

    override func setupContent() {
        super.setupContent()

        addSubview(containerButton)
        containerButton.addSubview(previewImageView)
        containerButton.addSubview(titleLabel)
        containerButton.addSubview(metaStack)
        containerButton.addSubview(actionsStack)

        containerButton.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        containerButton.layer.shadowOpacity = 1
        containerButton.layer.shadowRadius = 12
        containerButton.layer.shadowOffset = .init(width: 0, height: 8)
    }

    override func setupLayout() {
        super.setupLayout()

        containerButton.pinToSuperview()

        previewImageView.topAnchor ~= containerButton.topAnchor + 16
        previewImageView.leftAnchor ~= containerButton.leftAnchor + 16
        previewImageView.bottomAnchor ~= containerButton.bottomAnchor - 16
        previewImageView.widthAnchor ~= previewImageView.heightAnchor

        titleLabel.topAnchor ~= previewImageView.topAnchor + 6
        titleLabel.leftAnchor ~= previewImageView.rightAnchor + 16
        titleLabel.rightAnchor <= actionsStack.leftAnchor - 16

        metaStack.bottomAnchor ~= previewImageView.bottomAnchor - 6
        metaStack.leftAnchor ~= titleLabel.leftAnchor
        metaStack.rightAnchor <= actionsStack.leftAnchor - 6

        actionsStack.topAnchor ~= containerButton.topAnchor + 12
        actionsStack.rightAnchor ~= containerButton.rightAnchor - 16
//        actionsStack.bottomAnchor ~= containerButton.bottomAnchor - 12
    }

    private func configure(with model: Model?) {
        guard let model else {
            previewImageView.image = nil
            titleLabel.text = nil
            metaStack.arrangedSubviews.forEach { subview in
                metaStack.removeArrangedSubview(subview)
                subview.removeFromSuperview()
            }
            actionsStack.arrangedSubviews.forEach { subview in
                actionsStack.removeArrangedSubview(subview)
                subview.removeFromSuperview()
            }
            return
        }
        previewImageView.image = model.previewImage
        titleLabel.text = model.title

        metaStack.arrangedSubviews.forEach { subview in
            metaStack.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }
        model.meta.forEach { meta in
            let label = makeMetaLabel(title: meta.title, value: meta.value)
            metaStack.addArrangedSubview(label)
        }
        metaStack.isHidden = model.meta.isEmpty

        actionsStack.arrangedSubviews.forEach { subview in
            actionsStack.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }
        model.actions.enumerated().forEach { index, action in
            let button = makeActionButton(for: action, index: index)
            actionsStack.addArrangedSubview(button)
        }
        actionsStack.isHidden = model.actions.isEmpty
    }

    private func makeMetaLabel(title: String, value: String) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        let attributed = NSMutableAttributedString(
            string: "\(title)\n",
            attributes: [
                .font: UIFont.systemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor.systemGray
            ]
        )
        attributed.append(
            NSAttributedString(
                string: value,
                attributes: [
                    .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
                    .foregroundColor: UIColor.black
                ]
            )
        )
        label.attributedText = attributed
        label.numberOfLines = 2
        return label
    }

    private func makeActionButton(for item: Model.ActionItem, index: Int) -> UIButton {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = item.tintColor
        button.backgroundColor = item.backgroundColor
        button.layer.cornerRadius = 15
        button.layer.cornerCurve = .continuous
        button.widthAnchor ~= 30
        button.heightAnchor ~= 30
        button.setImage(item.icon, for: .normal)
        button.addAction(UIAction { [weak self] _ in
            self?.actionHandler(.trailing(index))
        }, for: .touchUpInside)
        return button
    }
}

extension HomeLatestFileContent.Model {
    init(model: HomeView.Model.LatestFile) {
        self.init(
            previewImage: model.previewImage,
            title: model.title,
            meta: model.meta.map { Meta(title: $0.title, value: $0.value) },
            actions: model.actions.map { ActionItem(
                icon: $0.icon,
                tintColor: $0.tintColor,
                backgroundColor: $0.backgroundColor,
            ) }
        )
    }
}

// MARK: - Quick action button

final class HomeQuickActionButton: View {

    struct Model {
        enum Style {
            case primary
            case secondary
        }

        let icon: UIImage?
        let title: String
        let subtitle: String
        let backgroundColor: UIColor
        let iconBackgroundColor: UIColor
        let titleColor: UIColor
        let subtitleColor: UIColor
        let accessoryBackgroundColor: UIColor
        let accessoryIcon: UIImage?
        let style: Style
    }

    enum Action {
        case tap
    }
    var actionHandler: (Action) -> Void = { _ in }

    var viewModel: Model? {
        didSet {
            configure(with: viewModel)
        }
    }

    private lazy var containerButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.clipsToBounds = false
        view.contentEdgeInsets = .init(top: 20, left: 20, bottom: 20, right: 20)
        view.adjustsImageWhenHighlighted = false
        view.addAction(UIAction { [weak self] _ in
            self?.actionHandler(.tap)
        }, for: .touchUpInside)
        view.tintColor = .white
        view.setTitle(nil, for: .normal)
        return view
    }()

    private lazy var iconBackgroundView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 22
        view.layer.cornerCurve = .continuous
        view.backgroundColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 0.1)
        return view
    }()

    private lazy var iconImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.tintColor = .white
        return view
    }()

    private lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 18, weight: .semibold)
        view.textColor = .white
        view.numberOfLines = 1
        return view
    }()

    private lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 14, weight: .regular)
        view.textColor = UIColor.white.withAlphaComponent(0.8)
        view.numberOfLines = 2
        return view
    }()

    private lazy var accessoryBackgroundView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.layer.cornerRadius = 8
        view.layer.cornerCurve = .continuous
        return view
    }()

    private lazy var accessoryImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.image = UIImage(systemName: "arrow.right")
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private func createSoonView() -> UILabel {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.text = "Soon"
        view.textColor = .white
        view.backgroundColor = .systemBlue
        view.font = .systemFont(ofSize: 12, weight: .regular)
        view.textAlignment = .center
        view.numberOfLines = 1
        view.heightAnchor ~= 18
        view.widthAnchor ~= 40
        view.layer.cornerRadius = 9
        view.clipsToBounds = true
        return view
    }
    
    private lazy var firstSoon: UILabel = createSoonView()

    private lazy var iconWidthConstraint: NSLayoutConstraint = iconBackgroundView.widthAnchor.constraint(equalToConstant: 44)
    private lazy var iconHeightConstraint: NSLayoutConstraint = iconBackgroundView.heightAnchor.constraint(equalToConstant: 44)
    private lazy var accessorySizeConstraint: NSLayoutConstraint = accessoryBackgroundView.widthAnchor.constraint(equalToConstant: 36)
    private lazy var accessoryHeightConstraint: NSLayoutConstraint = accessoryBackgroundView.heightAnchor.constraint(equalToConstant: 36)
    private lazy var buttonHeightConstraint: NSLayoutConstraint = containerButton.heightAnchor.constraint(equalToConstant: 160)

    override func setupContent() {
        super.setupContent()

        addSubview(containerButton)
        containerButton.addSubview(iconBackgroundView)
        containerButton.addSubview(titleLabel)
        containerButton.addSubview(subtitleLabel)
        containerButton.addSubview(accessoryBackgroundView)
        iconBackgroundView.addSubview(iconImageView)
        accessoryBackgroundView.addSubview(accessoryImageView)
        
        containerButton.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        containerButton.layer.shadowOpacity = 1
        containerButton.layer.shadowRadius = 12
        containerButton.layer.shadowOffset = .init(width: 0, height: 8)
    }

    override func setupLayout() {
        super.setupLayout()

        containerButton.pinToSuperview()

        iconWidthConstraint.isActive = true
        iconHeightConstraint.isActive = true
        accessorySizeConstraint.isActive = true
        accessoryHeightConstraint.isActive = true
        buttonHeightConstraint.isActive = true

        iconBackgroundView.topAnchor ~= containerButton.topAnchor + 8
        iconBackgroundView.leftAnchor ~= containerButton.leftAnchor + 8

        iconImageView.centerXAnchor ~= iconBackgroundView.centerXAnchor
        iconImageView.centerYAnchor ~= iconBackgroundView.centerYAnchor
        iconImageView.widthAnchor
            .constraint(equalTo: iconBackgroundView.widthAnchor, multiplier: 0.6)
            .isActive = true
        iconImageView.heightAnchor
            .constraint(equalTo: iconBackgroundView.heightAnchor, multiplier: 0.6)
            .isActive = true
        
        subtitleLabel.leftAnchor ~= containerButton.leftAnchor + 16
        subtitleLabel.rightAnchor ~= accessoryBackgroundView.leftAnchor - 2
        subtitleLabel.bottomAnchor ~= containerButton.bottomAnchor - 20

        titleLabel.leftAnchor ~= containerButton.leftAnchor + 16
        titleLabel.rightAnchor ~= containerButton.rightAnchor - 16
        titleLabel.bottomAnchor ~= subtitleLabel.topAnchor - 3

        accessoryBackgroundView.bottomAnchor ~= containerButton.bottomAnchor - 10
        accessoryBackgroundView.rightAnchor ~= containerButton.rightAnchor - 10
        
        accessoryImageView.pinToSuperview(padding: 1)
    }

    private func configure(with model: Model?) {
        guard let model else {
            containerButton.backgroundColor = .clear
            iconImageView.image = nil
            titleLabel.text = nil
            subtitleLabel.text = nil
            return
        }

        containerButton.backgroundColor = model.backgroundColor
        iconBackgroundView.backgroundColor = model.iconBackgroundColor
        iconImageView.image = model.icon
        iconImageView.tintColor = model.titleColor
        titleLabel.text = model.title
        titleLabel.textColor = model.titleColor
        subtitleLabel.text = model.subtitle
        subtitleLabel.textColor = model.subtitleColor
        accessoryBackgroundView.backgroundColor = model.accessoryBackgroundColor
        accessoryImageView.image = model.accessoryIcon ?? UIImage(systemName: "arrow.right")
        accessoryImageView.tintColor = .black

        switch model.style {
        case .primary:
            iconWidthConstraint.constant = 40
            iconHeightConstraint.constant = 40
            accessorySizeConstraint.constant = 26
            accessoryHeightConstraint.constant = 18
            buttonHeightConstraint.constant = 176
            titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
            subtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        case .secondary:
            iconWidthConstraint.constant = 40
            iconHeightConstraint.constant = 40
            accessorySizeConstraint.constant = 26
            accessoryHeightConstraint.constant = 18
            buttonHeightConstraint.constant = 120
            titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
            subtitleLabel.font = .systemFont(ofSize: 12, weight: .regular)
            
            if model.title == "OCR" || model.title == TextForHomeScene.compress {
                containerButton.addSubview(firstSoon)
                
                firstSoon.centerYAnchor ~= containerButton.topAnchor + 5
                firstSoon.rightAnchor ~= containerButton.rightAnchor - 16
            }
        }
    }
}
