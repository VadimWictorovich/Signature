//
//  SettingsView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 9.10.25.
//

import UIKit

final class SettingsView: BaseRootView {
    
    // MARK: - Model
    enum OptionID: Hashable {
        case privacy
        case terms
        case rate
        case support
    }
    
    struct Option {
        let id: OptionID
        let iconName: String
        let title: String
    }
    
    struct Model {
        let options: [Option]
    }
    
    // MARK: - Action
    enum Action {
        case select(OptionID)
        case showPaywall
    }
    var actionHandler: (Action) -> Void = { _ in }
    
    // MARK: - ViewModel
    var viewModel: Model? {
        didSet { configure(with: viewModel) }
    }
    
    private lazy var optionsContainerConst1 = optionsContainer.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 24)
    private lazy var optionsContainerConst2 = optionsContainer.topAnchor.constraint(equalTo: getSubscribeButton.bottomAnchor, constant: 24)
    
    // MARK: - UI
    private lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.showsVerticalScrollIndicator = false
        view.backgroundColor = .clear
        return view
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var logoImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.image = UIImage(named: "logo_icon")
        return view
    }()
    
    private lazy var getSubscribeButton: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setImage(UIImage(named: "subsct"), for: .normal)
        view.imageView?.contentMode = .scaleAspectFit
        view.backgroundColor = .clear
        view.isHidden = true
        view.addAction(
            UIAction(handler: { [weak self] _ in
                guard let self else { return }
                self.actionHandler(.showPaywall)
                
            }), for: .touchUpInside
        )
        return view
    }()
    
    private lazy var optionsContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.04).cgColor
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 10
        view.layer.shadowOffset = .init(width: 0, height: 4)
        return view
    }()
    
    private lazy var optionsStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 0
        view.alignment = .fill
        view.distribution = .fill
        return view
    }()
    
    private var optionButtons: [SettingsOptionButton] = []
    
    // MARK: - Lifecycle
    override func setupContent() {
        super.setupContent()
        addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(logoImageView)
        contentView.addSubview(getSubscribeButton)
        contentView.addSubview(optionsContainer)
        optionsContainer.addSubview(optionsStack)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        scrollView.topAnchor ~= safeAreaLayoutGuide.topAnchor
        scrollView.leftAnchor ~= leftAnchor
        scrollView.rightAnchor ~= rightAnchor
        scrollView.bottomAnchor ~= bottomAnchor
        
        contentView.topAnchor ~= scrollView.contentLayoutGuide.topAnchor
        contentView.leftAnchor ~= scrollView.contentLayoutGuide.leftAnchor
        contentView.rightAnchor ~= scrollView.contentLayoutGuide.rightAnchor
        contentView.bottomAnchor ~= scrollView.contentLayoutGuide.bottomAnchor
        contentView.widthAnchor ~= scrollView.frameLayoutGuide.widthAnchor
        
        logoImageView.topAnchor ~= contentView.topAnchor + 24
        logoImageView.leftAnchor ~= contentView.leftAnchor + 24
        logoImageView.rightAnchor ~= contentView.rightAnchor - 24
        logoImageView.heightAnchor ~= 70
        
        getSubscribeButton.topAnchor ~= logoImageView.bottomAnchor + 24
        getSubscribeButton.leftAnchor ~= contentView.leftAnchor + 16
        getSubscribeButton.rightAnchor ~= contentView.rightAnchor - 16
        getSubscribeButton.heightAnchor ~= 187
        
        optionsContainerConst1.isActive = true
        optionsContainerConst2.isActive = false
        optionsContainer.leftAnchor ~= contentView.leftAnchor + 24
        optionsContainer.rightAnchor ~= contentView.rightAnchor - 24
        optionsContainer.bottomAnchor ~= contentView.bottomAnchor - 40
        
        optionsStack.topAnchor ~= optionsContainer.topAnchor
        optionsStack.leftAnchor ~= optionsContainer.leftAnchor
        optionsStack.rightAnchor ~= optionsContainer.rightAnchor
        optionsStack.bottomAnchor ~= optionsContainer.bottomAnchor
    }
    
    // MARK: - Configuration
    private func configure(with model: Model?) {
        guard let model else {
            clearOptions()
            return
        }
        getSubscribeButton.isHidden = ProFeatureService.shared.hasSubscription
        optionsContainerConst1.isActive = ProFeatureService.shared.hasSubscription
        optionsContainerConst2.isActive = !ProFeatureService.shared.hasSubscription
        updateOptions(model.options)
    }
    
    private func clearOptions() {
        optionsStack.arrangedSubviews.forEach { subview in
            optionsStack.removeArrangedSubview(subview)
            subview.removeFromSuperview()
        }
        optionButtons = []
    }
    
    private func updateOptions(_ options: [Option]) {
        clearOptions()
        options.forEach { option in
            let button = SettingsOptionButton()
            button.configure(
                iconName: option.iconName,
                title: option.title
            )
            button.addAction(
                UIAction { [weak self] _ in
                    self?.actionHandler(.select(option.id))
                },
                for: .touchUpInside
            )
            optionButtons.append(button)
            optionsStack.addArrangedSubview(button)
        }
        for (index, button) in optionButtons.enumerated() {
            button.showsSeparator = index < optionButtons.count - 1
        }
    }
}

// MARK: - SettingsOptionButton
private final class SettingsOptionButton: UIControl {
    
    var showsSeparator: Bool = false {
        didSet { separatorView.isHidden = !showsSeparator }
    }
    
    private let iconImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.tintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.isUserInteractionEnabled = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 17, weight: .regular)
        view.textColor = .black
        view.numberOfLines = 1
        view.isUserInteractionEnabled = false
        return view
    }()
    
    private let chevronImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.image = UIImage(systemName: "chevron.right")
        view.tintColor = UIColor.black.withAlphaComponent(0.25)
        view.contentMode = .scaleAspectFit
        view.isUserInteractionEnabled = false
        return view
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.black.withAlphaComponent(0.08)
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(chevronImageView)
        addSubview(separatorView)
        
        heightAnchor ~= 64
        
        iconImageView.leftAnchor ~= leftAnchor + 20
        iconImageView.centerYAnchor ~= centerYAnchor
        iconImageView.widthAnchor ~= 24
        iconImageView.heightAnchor ~= 24
        
        chevronImageView.centerYAnchor ~= centerYAnchor
        chevronImageView.rightAnchor ~= rightAnchor - 16
        chevronImageView.widthAnchor ~= 12
        chevronImageView.heightAnchor ~= 20
        
        titleLabel.leftAnchor ~= iconImageView.rightAnchor + 16
        titleLabel.centerYAnchor ~= centerYAnchor
        titleLabel.rightAnchor ~= chevronImageView.leftAnchor - 12
        
        separatorView.leftAnchor ~= leftAnchor + 16
        separatorView.rightAnchor ~= rightAnchor - 16
        separatorView.bottomAnchor ~= bottomAnchor
        separatorView.heightAnchor ~= 1 / UIScreen.main.scale
        
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
    }
    
    override var isHighlighted: Bool {
        didSet {
            let background = isHighlighted ? UIColor.black.withAlphaComponent(0.04) : .clear
            UIView.animate(withDuration: 0.15) {
                self.backgroundColor = background
            }
        }
    }
    
    func configure(iconName: String, title: String) {
        iconImageView.image = UIImage(named: iconName)?.withRenderingMode(.alwaysTemplate)
        titleLabel.text = title
    }
}
