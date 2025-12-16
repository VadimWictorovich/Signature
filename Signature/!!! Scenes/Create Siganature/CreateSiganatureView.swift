//
//  CreateSiganatureView.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import UIKit

final class CreateSiganatureView: BaseRootViewWithNavigation {
    
    // MARK: - Model
    struct Model {
        struct Width {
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
        let secondaryTitle: String
        var width: Width
        var colors: [ColorOption]
        var selectedPickerColor: UIColor? = nil
        var isSaveEnabled: Bool
    }
    
    // MARK: - Actions
    enum ActionChild {
        case erase
        case widthChanged(Float)
        case selectColor(String)
        case openColorPicker
        case drawingChanged(hasSignature: Bool)
        case save
    }
    var actionHandlerChild: (ActionChild) -> Void = { _ in }
    
    // MARK: - ViewModel
    var viewModel: Model? {
        didSet { configure(with: viewModel) }
    }
    
    // MARK: - UI
    private lazy var secondaryTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 20, weight: .semibold)
        view.textColor = .black
        view.textAlignment = .center
        view.text = "Write your signature"
        return view
    }()
    
    private lazy var signatureCanvasContainer: UIView = {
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
    
    private lazy var signatureCanvasView: SignatureDrawingView = {
        let view = SignatureDrawingView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        view.onDrawingChanged = { [weak self] hasDrawing in
            self?.actionHandlerChild(.drawingChanged(hasSignature: hasDrawing))
        }
        return view
    }()
    
    private lazy var eraseButton: UIButton = {
        let view = UIButton(type: .system)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.tintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.setImage(UIImage(systemName: "eraser"), for: .normal)
        view.addAction(
            UIAction { [weak self] _ in
                guard let self else { return }
                self.actionHandlerChild(.erase)
            },
            for: .touchUpInside
        )
        view.widthAnchor ~= 32
        view.heightAnchor ~= 32
        return view
    }()
    
    private lazy var widthTitleLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 16, weight: .semibold)
        view.textColor = .black
        view.text = "Width"
        return view
    }()
    
    private lazy var widthControlContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        return view
    }()
    
    private lazy var widthSlider: UISlider = {
        let view = UISlider()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.minimumTrackTintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.maximumTrackTintColor = UIColor.systemGray4
        view.thumbTintColor = #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1)
        view.addAction(
            UIAction { [weak self, weak slider = view] _ in
                guard let self, let slider else { return }
                self.signatureCanvasView.lineWidth = CGFloat(slider.value)
                self.actionHandlerChild(.widthChanged(slider.value))
            },
            for: .valueChanged
        )
        return view
    }()
    
    private lazy var widthMinLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 13, weight: .regular)
        view.textColor = .systemGray
        view.text = "0"
        return view
    }()
    
    private lazy var widthMaxLabel: UILabel = {
        let view = UILabel()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.font = .systemFont(ofSize: 13, weight: .regular)
        view.textColor = .systemGray
        view.text = "100"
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
        
        addSubview(secondaryTitleLabel)
        addSubview(signatureCanvasContainer)
        signatureCanvasContainer.addSubview(signatureCanvasView)
        signatureCanvasContainer.addSubview(eraseButton)
        addSubview(widthTitleLabel)
        addSubview(widthControlContainer)
        widthControlContainer.addSubview(widthMinLabel)
        widthControlContainer.addSubview(widthSlider)
        widthControlContainer.addSubview(widthMaxLabel)
        addSubview(colorTitleLabel)
        addSubview(colorControlContainer)
        colorControlContainer.addSubview(colorStack)
        addSubview(saveButton)
    }
    
    override func setupLayout() {
        super.setupLayout()
        
        secondaryTitleLabel.topAnchor ~= topTitle.bottomAnchor + 24
        secondaryTitleLabel.leftAnchor ~= leftAnchor + 24
        secondaryTitleLabel.rightAnchor ~= rightAnchor - 24
        
        signatureCanvasContainer.topAnchor ~= secondaryTitleLabel.bottomAnchor + 20
        signatureCanvasContainer.leftAnchor ~= leftAnchor + 24
        signatureCanvasContainer.rightAnchor ~= rightAnchor - 24
        signatureCanvasContainer.heightAnchor ~= 220
        
        signatureCanvasView.topAnchor ~= signatureCanvasContainer.topAnchor + 12
        signatureCanvasView.leftAnchor ~= signatureCanvasContainer.leftAnchor + 12
        signatureCanvasView.rightAnchor ~= signatureCanvasContainer.rightAnchor - 12
        signatureCanvasView.bottomAnchor ~= signatureCanvasContainer.bottomAnchor - 12
        
        eraseButton.topAnchor ~= signatureCanvasContainer.topAnchor + 16
        eraseButton.rightAnchor ~= signatureCanvasContainer.rightAnchor - 16
        
        widthTitleLabel.topAnchor ~= signatureCanvasContainer.bottomAnchor + 24
        widthTitleLabel.leftAnchor ~= signatureCanvasContainer.leftAnchor
        
        widthControlContainer.topAnchor ~= widthTitleLabel.bottomAnchor + 12
        widthControlContainer.leftAnchor ~= signatureCanvasContainer.leftAnchor
        widthControlContainer.rightAnchor ~= signatureCanvasContainer.rightAnchor
        widthControlContainer.heightAnchor ~= 72
        
        widthMinLabel.leftAnchor ~= widthControlContainer.leftAnchor + 20
        widthMinLabel.centerYAnchor ~= widthSlider.centerYAnchor
        
        widthMaxLabel.rightAnchor ~= widthControlContainer.rightAnchor - 20
        widthMaxLabel.centerYAnchor ~= widthSlider.centerYAnchor
        
        widthSlider.leftAnchor ~= widthMinLabel.rightAnchor + 12
        widthSlider.rightAnchor ~= widthMaxLabel.leftAnchor - 12
        widthSlider.centerYAnchor ~= widthControlContainer.centerYAnchor
        
        colorTitleLabel.topAnchor ~= widthControlContainer.bottomAnchor + 24
        colorTitleLabel.leftAnchor ~= signatureCanvasContainer.leftAnchor
        
        colorControlContainer.topAnchor ~= colorTitleLabel.bottomAnchor + 12
        colorControlContainer.leftAnchor ~= signatureCanvasContainer.leftAnchor
        colorControlContainer.rightAnchor ~= signatureCanvasContainer.rightAnchor
        colorControlContainer.heightAnchor ~= 84
        
        colorStack.leftAnchor ~= colorControlContainer.leftAnchor + 16
        colorStack.rightAnchor ~= colorControlContainer.rightAnchor - 16
        colorStack.centerYAnchor ~= colorControlContainer.centerYAnchor
        
        saveButton.topAnchor ~= colorControlContainer.bottomAnchor + 32
        saveButton.leftAnchor ~= signatureCanvasContainer.leftAnchor
        saveButton.rightAnchor ~= signatureCanvasContainer.rightAnchor
        saveButton.bottomAnchor ~= safeAreaLayoutGuide.bottomAnchor - 24
    }
    
    // MARK: - Public
    func clearSignatureCanvas() {
        signatureCanvasView.clear()
    }
    
    func hasSignature() -> Bool {
        signatureCanvasView.hasDrawing
    }
    
    func signatureImage(backgroundColor: UIColor? = nil) -> UIImage? {
        signatureCanvasView.renderImage(backgroundColor: backgroundColor)
    }
    
    // MARK: - Configuration
    private func configure(with model: Model?) {
        guard let model else {
            secondaryTitleLabel.text = "Write your signature"
            signatureCanvasView.lineWidth = 0
            signatureCanvasView.strokeColor = .black
            widthSlider.minimumValue = 0
            widthSlider.maximumValue = 1
            widthSlider.value = 0
            widthMinLabel.text = "0"
            widthMaxLabel.text = "1"
            updateColors([], selectedPickerColor: nil)
            updateSaveButton(enabled: false)
            return
        }
        setTextTitle = model.topTitle
        
        secondaryTitleLabel.text = model.secondaryTitle
        widthMinLabel.text = String(Int(model.width.minValue))
        widthMaxLabel.text = String(Int(model.width.maxValue))
        widthSlider.minimumValue = model.width.minValue
        widthSlider.maximumValue = model.width.maxValue
        if widthSlider.value != model.width.currentValue {
            widthSlider.value = model.width.currentValue
        }
        signatureCanvasView.lineWidth = CGFloat(model.width.currentValue)
        
        updateColors(model.colors, selectedPickerColor: model.selectedPickerColor)
        
        let strokeColor = currentStrokeColor(from: model.colors, selectedPickerColor: model.selectedPickerColor)
        signatureCanvasView.strokeColor = strokeColor
        updateSaveButton(enabled: model.isSaveEnabled)
    }
    
    private func updateColors(_ options: [Model.ColorOption], selectedPickerColor: UIColor?) {
        colorStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        options.forEach { option in
            let button = makeColorButton(for: option, selectedPickerColor: selectedPickerColor)
            colorStack.addArrangedSubview(button)
        }
    }
    
    private func makeColorButton(for option: Model.ColorOption, selectedPickerColor: UIColor?) -> UIButton {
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
            innerCircle.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            innerCircle.backgroundColor = color
            button.addAction(
                UIAction { [weak self] _ in
                    self?.actionHandlerChild(.selectColor(id))
                },
                for: .touchUpInside
            )
        case .palette:
            if let selectedPickerColor {
                innerCircle.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
                innerCircle.backgroundColor = selectedPickerColor
            } else {
                innerCircle.backgroundColor = UIColor.clear
                innerCircle.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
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
            }
            button.addAction(
                UIAction { [weak self] _ in
                    self?.actionHandlerChild(.openColorPicker)
                },
                for: .touchUpInside
            )
        }
        
        return button
    }
    
    private func currentStrokeColor(from options: [Model.ColorOption], selectedPickerColor: UIColor?) -> UIColor {
        if let selectedPickerColor {
            return selectedPickerColor
        }
        for option in options where option.isSelected {
            if case let .preset(_, color) = option.kind {
                return color
            }
        }
        for option in options {
            if case let .preset(_, color) = option.kind {
                return color
            }
        }
        return .black
    }
    
    private func updateSaveButton(enabled: Bool) {
        saveButton.isEnabled = enabled
        let backgroundColor = enabled ? #colorLiteral(red: 0.231372549, green: 0.4980392157, blue: 0.9960784314, alpha: 1) : #colorLiteral(red: 0.8521687388, green: 0.9025605917, blue: 0.9968635449, alpha: 1)
        saveButton.backgroundColor = backgroundColor
        saveButton.alpha = enabled ? 1 : 0.9
    }
}

