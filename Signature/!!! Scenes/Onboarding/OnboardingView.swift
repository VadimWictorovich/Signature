//
//  OnboardingView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 9.10.25.
//

import UIKit

class OnboardingView: View {
    
    // MARK: - Model
    struct Model {
        let topImage: UIImage?
        let title: String
        let subtitle: String
        let buttonTitle: String
        let currentPage: Int
        let totalPages: Int
    }
    
    // MARK: - Actions
    enum Action {
        case primary
        case terms
        case privacy
        case restore
    }
    var actionHandler: (Action) -> Void = { _ in }
    
    var isThird: Bool = false {
        didSet {
            if isThird == true {
                topImageView.contentMode = .scaleAspectFill
            }
        }
    }
    
    // MARK: - ViewModel
    var viewModel: Model? {
        didSet { configure(with: viewModel) }
    }
    
    // MARK: - UI
    lazy var container: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.white
        view.layer.cornerRadius = 36
        view.layer.cornerCurve = .continuous
        view.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 18
        view.layer.shadowOffset = .init(width: 0, height: 8)
        return view
    }()
    
    lazy var topImageView: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.clipsToBounds = true
        return view
    }()
    
    lazy var gradientOverlayView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = #colorLiteral(red: 0.9999960065, green: 1, blue: 1, alpha: 0.8994205298)
        return view
    }()
    
    lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 26, weight: .semibold)
        view.textColor = .black
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 16, weight: .regular)
        view.textColor = UIColor.black.withAlphaComponent(0.75)
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    lazy var pageControl: UIPageControl = {
        let view = UIPageControl()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isUserInteractionEnabled = false
        view.currentPageIndicatorTintColor = accentColor
        view.pageIndicatorTintColor = UIColor.black.withAlphaComponent(0.12)
        return view
    }()
    
    lazy var primaryButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = accentColor
        view.setTitleColor(.white, for: .normal)
        view.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.heightAnchor ~= 56
        view.addAction(
            UIAction { [weak self] _ in
                self?.actionHandler(.primary)
            },
            for: .touchUpInside
        )
        return view
    }()
    
    lazy var linksStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .horizontal
        view.spacing = 20
        view.alignment = .center
        return view
    }()
    
    lazy var termsButton = makeLinkButton(.terms)
    lazy var privacyButton = makeLinkButton(.privacy)
    lazy var restoreButton = makeLinkButton(.restore)
    
    private let accentColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
    
    // MARK: - Lifecycle
    override func setupContent() {
        super.setupContent()
        backgroundColor = UIColor.white
        
        addSubview(container)
        container.addSubview(topImageView)
        container.addSubview(gradientOverlayView)
        container.addSubview(titleLabel)
        container.addSubview(subtitleLabel)
        container.addSubview(pageControl)
        container.addSubview(primaryButton)
        container.addSubview(linksStack)
        
        linksStack.addArrangedSubview(termsButton)
        linksStack.addArrangedSubview(privacyButton)
        linksStack.addArrangedSubview(restoreButton)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        container.topAnchor ~= topAnchor
        container.leftAnchor ~= leftAnchor
        container.rightAnchor ~= rightAnchor
        container.bottomAnchor ~= bottomAnchor
        
        topImageView.topAnchor ~= container.topAnchor
        topImageView.leftAnchor ~= container.leftAnchor
        topImageView.rightAnchor ~= container.rightAnchor
        topImageView.bottomAnchor ~= container.bottomAnchor - 130
        
        linksStack.centerXAnchor ~= container.centerXAnchor
        linksStack.bottomAnchor ~= safeAreaLayoutGuide.bottomAnchor - 24
        
        primaryButton.leftAnchor ~= container.leftAnchor + 24
        primaryButton.rightAnchor ~= container.rightAnchor - 24
        primaryButton.bottomAnchor ~= linksStack.topAnchor - 24
        
        pageControl.centerXAnchor ~= container.centerXAnchor
        pageControl.bottomAnchor ~= primaryButton.topAnchor - 24
        
        subtitleLabel.leftAnchor ~= container.leftAnchor + 24
        subtitleLabel.rightAnchor ~= container.rightAnchor - 24
        subtitleLabel.bottomAnchor ~= pageControl.topAnchor - 24
        
        titleLabel.leftAnchor ~= container.leftAnchor + 24
        titleLabel.rightAnchor ~= container.rightAnchor - 24
        titleLabel.bottomAnchor ~= subtitleLabel.topAnchor - 12
        
        gradientOverlayView.topAnchor ~= titleLabel.topAnchor - 50
        gradientOverlayView.leftAnchor ~= container.leftAnchor
        gradientOverlayView.rightAnchor ~= container.rightAnchor
        gradientOverlayView.bottomAnchor ~= container.bottomAnchor
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        applyGradientIfNeeded()
    }
    
    // MARK: - Configuration
    private func configure(with model: Model?) {
        guard let model else {
            topImageView.image = nil
            titleLabel.text = nil
            subtitleLabel.text = nil
            primaryButton.setTitle(nil, for: .normal)
            pageControl.numberOfPages = 0
            pageControl.currentPage = 0
            return
        }
        topImageView.image = model.topImage
        titleLabel.text = model.title
        subtitleLabel.text = model.subtitle
        primaryButton.setTitle(model.buttonTitle, for: .normal)
        pageControl.numberOfPages = model.totalPages
        pageControl.currentPage = model.currentPage
    }
    
    // MARK: - Helpers
    private func makeLinkButton(_ action: Action) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitleColor(UIColor.black.withAlphaComponent(0.6), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .regular)
        button.addAction(
            UIAction { [weak self] _ in
                self?.actionHandler(action)
            },
            for: .touchUpInside
        )
        switch action {
        case .terms:
            button.setTitle("Terms of Use", for: .normal)
        case .privacy:
            button.setTitle("Privacy Policy", for: .normal)
        case .restore:
            button.setTitle("Restore", for: .normal)
        case .primary:
            break
        }
        return button
    }
    
    private func applyGradientIfNeeded() {
        gradientOverlayView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let gradient = CAGradientLayer()
        gradient.frame = gradientOverlayView.bounds
        gradient.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.cgColor,
            UIColor.white.cgColor,
            UIColor.white.cgColor,
            UIColor.white.cgColor
        ]
        gradient.locations = [0, 1]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradientOverlayView.layer.insertSublayer(gradient, at: 0)
    }
}
