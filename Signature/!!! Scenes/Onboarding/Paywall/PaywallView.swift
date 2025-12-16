//
//  PaywallView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 21.10.25.
//

import UIKit

final class PaywallView: OnboardingView {
    
    enum ActionChild {
        case changeSwitch(Bool)
        case selectedPrice(Int)
        case closePaywall
    }
    
    var actionChildHadler: (ActionChild) -> Void = { _ in }
    
    
    // MARK: - Model
    struct PaywallModel: Hashable {
        var prices: [Price]
        var freeTrial: FreeTrial
        let extraInformation: UIImage
        
        struct Price: Hashable {
            let index: Int
            let planTitle: String
            let freeTitle: String
            let priceFromMonth: String
            let priceFromYear: String
            let popularTitle: String
            var isSelected: Bool
            var isPopular: Bool
            
        }
        struct FreeTrial: Hashable {
            let title: String
            var isOn: Bool
        }
        struct ExtraInformation: Hashable {
            let firstIcon: UIImage
            let fitstTitle: String
            let firstSubtitle: String
            let secondIcon: UIImage
            let secondTitle: String
            let secondSubtitle: String
            let thirdIcon: UIImage
            let thirdTitle: String
            let thirdSubtitle: String
            let usersChoiseImage: UIImage
            let topTitle: String
        }
    }
    
    var paywallViewModel: PaywallModel? {
        didSet {
            guard let paywallViewModel else { return }
            
            prices.arrangedSubviews.forEach {
                prices.removeArrangedSubview($0)
                $0.removeFromSuperview()
            }
            paywallViewModel.prices.forEach { pr in
                let cell = PriceCell()
                cell.viewModel = pr
                cell.actionHandler = { [weak self] index  in
                    guard let self else { return }
                    self.actionChildHadler(.selectedPrice(index))
                }
                prices.addArrangedSubview(cell)
            }
            freeTrial.viewModel = paywallViewModel.freeTrial
            extraInformation.image = paywallViewModel.extraInformation
        }
    }
    
    var showExtraInformation: Bool = false {
        didSet {
            extraInformation.isHidden = !showExtraInformation
            freeTrialCont1.isActive = !showExtraInformation
            freeTrialCont2.isActive = showExtraInformation
        }
    }
    
    var showXButton: Bool = false {
        didSet {
            if showXButton == true {
                self.xButton.isHidden = false
            }
        }
    }
    
