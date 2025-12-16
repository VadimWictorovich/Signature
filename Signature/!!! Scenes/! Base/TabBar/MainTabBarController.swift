//
//  MainTabBarController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 9.10.25.
//

import UIKit

final class MainTabBarController: UITabBarController {
    // MARK: - Constants
    private let accentColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
    private let unselectedColor = UIColor.black
    private let tabBarBackgroundColor = #colorLiteral(red: 0.937254902, green: 0.937254902, blue: 0.9490196078, alpha: 1)
    private let horizontalInset: CGFloat = 42
    private let verticalInset: CGFloat = 10
    private let visibleBarHeight: CGFloat = 60
    private let itemSize = CGSize(width: 40, height: 40)
    
    private let customTabBarView = UIView()
    private var tabButtons: [CustomTabBarButton] = []
    
    private var isCustomTabBarHidden = false
    
    override var selectedIndex: Int {
        didSet { updateSelection(for: selectedIndex) }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        setupTabs()
        setupCustomTabBar()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutSystemTabBar()
        layoutCustomTabBar()
    }
    
    // MARK: - Setup
    private func configureAppearance() {
        tabBar.backgroundImage = UIImage()
        tabBar.shadowImage = UIImage()
        tabBar.isTranslucent = true
        tabBar.tintColor = accentColor
        tabBar.unselectedItemTintColor = unselectedColor
        tabBar.itemPositioning = .centered
        tabBar.itemSpacing = 12
        tabBar.alpha = 0.001
        tabBar.isUserInteractionEnabled = false
        
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = tabBarBackgroundColor
        appearance.shadowColor = nil
        appearance.shadowImage = nil
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
    }
    
    private func setupTabs() {
        let controllers = TabItem.allCases.map { item -> UIViewController in
            let controller = item.makeController()
            controller.tabBarItem = makeTabBarItem()
            return wrapInNavigation(controller)
        }
        viewControllers = controllers
    }
    
    private func makeTabBarItem() -> UITabBarItem {
        let tabBarItem = UITabBarItem(title: nil, image: nil, selectedImage: nil)
        tabBarItem.isEnabled = false
        return tabBarItem
    }
    
    private func wrapInNavigation(_ rootViewController: UIViewController) -> UINavigationController {
        let navigationController = UINavigationController(rootViewController: rootViewController)
        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.tabBarItem = rootViewController.tabBarItem
        return navigationController
    }
    
    private func setupCustomTabBar() {
        customTabBarView.removeFromSuperview()
        view.addSubview(customTabBarView)
        customTabBarView.backgroundColor = tabBarBackgroundColor
        customTabBarView.layer.masksToBounds = false
        customTabBarView.layer.cornerCurve = .continuous
        customTabBarView.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        customTabBarView.layer.shadowOpacity = 1
        customTabBarView.layer.shadowRadius = 12
        customTabBarView.layer.shadowOffset = .init(width: 0, height: 6)
        
        tabButtons.forEach { $0.removeFromSuperview() }
        tabButtons = TabItem.allCases.enumerated().map { index, item in
            let button = CustomTabBarButton()
            button.configure(
                normalImageName: item.iconAssetName,
                selectedImageName: item.selectedIconAssetName,
                accent: accentColor,
                normal: unselectedColor
            )
            button.tag = index
            button.accessibilityLabel = item.accessibilityLabel
            button.addTarget(self, action: #selector(handleTabButton(_:)), for: .touchUpInside)
            customTabBarView.addSubview(button)
            return button
        }
        view.bringSubviewToFront(customTabBarView)
        updateSelection(for: selectedIndex)
    }
    
    // MARK: - Layout
    private func layoutSystemTabBar() {
        var frame = tabBar.frame
        let bottomInset = view.safeAreaInsets.bottom
        frame.size.height = visibleBarHeight + bottomInset
        frame.origin.y = view.bounds.height - frame.size.height - verticalInset
        frame.origin.x = horizontalInset
        frame.size.width = view.bounds.width - horizontalInset * 2
        tabBar.frame = frame
    }
    
    private func layoutCustomTabBar() {
        guard tabButtons.isEmpty == false else { return }
        let bottomInset = view.safeAreaInsets.bottom
        let containerHeight = visibleBarHeight
        let containerY = tabBar.frame.maxY - bottomInset - containerHeight
        customTabBarView.transform = .identity
        customTabBarView.frame = CGRect(x: tabBar.frame.origin.x, y: containerY, width: tabBar.frame.width, height: containerHeight)
        customTabBarView.layer.cornerRadius = containerHeight / 2
        let insetBounds = customTabBarView.bounds.insetBy(dx: 16, dy: 8)
        let count = CGFloat(tabButtons.count)
        let totalButtonWidth = count * itemSize.width
        let spacing: CGFloat
        if count > 1 {
            let rawSpacing = (insetBounds.width - totalButtonWidth) / (count - 1)
            spacing = max(rawSpacing, 0)
        } else {
            spacing = 0
        }
        var currentX = insetBounds.minX
        let originY = insetBounds.midY - itemSize.height / 2
        for button in tabButtons {
            button.frame = CGRect(origin: CGPoint(x: currentX, y: originY), size: itemSize)
            currentX += itemSize.width + spacing
        }
        customTabBarView.layer.shadowPath = UIBezierPath(
            roundedRect: customTabBarView.bounds,
            cornerRadius: customTabBarView.layer.cornerRadius
        ).cgPath
        
        applyHiddenStateIfNeeded(animated: false)
    }
    
    // MARK: - Actions
    @objc
    private func handleTabButton(_ sender: CustomTabBarButton) {
        guard sender.tag < viewControllers?.count ?? 0 else { return }
        selectedIndex = sender.tag
    }
    
    private func updateSelection(for index: Int) {
        guard tabButtons.indices.contains(index) else { return }
        for (idx, button) in tabButtons.enumerated() {
            button.isSelected = idx == index
        }
    }
    
    // MARK: - Visibility
    override func setTabBarHidden(_ hidden: Bool, animated: Bool) {
        guard hidden != isCustomTabBarHidden else { return }
        isCustomTabBarHidden = hidden
        view.layoutIfNeeded()
        applyHiddenStateIfNeeded(animated: animated)
    }
    
    private func applyHiddenStateIfNeeded(animated: Bool) {
        let transform = hiddenTransform()
        let animations = {
            if self.isCustomTabBarHidden {
                self.customTabBarView.transform = transform
                self.customTabBarView.alpha = 0
            } else {
                self.customTabBarView.transform = .identity
                self.customTabBarView.alpha = 1
            }
        }
        let completion: (Bool) -> Void = { _ in
            self.customTabBarView.isUserInteractionEnabled = !self.isCustomTabBarHidden
        }
        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut], animations: animations, completion: completion)
        } else {
            animations()
            completion(true)
        }
    }
    
    private func hiddenTransform() -> CGAffineTransform {
        let offset = customTabBarView.bounds.height + 40
        return CGAffineTransform(translationX: 0, y: offset)
    }
}

