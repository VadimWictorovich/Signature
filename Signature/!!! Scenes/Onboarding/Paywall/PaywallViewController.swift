//
//  PaywallViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 21.10.25.
//

import UIKit
import StoreKit


final class PaywallViewController: BaseViewController {
    
    private let root = PaywallView()
    var nextPageHandler: (() -> Void)?
    
    private var freeTrialIsOn: Bool = true {
        didSet {
            root.paywallViewModel = makePaywallModel()
            root.viewModel = makeOnboardingModel()
        }
    }
    
    private var selectedPriceIndex: Int = 0 {
        didSet {
            root.paywallViewModel = makePaywallModel()
        }
    }
    private var weeklyText: String = "-"
    private var annualText: String = "-"
    private var weeklyForMonthText: String = "-"
    private var annualForMonthText: String = "-"
    private var weeklyForYearText: String = "-"
    private var annualForYearText: String = "-"
    
    override func loadView() {
        view = root
        
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .primary:
                if self.root.showExtraInformation == false {
                    self.root.showExtraInformation = true
                }
                else if self.root.showExtraInformation == true {
                    self.makePurchase()
                }
                root.viewModel = makeOnboardingModel()
            case .terms:
                presentTermsOfUse()
            case .privacy:
                presentPrivacyPolicy()
            case .restore:
                restore()
            }
        }
        root.actionChildHadler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .changeSwitch(let value):
                print(value)
                self.freeTrialIsOn = value
            case .selectedPrice(let index):
                self.selectedPriceIndex = index
            case .closePaywall:
                self.leave()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        UserDefaultsService.shared.hasSeenOnboarding = true
        
        ProFeatureService.shared.fetchPlacements { [weak self] products in
            guard let self else { return }
            
            let byID = Dictionary(uniqueKeysWithValues: products.map { ($0.productIdentifier, $0) })
            let weekly = byID[ProductType.weekly.rawValue]
            let weeklynt = byID[ProductType.weeklynt.rawValue]
            let annual = byID[ProductType.annual.rawValue]
            let annualnt = byID[ProductType.annualnt.rawValue]
            
            self.weeklyText = weekly.map { self.currencyString($0.price, locale: $0.priceLocale)} ?? "-"
            self.annualText = annual.map { self.currencyString($0.price, locale: $0.priceLocale)} ?? "-"
            self.weeklyForMonthText = weekly.map { self.monthlyPriceStringLocalized(for: $0)} ?? "-"
            self.annualForMonthText = annual.map { self.monthlyPriceStringLocalized(for: $0)} ?? "-"
            self.weeklyForYearText = weekly.map { self.yearlyPriceStringLocalized(for: $0)} ?? "-"
            self.annualForYearText = annual.map { self.yearlyPriceStringLocalized(for: $0)} ?? "-"
            print("🔥🔥🔥🔥🔥🔥🔥🔥")
            print("product weekly: \(weekly)")
            print("product weeklynt: \(weeklynt)")
            print("product annual: \(annual)")
            print("product annualnt: \(annualnt)")
            print("weeklyText: \(weeklyText)")
            print("annualText: \(annualText)")
            print("weeklyForMonthText: \(weeklyForMonthText)")
            print("annualForMonthText: \(annualForMonthText)")
            print("weeklyForYearText: \(weeklyForYearText)")
            print("annualForYearText:\(annualForYearText)")
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.root.paywallViewModel = makePaywallModel()
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        root.viewModel = makeOnboardingModel()
        root.paywallViewModel = makePaywallModel()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self else { return }
            self.root.showXButton = true
        }
    }
    
    private func makeOnboardingModel() -> OnboardingView.Model {
        return .init(
            topImage: UIImage(named: "paywallImageBG"),
            title: "",
            subtitle: "",
            buttonTitle: self.root.showExtraInformation == true && self.freeTrialIsOn == true ?
            "try_3_day".localized :TextForOnboardingScene.continue,
            currentPage: 3,
            totalPages: 4
        )
    }
    
    private func makePaywallModel() -> PaywallView.PaywallModel {
        
        return .init(
            prices: [
                .init(
                    index: 0,
                    planTitle: "annual_plan".localized,
                    freeTitle: "",
                    priceFromMonth: freeTrialIsOn ?
                        "3_day_free".localized + " " + "Then \(annualForMonthText) / month" :
                        "Then \(annualForMonthText) / month",
                    priceFromYear: "\(annualForYearText) / year",
                    popularTitle: "popular",
                    isSelected: selectedPriceIndex == 0,
                    isPopular: true
                ),
                .init(
                    index: 1,
                    planTitle: "weekly_plan".localized,
                    freeTitle: "",
                    priceFromMonth: freeTrialIsOn ?
                        "3_day_free".localized + " " + "Then \(weeklyForMonthText) / month" :
                        "Then \(weeklyForMonthText) / month",
                    priceFromYear: "\(weeklyForYearText) / year",
                    popularTitle: "popular",
                    isSelected: selectedPriceIndex == 1,
                    isPopular: false
                )
            ],
            freeTrial:
                    .init(
                        title: "free_trial".localized,
                        isOn: freeTrialIsOn
                    ),
            extraInformation: UIImage(named: "extraInf")!
        )
    }
    
    private func leave() {
        if let _ = navigationController {
            nextPageHandler?()
        } else {
            dismiss(animated: true)
        }
    }
    
    private func makePurchase() {
        
        var type: ProductType? {
            switch selectedPriceIndex {
            case 0:
                return freeTrialIsOn ? .annual : .annualnt
            case 1:
                return freeTrialIsOn ? .weekly : .weeklynt
            default:
                return nil
            }
        }
        guard let type else { return }
        
        ProFeatureService.shared.purchase(type) { [weak self] result in
            switch result {
            case .success:
                DispatchQueue.main.async {
                    self?.leave()
                }
            case .failure(let error):
                print("Payment error:", error)
                let alert = UIAlertController(title: "Payment error",
                                              message: "Please try again later.",
                                              preferredStyle: .alert)
                alert.addAction(.init(title: "OK", style: .default))
                DispatchQueue.main.async {
                    self?.present(alert, animated: true)
                }
            }
        }
    }
    
    private func currencyString(_ number: NSDecimalNumber, locale: Locale) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = locale
        return f.string(from: number) ?? number.stringValue
    }

    private func weeklyPriceStringLocalized(for product: SKProduct) -> String {
        guard let period = product.subscriptionPeriod else {
            return currencyString(product.price, locale: product.priceLocale)
        }
        let weeksInPeriod: Decimal = {
            switch period.unit {
            case .day:   return Decimal(period.numberOfUnits) / 7
            case .week:  return Decimal(period.numberOfUnits)
            case .month: return Decimal(period.numberOfUnits) * 4.345
            case .year:  return Decimal(period.numberOfUnits) * 52
            @unknown default: return 1
            }
        }()
        let priceDec = product.price as Decimal
        let perWeek  = (priceDec / weeksInPeriod) as NSDecimalNumber
        return currencyString(perWeek, locale: product.priceLocale)
    }
    
    private func monthlyPriceStringLocalized(for product: SKProduct) -> String {
        guard let period = product.subscriptionPeriod else {
            return currencyString(product.price, locale: product.priceLocale)
        }
        let monthsInPeriod: Decimal = {
            switch period.unit {
            case .day:   return Decimal(period.numberOfUnits) / 30
            case .week:  return Decimal(period.numberOfUnits) / 4.345
            case .month: return Decimal(period.numberOfUnits)
            case .year:  return Decimal(period.numberOfUnits) * 12
            @unknown default: return 1
            }
        }()
        let priceDec = product.price as Decimal
        let perMonth = (priceDec / monthsInPeriod) as NSDecimalNumber
        return currencyString(perMonth, locale: product.priceLocale)
    }
    
    private func yearlyPriceStringLocalized(for product: SKProduct) -> String {
        guard let period = product.subscriptionPeriod else {
            return currencyString(product.price, locale: product.priceLocale)
        }
        let yearsInPeriod: Decimal = {
            switch period.unit {
            case .day:   return Decimal(period.numberOfUnits) / 365
            case .week:  return Decimal(period.numberOfUnits) / 52
            case .month: return Decimal(period.numberOfUnits) / 12
            case .year:  return Decimal(period.numberOfUnits)
            @unknown default: return 1
            }
        }()
        let priceDec = product.price as Decimal
        let perYear = (priceDec / yearsInPeriod) as NSDecimalNumber
        return currencyString(perYear, locale: product.priceLocale)
    }

}