    private lazy var xButton: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setImage(
            UIImage(systemName: "xmark")?.withTintColor(
                #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1) ,
                renderingMode: .alwaysOriginal),
            for: .normal
        )
        view.addAction(
            UIAction(
                handler: { [weak self] _ in
                    guard let self else { return }
                    self.actionChildHadler(.closePaywall)
                    print("X КНОПКА")
                }
            ),
            for: .touchUpInside
        )
        view.widthAnchor ~= 50
        view.heightAnchor ~= 50
        view.isHidden = true
        return view
    }()
    
    private lazy var freeTrialCont1 = freeTrial.bottomAnchor.constraint(
        equalTo: pageControl.topAnchor,
        constant: -18
    )
    private lazy var freeTrialCont2 = freeTrial.bottomAnchor.constraint(
        equalTo: extraInformation.topAnchor,
        constant: -18
    )

    private(set) lazy var scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.alwaysBounceVertical = true
        sv.keyboardDismissMode = .interactive
        return sv
    }()
    
    private lazy var prices: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .vertical
        view.spacing = 12
        return view
    }()
    
    private lazy var freeTrial: FreeTrialCell = {
        let view = FreeTrialCell()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.actionHandler = { [weak self] value in
            guard let self else { return }
            self.actionChildHadler(.changeSwitch(value))
        }
        return view
    }()
    
    private lazy var extraInformation: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.isHidden = true
        return view
    }()
    
    override func setupContent() {
        backgroundColor = UIColor.white
        
        addSubview(scrollView)
        scrollView.addSubview(container)
        container.addSubview(topImageView)
        container.addSubview(gradientOverlayView)
        container.addSubview(prices)
        container.addSubview(freeTrial)
        container.addSubview(extraInformation)
        
        container.addSubview(pageControl)
        container.addSubview(primaryButton)
        container.addSubview(linksStack)
       
        linksStack.addArrangedSubview(termsButton)
        linksStack.addArrangedSubview(privacyButton)
        linksStack.addArrangedSubview(restoreButton)
        container.addSubview(xButton)
    }
    
    override func setupLayout() {
        scrollView.pinToSuperview()
        
        container.pinToSuperview()
        container.widthAnchor ~= widthAnchor
        
        topImageView.topAnchor ~= container.topAnchor + 130
        topImageView.leftAnchor ~= container.leftAnchor
        topImageView.rightAnchor ~= container.rightAnchor
        topImageView.heightAnchor ~= 400
        
        linksStack.centerXAnchor ~= container.centerXAnchor
        linksStack.bottomAnchor ~= container.bottomAnchor - 24
        
        primaryButton.leftAnchor ~= container.leftAnchor + 24
        primaryButton.rightAnchor ~= container.rightAnchor - 24
        primaryButton.bottomAnchor ~= linksStack.topAnchor - 24
        
        pageControl.centerXAnchor ~= container.centerXAnchor
        pageControl.bottomAnchor ~= primaryButton.topAnchor - 24
        
        extraInformation.leftAnchor ~= container.leftAnchor
        extraInformation.rightAnchor ~= container.rightAnchor
        extraInformation.bottomAnchor ~= pageControl.topAnchor - 20
        extraInformation.heightAnchor ~= 462
        
        freeTrialCont1.isActive = true
        freeTrialCont2.isActive = false
        freeTrial.leftAnchor ~= container.leftAnchor + 16
        freeTrial.rightAnchor ~= container.rightAnchor - 16
        
        prices.bottomAnchor ~= freeTrial.topAnchor - 18
        prices.leftAnchor ~= container.leftAnchor + 16
        prices.rightAnchor ~= container.rightAnchor - 16
        
        gradientOverlayView.topAnchor ~= topImageView.centerYAnchor + 90
        gradientOverlayView.leftAnchor ~= container.leftAnchor
        gradientOverlayView.rightAnchor ~= container.rightAnchor
        gradientOverlayView.bottomAnchor ~= container.bottomAnchor
        prices.topAnchor ~= gradientOverlayView.topAnchor + 20
        
        xButton.topAnchor ~= topAnchor + 80
        xButton.leftAnchor ~= leftAnchor + 30
    }
}

// MARK: -  PriceCell
final class PriceCell: View {
    
    var viewModel: PaywallView.PaywallModel.Price? {
        didSet {
            guard let viewModel else { return }
            planTitle.text = viewModel.planTitle
            priceFromMonthTitle.text = viewModel.priceFromMonth
            priceFromYearTitle.text = viewModel.priceFromYear
            popularTitle.text = viewModel.popularTitle
            updateCell(isSelected: viewModel.isSelected)
        }
    }
    
    var actionHandler: (Int) -> Void = { _ in }
    
    private lazy var btn: UIButton = {
        let view = UIButton()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.addAction(
            UIAction { [weak self] _ in
                guard let self, let viewModel else { return }
                self.actionHandler(viewModel.index)
            }
            , for: .touchUpInside)
        return view
    }()
    