// MARK: - SignatureDrawingView
private final class SignatureDrawingView: UIView {
    private struct Stroke {
        let path: UIBezierPath
        let color: UIColor
    }
    
    var strokeColor: UIColor = .black
    var lineWidth: CGFloat = 5
    var onDrawingChanged: (Bool) -> Void = { _ in }
    
    var hasDrawing: Bool {
        !strokes.isEmpty || currentStroke != nil
    }
    
    private var strokes: [Stroke] = []
    private var currentStroke: Stroke?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = false
        contentMode = .redraw
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        isMultipleTouchEnabled = false
        contentMode = .redraw
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        let wasEmpty = strokes.isEmpty && currentStroke == nil
        let path = UIBezierPath()
        path.lineWidth = max(lineWidth, 1)
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        path.move(to: point)
        currentStroke = Stroke(path: path, color: strokeColor)
        setNeedsDisplay()
        if wasEmpty {
            onDrawingChanged(true)
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self), var stroke = currentStroke else { return }
        stroke.path.addLine(to: point)
        currentStroke = Stroke(path: stroke.path, color: stroke.color)
        setNeedsDisplay()
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        finishStroke()
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        finishStroke()
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        for stroke in strokes {
            stroke.color.setStroke()
            stroke.path.stroke()
        }
        if let stroke = currentStroke {
            stroke.color.setStroke()
            stroke.path.stroke()
        }
    }
    
    func clear() {
        strokes.removeAll()
        currentStroke = nil
        setNeedsDisplay()
        onDrawingChanged(false)
    }
    
    func renderImage(backgroundColor: UIColor?) -> UIImage? {
        guard bounds.width > 0, bounds.height > 0 else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        format.opaque = backgroundColor != nil
        let renderer = UIGraphicsImageRenderer(bounds: bounds, format: format)
        return renderer.image { context in
            if let backgroundColor {
                backgroundColor.setFill()
                context.fill(bounds)
            } else {
                context.cgContext.setFillColor(UIColor.clear.cgColor)
                context.cgContext.fill(bounds)
            }
            for stroke in strokes {
                stroke.color.setStroke()
                stroke.path.stroke()
            }
            if let stroke = currentStroke {
                stroke.color.setStroke()
                stroke.path.stroke()
            }
        }
    }
    
    private func finishStroke() {
        guard let stroke = currentStroke else { return }
        stroke.path.lineCapStyle = .round
        stroke.path.lineJoinStyle = .round
        strokes.append(stroke)
        currentStroke = nil
        setNeedsDisplay()
    }
}
