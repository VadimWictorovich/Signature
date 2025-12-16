//
//  CreateInitialsViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 8.10.25.
//

import UIKit

final class CreateInitialsViewController: BaseViewController {
    
    private let root = CreateInitialsView()
    
    private var saveName: String?
    private var uuid: UUID?
    
    private var typedText: String? {
        didSet {
            guard let typedText, let viewModel else { return }
            var newViewModel = viewModel
            newViewModel.initials = typedText
            newViewModel.isSaveEnabled = !typedText.isEmpty
            self.viewModel = newViewModel
        }
    }
    
    private var selectedFont: String = "1" {
        didSet {
            guard let viewModel else { return }
            var newViewModel = viewModel

            for i in newViewModel.fontOptions.indices {
                newViewModel.fontOptions[i].isSelected = newViewModel.fontOptions[i].id == selectedFont
            }
            if let typedText {
                newViewModel.initials = typedText
            }
            self.viewModel = newViewModel
        }
    }
    
    private var selectedSize: Float = 17 {
        didSet {
            guard let viewModel else { return }
            var newViewModel = viewModel
            newViewModel.fontSize.currentValue = selectedSize
            if let typedText {
                newViewModel.initials = typedText
            }
            self.viewModel = newViewModel
        }
    }
    
    private var selectedColor: String = "2" {
        didSet {
            guard let viewModel else { return }
            var newViewModel = viewModel
            
            for i in newViewModel.colors.indices {
                switch newViewModel.colors[i].kind {
                    
                case .preset(id: let id, color: _):
                    newViewModel.colors[i].isSelected = id == selectedColor
                case .palette:
                    newViewModel.colors[i].isSelected = false
                }
            }
            newViewModel.selectedPickerColor = nil
            if let typedText {
                newViewModel.initials = typedText
            }
            self.viewModel = newViewModel
            self.selectedPickerColor = nil
        }
    }
    
    var selectedPickerColor: UIColor? {
        didSet {
            guard let viewModel, let selectedPickerColor else { return }
            var newViewModel = viewModel
            newViewModel.selectedPickerColor = selectedPickerColor
            if let typedText {
                newViewModel.initials = typedText
            }
            self.viewModel = newViewModel
        }
    }
    
    var viewModel: CreateInitialsView.Model? {
        didSet {
            guard let viewModel else { return }
            root.viewModel = viewModel
        }
    }
    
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
            case .textChanged(let text):
                self.typedText = text
            case .fontSelected(let font):
                self.selectedFont = font
            case .fontSizeChanged(let size):
                self.selectedSize = size
            case .selectColor(let color):
                self.selectedColor = color
            case .openColorPicker:
                self.openColorPicker()
            case .save:
                self.showAlertName()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.hideKeyboardWhenTappedAround()
        self.viewModel = .def
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(true, animated: true)  // скрыть
        }
    }
    
    private func openColorPicker() {
        let picker = UIColorPickerViewController()
        picker.selectedColor = .green
        picker.delegate = self
        present(picker, animated: true)
    }
    
    private func showAlertName() {
        if uuid != nil  {
            saveInitials()
            return
        }
        let alert = UIAlertController(title: "File name", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Enter name"
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default, handler: { [weak self] _ in
            if let key = alert.textFields?.first?.text, !key.isEmpty {
                guard let self else { return }
                self.saveName = key
                self.saveInitials()
            
            }
        }))
        self.present(alert, animated: true)
    }
    
    private func saveInitials() {
        guard let typedText else { return }
        
        var saveColor: String
        if let selectedPickerColor {
            saveColor = selectedPickerColor.hexString
        }
        else {
            switch selectedColor {
            case "1":
                saveColor = UIColor.red.hexString
            case "2":
                saveColor = UIColor.blue.hexString
            case "3":
                saveColor = UIColor.black.hexString
            default:
                saveColor = UIColor.black.hexString
            }
        }
        
        var saveFont: String {
            if selectedFont == "1" {
                return "SF Pro"
            }
            else if selectedFont == "2" {
                return "Georgia"

            }
            else if selectedFont == "3" {
                return "ArialMT"

            }
            else if selectedFont == "4" {
                return "Optima-Regular"

            }
            return "SF Pro"
        }
        let saveSize = selectedSize
        let saveText = typedText
        
        let saveImage = createInitialsImage(
            text: saveText,
            fontName: saveFont,
            color: UIColor(hex: saveColor) ?? .black,
            size: saveSize
        )
        
        // редактируем существующий
        if let uuid, let initials = CoreDataService.shared.fetchInitial(id: uuid) {
            initials.initialsColor = saveColor
            initials.initialsFont = saveFont
            initials.initialsSize = saveSize
            initials.initialsText = saveText
            initials.initialsImage = saveImage.pngData()
        }
        // создаем новый
        else {
            let newInitials = CoreDataService.shared.createInitial()
            newInitials.id = UUID()
            newInitials.name = saveName
            newInitials.date = createDateString()
            newInitials.initialsColor = saveColor
            newInitials.initialsFont = saveFont
            newInitials.initialsSize = saveSize
            newInitials.initialsText = saveText
            newInitials.initialsImage = saveImage.pngData()
            
            UserDefaultsService.shared.diagnosticsLimit += 1
        }
        CoreDataService.shared.saveData()
        print("💾 Данные успешно сохранены в CoreData")
        self.navigationController?.popViewController(animated: true)
    }
    
    func createInitialsImage(
        text: String,
        fontName: String,
        color: UIColor,
        size: Float
        
    ) -> UIImage {
        let font = UIFont(name: fontName, size: CGFloat(size)) ?? .systemFont(ofSize: CGFloat(size))
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        let textSize = text.size(withAttributes: attributes)
        let imageSize = CGSize(width: textSize.width + 20, height: textSize.height + 20)
        
        let renderer = UIGraphicsImageRenderer(size: imageSize)
        return renderer.image { _ in
            UIColor.clear.setFill()
            UIRectFill(CGRect(origin: .zero, size: imageSize))
            
            let rect = CGRect(
                x: (imageSize.width - textSize.width) / 2,
                y: (imageSize.height - textSize.height) / 2,
                width: textSize.width,
                height: textSize.height
            )
            text.draw(in: rect, withAttributes: attributes)
        }
    }
}

extension CreateInitialsViewController: UIColorPickerViewControllerDelegate {
    
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        let color = viewController.selectedColor
        self.selectedPickerColor = color
    }
}

extension CreateInitialsView.Model {
    static let def = Self(
        topTitle: TextForCreateInitialsScene.createInitials,
        initials: "",
        placeholder: "",
        fontOptions: [
            .init(
                id: "1",
                title: "SF Pro",
                isSelected: true
            ),
            .init(
                id: "2",
                title: "Georgia",
                isSelected: false
            ),
            .init(
                id: "3",
                title: "Arial",
                isSelected: false
            ),
            .init(
                id: "4",
                title: "Optima",
                isSelected: false
            )
        ],
        fontSize:
                .init(
                    minValue: 1,
                    maxValue: 40,
                    currentValue: 20
                ),
        colors: [
            .init(
                kind: .preset(id: "1", color: .red),
                isSelected: false
            ),
            .init(
                kind: .preset(id: "2", color: .blue),
                isSelected: true
            ),
            .init(
                kind: .preset(id: "3", color: .black),
                isSelected: false
            ),
            .init(
                kind: .palette,
                isSelected: false
            )
        ],
        isSaveEnabled: false
    )
}