    private lazy var planTitle: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .left
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.numberOfLines = 1
        view.textColor = .black
        return view
    }()
    
    private lazy var priceFromMonthTitle: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .left
        view.font = .systemFont(ofSize: 14, weight: .regular)
        view.numberOfLines = 1
        view.textColor = .gray
        return view
    }()
    
    private lazy var priceFromYearTitle: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .right
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.numberOfLines = 1
        view.textColor = .black
        return view
    }()
    
    private lazy var popularTitle: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .center
        view.font = .systemFont(ofSize: 14, weight: .semibold)
        view.numberOfLines = 1
        view.textColor = .white
        view.backgroundColor = #colorLiteral(red: 0.0548665747, green: 0.374423027, blue: 0.9643419385, alpha: 1)
        view.layer.cornerRadius = 14
        view.isHidden = true
        return view
    }()
    
    override func setupContent() {
        backgroundColor = .white
        
        layer.cornerRadius = 18
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.15
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.masksToBounds = false
        
        addSubview(btn)
        btn.addSubview(planTitle)
        btn.addSubview(priceFromMonthTitle)
        btn.addSubview(priceFromYearTitle)
        btn.addSubview(popularTitle)
    }
    
    override func setupLayout() {
        heightAnchor ~= 66
        btn.pinToSuperview()
        
        planTitle.topAnchor ~= topAnchor + 12
        planTitle.leftAnchor ~= leftAnchor + 12
        
        priceFromMonthTitle.topAnchor ~= planTitle.bottomAnchor + 6
        priceFromMonthTitle.leftAnchor ~= planTitle.leftAnchor
        
        priceFromYearTitle.centerYAnchor ~= planTitle.centerYAnchor
        priceFromYearTitle.rightAnchor ~= rightAnchor - 8
        
        popularTitle.centerYAnchor ~= topAnchor
        popularTitle.rightAnchor ~= rightAnchor - 16
    }
    
    private func updateCell(isSelected: Bool) {
        layer.borderWidth = isSelected ? 3 : 0
        layer.borderColor = isSelected ? #colorLiteral(red: 0.3856300712, green: 0.4207267165, blue: 0.793088913, alpha: 1) : #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)
    }
}

// MARK: -  FreeTrialCell
final class FreeTrialCell: View {
    
    var viewModel: PaywallView.PaywallModel.FreeTrial? {
        didSet {
            guard let viewModel else { return }
            title.text = viewModel.title
            freeSwitch.isOn = viewModel.isOn
        }
    }
    
    var actionHandler: (Bool) -> Void = { _ in }
    
    private lazy var title: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .left
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.numberOfLines = 1
        view.textColor = #colorLiteral(red: 0.0548665747, green: 0.374423027, blue: 0.9643419385, alpha: 1)
        return view
    }()
    
    private lazy var freeSwitch: UISwitch = {
        let view = UISwitch()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.onTintColor = #colorLiteral(red: 0.0548665747, green: 0.374423027, blue: 0.9643419385, alpha: 1)
        view.addAction(
            UIAction(handler: { [weak self] _ in
                guard let self else { return }
                self.actionHandler(view.isOn)
            })
            , for: .valueChanged
        )
        return view
    }()
    
    override func setupContent() {
        backgroundColor = .white
       
        layer.cornerRadius = 21
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.15
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.masksToBounds = false
        
        addSubview(title)
        addSubview(freeSwitch)
    }
    
    override func setupLayout() {
        heightAnchor ~= 42
        
        title.centerYAnchor ~= centerYAnchor
        title.leftAnchor ~= leftAnchor + 16
        
        freeSwitch.centerYAnchor ~= title.centerYAnchor
        freeSwitch.rightAnchor ~= rightAnchor - 16
    }
}

// MARK: - ExtraInformationCell

private final class ExtraInformationCell: View {
    
    var viewModel: PaywallView.PaywallModel.ExtraInformation? {
        didSet {
            guard let viewModel else { return }
            topTitle.text = viewModel.topTitle
            usersChoiseImage.image = viewModel.usersChoiseImage
            
            firstTitle.text = viewModel.fitstTitle
            firstSubtitle.text = viewModel.firstSubtitle
            firstImage.image = viewModel.firstIcon
            
            secondTitle.text = viewModel.secondTitle
            secondSubtitle.text = viewModel.secondSubtitle
            secondImage.image = viewModel.secondIcon
            
            thirdTitle.text = viewModel.thirdTitle
            thirdSubtitle.text = viewModel.thirdSubtitle
            thirdImage.image = viewModel.thirdIcon
        }
    }
    
