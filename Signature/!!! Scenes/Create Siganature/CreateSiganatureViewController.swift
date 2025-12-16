//
//  CreateSiganatureViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 24.09.25.
//

import UIKit

final class CreateSiganatureViewController: BaseViewController {
    
    private let root = CreateSiganatureView()
    
    private var viewModel: CreateSiganatureView.Model? {
        didSet {
            guard let viewModel else { return }
            root.viewModel = viewModel
        }
    }
    
    private var selectedWidth: Float = 5 {
        didSet {
            guard let viewModel else { return }
            var newViewModel = viewModel
            newViewModel.width.currentValue = selectedWidth
            self.viewModel = newViewModel
        }
    }
    
    private var selectedColorId: String? {
        didSet {
            guard let viewModel else { return }
            var newViewModel = viewModel
            for i in newViewModel.colors.indices {
                switch newViewModel.colors[i].kind {
                case let .preset(id, _):
                    newViewModel.colors[i].isSelected = id == selectedColorId
                case .palette:
                    newViewModel.colors[i].isSelected = selectedPickerColor != nil && selectedColorId == nil
                }
            }
            if selectedColorId != nil {
                newViewModel.selectedPickerColor = nil
            }
            self.viewModel = newViewModel
            if selectedColorId != nil {
                selectedPickerColor = nil
            }
        }
    }
    
    private var selectedPickerColor: UIColor? {
        didSet {
            guard let viewModel else { return }
            guard let selectedPickerColor else {
                var newViewModel = viewModel
                newViewModel.selectedPickerColor = nil
                for i in newViewModel.colors.indices {
                    if case .palette = newViewModel.colors[i].kind {
                        newViewModel.colors[i].isSelected = false
                    }
                }
                self.viewModel = newViewModel
                return
            }
            var newViewModel = viewModel
            newViewModel.selectedPickerColor = selectedPickerColor
            for i in newViewModel.colors.indices {
                switch newViewModel.colors[i].kind {
                case .preset:
                    newViewModel.colors[i].isSelected = false
                case .palette:
                    newViewModel.colors[i].isSelected = true
                }
            }
            self.viewModel = newViewModel
            if selectedColorId != nil {
                selectedColorId = nil
            }
        }
    }
    
    private var hasSignature: Bool = false {
        didSet {
            guard let viewModel else { return }
            var newViewModel = viewModel
            newViewModel.isSaveEnabled = hasSignature
            self.viewModel = newViewModel
        }
    }
    
    private var saveName: String?
    
    override func loadView() {
        view = root
        
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .back:
                self.navigationController?.popViewController(animated: true)
            case .rightAction:
                break
            }
        }
        root.actionHandlerChild = { [weak self] action in
            guard let self else { return }
            switch action {
            case .erase:
                self.handleErase()
            case .widthChanged(let value):
                self.handleWidthChange(value)
            case .selectColor(let id):
                self.selectPresetColor(id)
            case .openColorPicker:
                self.presentColorPicker()
            case .drawingChanged(let hasSignature):
                self.hasSignature = hasSignature
            case .save:
                self.showAlertName()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureInitialState()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(true, animated: true)  // скрыть
        }
    }
    
    // MARK: - Actions
    private func handleErase() {
        root.clearSignatureCanvas()
        hasSignature = false
    }
    
    private func handleWidthChange(_ value: Float) {
        selectedWidth = value
    }
    
    private func selectPresetColor(_ id: String) {
        selectedColorId = id
    }
    
    private func presentColorPicker() {
        let picker = UIColorPickerViewController()
        picker.delegate = self
        picker.supportsAlpha = false
        picker.selectedColor = currentStrokeColor()
        present(picker, animated: true)
    }
    
    private func showAlertName() {
        let alert = UIAlertController(title: "File name", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Enter name"
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default, handler: { [weak self] _ in
            if let key = alert.textFields?.first?.text, !key.isEmpty {
                guard let self else { return }
                self.saveName = key
                self.handleSave()
            }
        }))
        self.present(alert, animated: true)
    }
    
    private func handleSave() {
        guard let image = exportSignatureImage() else { return }
        print("🖼️ [CreateSiganatureViewController] Signature image generated with size: \(image.size)")
        let dataImage = image.pngData()
        let newSignature = CoreDataService.shared.createSignature()
        newSignature.uuid = UUID()
        newSignature.name = saveName
        newSignature.date = createDateString()
        newSignature.signatureImage = dataImage
        CoreDataService.shared.saveData()
        print("💾 Данные успешно сохранены в CoreData")
        
        UserDefaultsService.shared.diagnosticsLimit += 1
        self.navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Helpers
    private func configureInitialState() {
        let defaultModel = CreateSiganatureView.Model.def
        viewModel = defaultModel
        selectedWidth = defaultModel.width.currentValue
        if let presetId = defaultModel.selectedPresetColorId {
            selectedColorId = presetId
        }
        if let pickerColor = defaultModel.selectedPickerColor {
            selectedPickerColor = pickerColor
        }
        hasSignature = root.hasSignature()
    }
    
    private func color(for id: String) -> UIColor? {
        guard let viewModel else { return nil }
        for option in viewModel.colors {
            if case let .preset(optionId, color) = option.kind, optionId == id {
                return color
            }
        }
        return nil
    }
    
    private func currentStrokeColor() -> UIColor {
        if let selectedPickerColor {
            return selectedPickerColor
        }
        if let selectedColorId, let color = color(for: selectedColorId) {
            return color
        }
        if let fallback = viewModel?.colors.first(where: { option in
            if case .preset = option.kind { return true }
            return false
        }), case let .preset(_, color) = fallback.kind {
            return color
        }
        return .black
    }
    
    private func selectPaletteColor(_ color: UIColor) {
        selectedPickerColor = color
    }
    
    private func exportSignatureImage(backgroundColor: UIColor? = nil) -> UIImage? {
        root.signatureImage(backgroundColor: backgroundColor)
    }
}

extension CreateSiganatureViewController: UIColorPickerViewControllerDelegate {
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        selectPaletteColor(viewController.selectedColor)
    }
}

extension CreateSiganatureView.Model {
    static let def = Self(
        topTitle: TextForSignatureScene.createSignature,
        secondaryTitle: TextForSignatureScene.writeYour,
        width: .init(
            minValue: 1,
            maxValue: 20,
            currentValue: 5
        ),
        colors: [
            .init(
                kind: .preset(id: "1", color: .black),
                isSelected: true
            ),
            .init(
                kind: .preset(id: "2", color: .systemRed),
                isSelected: false
            ),
            .init(
                kind: .preset(id: "3", color: .systemBlue),
                isSelected: false
            ),
            .init(
                kind: .palette,
                isSelected: false
            )
        ],
        selectedPickerColor: nil,
        isSaveEnabled: false
    )
    
    var selectedPresetColorId: String? {
        for option in colors where option.isSelected {
            if case let .preset(id, _) = option.kind {
                return id
            }
        }
        return nil
    }
}