// MARK: - TabItem
private extension MainTabBarController {
    enum TabItem: CaseIterable {
        case home
        case signature
        case scan
        case settings
        
        func makeController() -> UIViewController {
            switch self {
            case .home:
                return HomeViewController()
            case .signature:
                return SignatureViewController()
            case .scan:
                return InitialsViewController()
            case .settings:
                return SettingsViewController()
            }
        }
        
        var iconAssetName: String {
            switch self {
            case .home:
                return "con_23"
            case .signature:
                return "con_4"
            case .scan:
                return "con_9"
            case .settings:
                return "con_5"
            }
        }
        
        var selectedIconAssetName: String? {
            nil
        }
        
        var accessibilityLabel: String {
            switch self {
            case .home:
                return "Home"
            case .signature:
                return "Signature"
            case .scan:
                return "Scan"
            case .settings:
                return "Settings"
            }
        }
    }
}

// MARK: - CustomTabBarButton
private final class CustomTabBarButton: UIControl {
    private let backgroundView = UIView()
    private let imageView = UIImageView()
    
    private var normalImage: UIImage?
    private var selectedImage: UIImage?
    private var accentColor: UIColor = .systemBlue
    private var normalColor: UIColor = .black
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isAccessibilityElement = true
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        isAccessibilityElement = true
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        addSubview(backgroundView)
        backgroundView.addSubview(imageView)
        backgroundView.layer.cornerCurve = .continuous
        backgroundView.layer.masksToBounds = true
        backgroundView.layer.borderWidth = 1
        backgroundView.layer.borderColor = UIColor.black.withAlphaComponent(0.12).cgColor
        backgroundView.isUserInteractionEnabled = false
        
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = normalColor
        imageView.isUserInteractionEnabled = false
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundView.frame = bounds
        backgroundView.layer.cornerRadius = bounds.height / 2
        let inset: CGFloat = 12
        imageView.frame = bounds.insetBy(dx: inset, dy: inset)
    }
    
    override var isHighlighted: Bool {
        didSet {
            let scale: CGFloat = isHighlighted ? 0.92 : 1
            UIView.animate(withDuration: 0.15) {
                self.transform = CGAffineTransform(scaleX: scale, y: scale)
            }
        }
    }
    
    override var isSelected: Bool {
        didSet { updateAppearance() }
    }
    
    func configure(normalImageName: String, selectedImageName: String?, accent: UIColor, normal: UIColor) {
        normalImage = UIImage(named: normalImageName)?.withRenderingMode(.alwaysTemplate)
        if let selectedImageName {
            selectedImage = UIImage(named: selectedImageName)?.withRenderingMode(.alwaysTemplate)
        }
        accentColor = accent
        normalColor = normal
        imageView.image = normalImage
        updateAppearance()
    }
    
    private func updateAppearance() {
        backgroundView.backgroundColor = isSelected ? .white : .clear
        backgroundView.layer.borderColor = (isSelected ? accentColor : UIColor.black.withAlphaComponent(0.12)).cgColor
        let image = isSelected ? (selectedImage ?? normalImage) : normalImage
        imageView.image = image
        imageView.tintColor = isSelected ? accentColor : normalColor
    }
}