    private lazy var topTitle: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .left
        view.textColor = .gray
        view.numberOfLines = 1
        view.font = .systemFont(ofSize: 14, weight: .regular)
        return view
    }()
    
    private lazy var firstTitle = createTitle()
    private lazy var secondTitle = createTitle()
    private lazy var thirdTitle = createTitle()
    
    private lazy var firstSubtitle = createSubtitle()
    private lazy var secondSubtitle = createSubtitle()
    private lazy var thirdSubtitle = createSubtitle()
    
    private lazy var firstImage = createImageView()
    private lazy var secondImage = createImageView()
    private lazy var thirdImage = createImageView()
    
    private lazy var usersChoiseImage: UIImageView = {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.backgroundColor = .clear
        return view
    }()
    
    private func createTitle() -> UILabel {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .left
        view.textColor = .black
        view.numberOfLines = 1
        view.font = .systemFont(ofSize: 14, weight: .semibold)
        return view
    }
    
    private func createSubtitle() -> UILabel {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.textAlignment = .left
        view.textColor = .gray
        view.numberOfLines = 0
        view.font = .systemFont(ofSize: 14, weight: .regular)
        return view
    }
    
    private func createImageView() -> UIImageView {
        let view = UIImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.widthAnchor ~= 30
        view.heightAnchor ~= 30
        return view
    }
    
    override func setupContent() {
        backgroundColor = .clear
        
        addSubview(topTitle)
        addSubview(firstImage)
        addSubview(firstTitle)
        addSubview(firstSubtitle)
        
        addSubview(secondImage)
        addSubview(secondTitle)
        addSubview(secondSubtitle)
        
        addSubview(thirdImage)
        addSubview(thirdTitle)
        addSubview(thirdSubtitle)
        addSubview(usersChoiseImage)
    }
    
    override func setupLayout() {
        
        topTitle.topAnchor ~= topAnchor
        topTitle.leftAnchor ~= leftAnchor + 16
        
        firstImage.topAnchor ~= topTitle.bottomAnchor + 16
        firstImage.leftAnchor ~= topTitle.leftAnchor
        
        firstTitle.topAnchor ~= firstImage.topAnchor
        firstTitle.leftAnchor ~= firstImage.rightAnchor + 8
        firstTitle.rightAnchor ~= rightAnchor - 16
        
        firstSubtitle.topAnchor ~= firstTitle.bottomAnchor + 8
        firstSubtitle.leftAnchor ~= firstTitle.leftAnchor
        firstSubtitle.rightAnchor ~= firstTitle.rightAnchor
        
        secondImage.topAnchor ~= firstSubtitle.bottomAnchor + 16
        secondImage.leftAnchor ~= topTitle.leftAnchor
        
        secondTitle.topAnchor ~= secondImage.topAnchor
        secondTitle.leftAnchor ~= firstTitle.leftAnchor
        secondTitle.rightAnchor ~= firstTitle.rightAnchor
        
        secondSubtitle.topAnchor ~= secondTitle.bottomAnchor + 8
        secondSubtitle.leftAnchor ~= firstSubtitle.leftAnchor
        secondSubtitle.rightAnchor ~= firstSubtitle.rightAnchor
        
        thirdImage.topAnchor ~= secondSubtitle.bottomAnchor + 16
        thirdImage.leftAnchor ~= topTitle.leftAnchor
        
        thirdTitle.topAnchor ~= secondImage.topAnchor
        thirdTitle.leftAnchor ~= firstTitle.leftAnchor
        thirdTitle.rightAnchor ~= firstTitle.rightAnchor
        
        thirdSubtitle.topAnchor ~= thirdTitle.bottomAnchor + 8
        thirdSubtitle.leftAnchor ~= firstSubtitle.leftAnchor
        thirdSubtitle.rightAnchor ~= firstSubtitle.rightAnchor
        
        usersChoiseImage.topAnchor ~= thirdSubtitle.bottomAnchor + 20
        usersChoiseImage.leftAnchor ~= leftAnchor
        usersChoiseImage.rightAnchor ~= rightAnchor
        usersChoiseImage.heightAnchor ~= 190
    }
}




