//
//  CreateInitialsView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 8.10.25.
//

import UIKit

final class CreateInitialsView: BaseRootViewWithNavigation {
    
    // MARK: - Model
    struct Model {
        struct FontOption {
            let id: String
            let preview: String = "Aa"
            let title: String
            var isSelected: Bool
        }
        struct FontSize {
            let minValue: Float
            let maxValue: Float
            var currentValue: Float
        }
        struct ColorOption {
            enum Kind {
                case preset(id: String, color: UIColor)
                case palette
            }
            let kind: Kind
            var isSelected: Bool
        }
        let topTitle: String
        var initials: String
        let placeholder: String
        var fontOptions: [FontOption]
        var fontSize: FontSize
        var colors: [ColorOption]
        var selectedPickerColor: UIColor? = nil
        var isSaveEnabled: Bool
    }
    
    // MARK: - Actions
    enum ActionChild {
        case textChanged(String)
        case fontSelected(String)
        case fontSizeChanged(Float)
        case selectColor(String)
        case openColorPicker
        case save
    }
    
    var actionHandlerChild: (ActionChild) -> Void = { _ in }
    
    // MARK: - ViewModel
    var viewModel: Model? {
        didSet { configure(with: viewModel) }
    }
    
    // MARK: - UI
    private lazy var initialsContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray5.cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.04).cgColor
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = .init(width: 0, height: 4)
        return view
    }()
    
    private lazy var initialsTextField: UITextField = {
        let view = UITextField()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 18, weight: .semibold)
        view.textColor = .black
        view.tintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.textAlignment = .left
        view.autocapitalizationType = .words
        view.keyboardType = .default
        view.returnKeyType = .done
        view.addTarget(self, action: #selector(textFieldChanged(_:)), for: .editingChanged)
        return view
    }()
    
    private lazy var fontTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.textColor = .black
        view.text = "Select Font"
        return view
    }()
    
    private lazy var fontOptionsStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .horizontal
        view.spacing = 12
        view.alignment = .center
        view.distribution = .fillEqually
        view.isLayoutMarginsRelativeArrangement = true
        view.layoutMargins = .init(top: 0, left: 2, bottom: 0, right: 2)
        return view
    }()
    
    private lazy var typographyTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.textColor = .black
        view.text = "Typography"
        return view
    }()
    
    private lazy var fontSizeContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        return view
    }()
    
    private lazy var fontSizeLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 15, weight: .semibold)
        view.textColor = .black
        view.text = "Font Size"
        return view
    }()
    
    private lazy var fontSizeValueLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 18, weight: .semibold)
        view.textColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.text = "0"
        return view
    }()
    
    private lazy var fontSizeSlider: UISlider = {
        let view = UISlider()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.minimumTrackTintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.maximumTrackTintColor = UIColor.systemGray4
        view.thumbTintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.addAction(
            UIAction { [weak self, weak slider = view] _ in
                guard let self, let slider else { return }
                self.updateFontSizeValue(slider.value)
                self.actionHandlerChild(.fontSizeChanged(slider.value))
            },
            for: .valueChanged
        )
        return view
    }()
    
    private lazy var colorTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.textColor = .black
        view.text = "Color"
        return view
    }()
    
    private lazy var colorControlContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 28
        view.layer.cornerCurve = .continuous
        return view
    }()
    
    private lazy var colorStack: UIStackView = {
        let view = UIStackView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.axis = .horizontal
        view.spacing = 16
        view.alignment = .center
        view.distribution = .equalSpacing
        return view
    }()
    
    private lazy var saveButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setTitle("Save", for: .normal)
        view.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        view.setTitleColor(.white, for: .normal)
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.heightAnchor ~= 56
        view.backgroundColor = #colorLiteral(red: 0.8521687388, green: 0.9025605917, blue: 0.9968635449, alpha: 1)
        view.isEnabled = false
        view.setTitleColor(.white.withAlphaComponent(0.6), for: .disabled)
        view.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                self.actionHandlerChild(.save)
            },
            for: .touchUpInside
        )
        return view
    }()
    
    // MARK: - Lifecycle
    override func setupContent() {
        super.setupContent()
        
        addSubview(initialsContainer)
        initialsContainer.addSubview(initialsTextField)
        
        addSubview(fontTitleLabel)
        addSubview(fontOptionsStack)
        
        addSubview(typographyTitleLabel)
        addSubview(fontSizeContainer)
        fontSizeContainer.addSubview(fontSizeLabel)
        fontSizeContainer.addSubview(fontSizeValueLabel)
        fontSizeContainer.addSubview(fontSizeSlider)
        
        addSubview(colorTitleLabel)
        addSubview(colorControlContainer)
        colorControlContainer.addSubview(colorStack)
        
        addSubview(saveButton)
        initialsTextField.enableReturnKeyToDismissKeyboard()
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        initialsContainer.topAnchor ~= topTitle.bottomAnchor + 24
        initialsContainer.leftAnchor ~= leftAnchor + 24
        initialsContainer.rightAnchor ~= rightAnchor - 24
        initialsContainer.heightAnchor ~= 88
        
        initialsTextField.topAnchor ~= initialsContainer.topAnchor + 20
        initialsTextField.leftAnchor ~= initialsContainer.leftAnchor + 20
        initialsTextField.rightAnchor ~= initialsContainer.rightAnchor - 20
        initialsTextField.heightAnchor ~= 48
        
        fontTitleLabel.topAnchor ~= initialsContainer.bottomAnchor
        fontTitleLabel.leftAnchor ~= initialsContainer.leftAnchor
        fontTitleLabel.heightAnchor ~= 40
        
        fontOptionsStack.topAnchor ~= fontTitleLabel.bottomAnchor
        fontOptionsStack.leftAnchor ~= leftAnchor + 16
        fontOptionsStack.rightAnchor ~= rightAnchor - 16
        fontOptionsStack.heightAnchor ~= 108
        
        typographyTitleLabel.topAnchor ~= fontOptionsStack.bottomAnchor
        typographyTitleLabel.leftAnchor ~= initialsContainer.leftAnchor
        typographyTitleLabel.heightAnchor ~= 40
        
        fontSizeContainer.topAnchor ~= typographyTitleLabel.bottomAnchor
        fontSizeContainer.leftAnchor ~= initialsContainer.leftAnchor
        fontSizeContainer.rightAnchor ~= initialsContainer.rightAnchor
        fontSizeContainer.heightAnchor ~= 116
        
        fontSizeLabel.topAnchor ~= fontSizeContainer.topAnchor
        fontSizeLabel.leftAnchor ~= fontSizeContainer.leftAnchor + 20
        
        fontSizeValueLabel.centerYAnchor ~= fontSizeLabel.centerYAnchor
        fontSizeValueLabel.rightAnchor ~= fontSizeContainer.rightAnchor - 20
        
        fontSizeSlider.topAnchor ~= fontSizeLabel.bottomAnchor + 16
        fontSizeSlider.leftAnchor ~= fontSizeContainer.leftAnchor + 20
        fontSizeSlider.rightAnchor ~= fontSizeContainer.rightAnchor - 20
        fontSizeSlider.bottomAnchor ~= fontSizeContainer.bottomAnchor - 20
        
        colorTitleLabel.topAnchor ~= fontSizeContainer.bottomAnchor
        colorTitleLabel.leftAnchor ~= initialsContainer.leftAnchor
        colorTitleLabel.heightAnchor ~= 40
        
        colorControlContainer.topAnchor ~= colorTitleLabel.bottomAnchor
        colorControlContainer.leftAnchor ~= initialsContainer.leftAnchor
        colorControlContainer.rightAnchor ~= initialsContainer.rightAnchor
        colorControlContainer.heightAnchor ~= 84
        
        colorStack.leftAnchor ~= colorControlContainer.leftAnchor + 16
        colorStack.rightAnchor ~= colorControlContainer.rightAnchor - 16
        colorStack.centerYAnchor ~= colorControlContainer.centerYAnchor
        
//        saveButton.topAnchor ~= colorControlContainer.bottomAnchor + 32
        saveButton.leftAnchor ~= initialsContainer.leftAnchor
        saveButton.rightAnchor ~= initialsContainer.rightAnchor
        saveButton.bottomAnchor ~= safeAreaLayoutGuide.bottomAnchor - 24
    }
    
    // MARK: - Configuration
    private func configure(with model: Model?) {
        guard let model else {
            setTextTitle = "Create Initials"
            initialsTextField.text = ""
            initialsTextField.placeholder = "Enter initials"
            updateFontOptions([])
            fontSizeSlider.minimumValue = 0
            fontSizeSlider.maximumValue = 1
            fontSizeSlider.value = 0.17
            updateFontSizeValue(fontSizeSlider.value)
            updateColors([])
            updateSaveButton(enabled: false)
            return
        }
        setTextTitle = model.topTitle
        if initialsTextField.text != model.initials {
            initialsTextField.text = model.initials
        }
        initialsTextField.placeholder = model.placeholder
        updateFontOptions(model.fontOptions)
        fontSizeSlider.minimumValue = model.fontSize.minValue
        fontSizeSlider.maximumValue = model.fontSize.maxValue
        if fontSizeSlider.value != model.fontSize.currentValue {
            fontSizeSlider.value = model.fontSize.currentValue
        }
        updateFontSizeValue(model.fontSize.currentValue)
        updateColors(model.colors)
        updateSaveButton(enabled: model.isSaveEnabled)
        
        model.fontOptions.forEach { [weak self] in
            if $0.isSelected == true {
                guard let self else { return }
                self.initialsTextField.font = self.transformFont($0.id, size: model.fontSize.currentValue)
            }
        }
        
        if let pickerColor = model.selectedPickerColor {
            self.initialsTextField.textColor = pickerColor
            return
        }
        
        model.colors.forEach { [weak self] in
            if $0.isSelected == true {
                switch $0.kind {
                case .preset(id: _, color: let color):
                    guard let self else { return }
                    self.initialsTextField.textColor = color
                case .palette:
                    break
                }
            }
        }
    }
    
    private func updateFontOptions(_ options: [Model.FontOption]) {
        fontOptionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        options.forEach { option in
            let button = makeFontOptionButton(for: option)
            fontOptionsStack.addArrangedSubview(button)
        }
    }
    
    private func makeFontOptionButton(for option: Model.FontOption) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor ~= 96
        button.heightAnchor ~= 108
        button.layer.cornerRadius = 24
        button.layer.cornerCurve = .continuous
        button.layer.borderWidth = option.isSelected ? 2 : 0
        button.layer.borderColor = option.isSelected ? #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1).cgColor : UIColor.clear.cgColor
        button.backgroundColor = option.isSelected ? UIColor.white : UIColor.systemGray6
        button.contentEdgeInsets = .init(top: 16, left: 12, bottom: 16, right: 12)
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        
        let previewFont = transformFont(option.id, size: 28)
        let titleFont = transformFont(option.id, size: 14)
        
        let previewAttributes: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 28, weight: .semibold),
            .font: previewFont,
            .foregroundColor: UIColor.black
        ]
        let titleAttributes: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 14, weight: .regular),
            .font: titleFont,
            .foregroundColor: UIColor.systemGray
        ]
        let text = NSMutableAttributedString(string: "\(option.preview)\n", attributes: previewAttributes)
        text.append(NSAttributedString(string: option.title, attributes: titleAttributes))
        button.setAttributedTitle(text, for: .normal)
        
        button.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                self.actionHandlerChild(.fontSelected(option.id))
            },
            for: .touchUpInside
        )
        
        return button
    }
    
    private func updateFontSizeValue(_ value: Float) {
        let rounded = Int(round(value))
        fontSizeValueLabel.text = String(rounded)
    }
    
    private func updateColors(_ options: [Model.ColorOption]) {
        colorStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        options.forEach { option in
            let button = makeColorButton(for: option)
            colorStack.addArrangedSubview(button)
        }
    }
    
    private func makeColorButton(for option: Model.ColorOption) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.widthAnchor ~= 48
        button.heightAnchor ~= 48
        button.layer.cornerRadius = 24
        button.layer.cornerCurve = .continuous
        button.layer.borderWidth = option.isSelected ? 3 : 1
        button.layer.borderColor = option.isSelected ? #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1).cgColor : UIColor.systemGray4.cgColor
        button.backgroundColor = UIColor.white
        
        let innerCircle = UIView()
        innerCircle.translatesAutoresizingMaskIntoConstraints = false
        innerCircle.layer.cornerRadius = 16
        innerCircle.layer.cornerCurve = .continuous
        innerCircle.layer.masksToBounds = true
        innerCircle.isUserInteractionEnabled = false
        button.addSubview(innerCircle)
        
        innerCircle.centerXAnchor ~= button.centerXAnchor
        innerCircle.centerYAnchor ~= button.centerYAnchor
        innerCircle.widthAnchor ~= 32
        innerCircle.heightAnchor ~= 32
        
        switch option.kind {
        case let .preset(id, color):
            innerCircle.backgroundColor = color
            button.addAction(
                UIAction { [weak self] _ in
                    self?.actionHandlerChild(.selectColor(id))
                },
                for: .touchUpInside
            )
        case .palette:
            innerCircle.backgroundColor = UIColor.clear
            let gradientLayer = CAGradientLayer()
            gradientLayer.frame = CGRect(origin: .zero, size: CGSize(width: 32, height: 32))
            gradientLayer.colors = [
                UIColor.systemRed.cgColor,
                UIColor.systemYellow.cgColor,
                UIColor.systemGreen.cgColor,
                UIColor.systemBlue.cgColor,
                UIColor.systemPurple.cgColor
            ]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0)
            gradientLayer.endPoint = CGPoint(x: 1, y: 1)
            gradientLayer.cornerRadius = 16
            innerCircle.layer.insertSublayer(gradientLayer, at: 0)
            button.addAction(
                UIAction { [weak self] _ in
                    self?.actionHandlerChild(.openColorPicker)
                },
                for: .touchUpInside
            )
        }
        
        return button
    }
    
    private func updateSaveButton(enabled: Bool) {
        saveButton.isEnabled = enabled
        let backgroundColor = enabled ? #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1) : #colorLiteral(red: 0.8521687388, green: 0.9025605917, blue: 0.9968635449, alpha: 1)
        saveButton.backgroundColor = backgroundColor
        saveButton.alpha = enabled ? 1 : 0.9
    }
    
    private func transformFont(_ fontID: String, size: Float) -> UIFont {
        if fontID == "1" {
            return .boldSystemFont(ofSize: CGFloat(size))
        }
        if fontID == "2" {
            return UIFont(name: "Georgia", size: CGFloat(size)) ?? .boldSystemFont(ofSize: CGFloat(size))
        }
        if fontID == "3" {
            return UIFont(name: "ArialMT", size: CGFloat(size)) ?? .boldSystemFont(ofSize: CGFloat(size))
        }
        if fontID == "4" {
            return UIFont(name: "Optima-Regular", size: CGFloat(size)) ?? .boldSystemFont(ofSize: CGFloat(size))
        }
        return .systemFont(ofSize: 17)
    }
    
    // MARK: - Actions
    @objc
    private func textFieldChanged(_ sender: UITextField) {
        actionHandlerChild(.textChanged(sender.text ?? ""))
    }
}
