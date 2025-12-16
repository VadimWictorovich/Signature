//
//  ModalMenuViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 23.09.25.
//

import UIKit
import PhotosUI
import UniformTypeIdentifiers
import VisionKit
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins

enum Mode {
    case latestFiles
    case stamp
    case signature
    case initials
}

class ModalMenuViewController: UIViewController {
    
    private let root = ModalMenuView()
    var mode: Mode = .latestFiles
    
    var scannedDocuments: [UIImage] = [] {
        didSet {
            guard scannedDocuments != [] else { return }
            showPreview()
        }
    }
    
    weak var preview: PreviewViewController?
    
    var viewModel: ModalMenuView.Model? {
        didSet {
            guard let viewModel else { return }
            root.viewModel = viewModel
        }
    }
    
    var deleteHandler: () -> Void = {}
    
    override func loadView() {
        view = root
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            switch action {
            case .scan:
                self.openDocumentScanner()
            case .files:
                self.openFiles()
            case .galery:
                self.openGallery()
            case .create:
                self.showCreateSignature()
            case .deleteItem:
                self.deleteHandler()
                self.dismiss(animated: true)
            }
        }
    }
    
    deinit {
        print("🍀 [ModalMenuViewController] удален из памяти \n")
    }
    
    // MARK: ЭТОТ ПИКЕР НЕ ИСПОЛЬЗУЕТСЯ
    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.mediaTypes = ["public.image"]
        picker.delegate = self
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    private func openFiles() {
        let types: [UTType] = [.image]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.allowsMultipleSelection = false         // мультивыбор (лимит сам проверяй после)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    private func openGallery() {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    private func showPreview() {
        if preview == nil {
            let vc = PreviewViewController()
            preview = vc
            vc.mode = self.mode
            vc.viewModel =
                .init(
                    needToHideBackButton: false,
                    needToHideTitle: false,
                    needToHideRightButton: false,
                    setTextTitle: setupTopTitlePreview(),
                    setNameImgRightButton: nil,
                    images: scannedDocuments
                )

            if let tabbar = presentingViewController as? UITabBarController,
               let nav = tabbar.selectedViewController as? UINavigationController {
                
                self.dismiss(animated: true) {
                    nav.pushViewController(vc, animated: true)
                    
                }
            }
            else if let nav = presentingViewController as? UINavigationController {
                
                self.dismiss(animated: true) {
                    nav.pushViewController(vc, animated: true)
                
                }
            }
        }
        else if let preview  {
            if var newAray = preview.viewModel?.images {

                scannedDocuments.forEach { newAray.append($0) }
                
                preview.viewModel =
                    .init(
                        needToHideBackButton: false,
                        needToHideTitle: false,
                        needToHideRightButton: false,
                        setTextTitle: preview.viewModel?.setTextTitle,
                        setNameImgRightButton: nil,
                        images: newAray
                    )
                dismiss(animated: true)
            }
        }
    }
    
    private func showCreateSignature() {
        
        if let tabbar = presentingViewController as? UITabBarController,
           let nav = tabbar.selectedViewController as? UINavigationController {
        
            self.dismiss(animated: true)
            let vc = CreateSiganatureViewController()
            nav.pushViewController(vc, animated: true)
        }
        else if let nav = presentingViewController as? UINavigationController {
            self.dismiss(animated: true)
            let vc = CreateSiganatureViewController()
            nav.pushViewController(vc, animated: true)
        }
    }
    
    private func setupTopTitlePreview() -> String {
        switch mode {
        case .latestFiles:
            return "latest_files".localized
        case .stamp:
            return "stamp".localized
        case .signature:
            return "signature".localized
        case .initials:
            return "initials".localized
        }
    }
}

// MARK: - ImagePicker Delegate (НЕ ИСПОЛЬЗУЕТСЯ)

extension ModalMenuViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        picker.dismiss(animated: true)
    }
}

// MARK: - DocumentPicker Delegate

extension ModalMenuViewController: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController,
                        didPickDocumentsAt urls: [URL]) {
        
        dismiss(animated: true)
        
        guard let url = urls.first else {
            print("❗️ [UIDocumentPicker] изображение не прошло urls.first")
            return
        }

        let needsSecurity = url.startAccessingSecurityScopedResource()
        defer {
            if needsSecurity {
                url.stopAccessingSecurityScopedResource()
            }
        }
        
        // получаем изображение
        if let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            switch mode {
            case .latestFiles:
                // 📌 прогон через Vision
                detectDocument(in: image)
            case .stamp, .signature:
                let cleanBgImage = cleanSignatureBackground(from: image)
                scannedDocuments.append(cleanBgImage ?? image)
            case .initials:
                break
            }
        }
        else {
            print("❗️ [UIDocumentPicker] изображение не прошлол парсинг")
        }
    }
    
    fileprivate func detectDocument(in image: UIImage) {
        guard let cgUp = cgImageUp(from: image) else { return }
        
        let request = VNDetectRectanglesRequest { [weak self] request, error in
            guard let self else { return }
            if let obs = (request.results as? [VNRectangleObservation])?.first,
               let cropped = self.crop(cgUp, scale: image.scale, observation: obs) {
                self.scannedDocuments.append(cropped)
                print("🍀 Отсканировано изображение")
            } else {
                self.scannedDocuments.append(UIImage(cgImage: cgUp, scale: image.scale, orientation: .up))
                print("❗️ Документ не найден — сохранили оригинал")
            }
        }
        
        // настройка чувствительности
        request.minimumAspectRatio = 0.1
        request.maximumAspectRatio = 2.0
        request.minimumConfidence = 0.4
        
        let handler = VNImageRequestHandler(cgImage: cgUp, orientation: .up, options: [:])
        try? handler.perform([request])
    }
    
    private func crop(_ cgImage: CGImage, scale: CGFloat, observation: VNRectangleObservation) -> UIImage? {
        let w = CGFloat(cgImage.width)
        let h = CGFloat(cgImage.height)

        // Vision нормализовано в [0,1], origin снизу-слева → инвертируем Y
        let tl = CGPoint(x: observation.topLeft.x * w,     y: (observation.topLeft.y) * h)
        let tr = CGPoint(x: observation.topRight.x * w,    y: (observation.topRight.y) * h)
        let bl = CGPoint(x: observation.bottomLeft.x * w,  y: (observation.bottomLeft.y) * h)
        let br = CGPoint(x: observation.bottomRight.x * w, y: (observation.bottomRight.y) * h)

        let ci = CIImage(cgImage: cgImage)

        // 1) Перспективная коррекция
        let persp = CIFilter.perspectiveCorrection()
        persp.inputImage = ci
        persp.topLeft = tl
        persp.topRight = tr
        persp.bottomLeft = bl
        persp.bottomRight = br
        guard let corrected = persp.outputImage else { return nil }

        // 2) «Скан»-фильтры: осветляем, убираем цвет, повышаем контраст
        let exposure = CIFilter.exposureAdjust()
        exposure.inputImage = corrected
        exposure.ev = 1.2          // ↑ увеличь, если тени заметны (например, 1.5)

        let noir = CIFilter.photoEffectNoir()
        noir.inputImage = exposure.outputImage

        let controls = CIFilter.colorControls()
        controls.inputImage = noir.outputImage
        controls.brightness = 0.25 // ↑ можно до 0.3–0.35
        controls.contrast = 1.4
        controls.saturation = 0.0

        guard let output = controls.outputImage else { return nil }

        // Рендер всегда как .up — без повторного применения старой ориентации
        let ctx = CIContext()
        guard let outCG = ctx.createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: outCG, scale: scale, orientation: .up)
    }
    
    private func cgImageUp(from image: UIImage) -> CGImage? {
        if image.imageOrientation == .up, let cg = image.cgImage { return cg }
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        image.draw(in: CGRect(origin: .zero, size: image.size))
        let normalized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return normalized?.cgImage
    }
}

// MARK: - PHPicker Delegate
extension ModalMenuViewController: PHPickerViewControllerDelegate {
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }
        
        provider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
            guard let self, let uiImage = image as? UIImage, error == nil else { return }
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                
                switch mode {
                case .latestFiles:
                    self.detectDocument(in: uiImage)
                case .stamp, .signature:
                    let cleanBgImage = cleanSignatureBackground(from: uiImage)
                    scannedDocuments.append(cleanBgImage ?? uiImage)
                case .initials:
                    break
                }
            }
        }
    }
}

// MARK: - VNDocumentCamera Delegate

extension ModalMenuViewController: VNDocumentCameraViewControllerDelegate {
    
    fileprivate func openDocumentScanner() {
        guard VNDocumentCameraViewController.isSupported else {
            print("❗️ [ModalMenuViewController] Сканер документов не поддерживается на этом устройстве \n")
            return
        }
        
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = self
        present(scanner, animated: true)
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController,
                                      didFinishWith scan: VNDocumentCameraScan) {
        controller.dismiss(animated: true)
        
        var array1: [UIImage] = []
        for pageIndex in 0..<scan.pageCount {
            let image = scan.imageOfPage(at: pageIndex)
            array1.append(image)
        }
        scannedDocuments = array1
        print("✅ [ModalMenuViewController] Отсканировано изображений: \(scannedDocuments.count)")
    }
    
    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        controller.dismiss(animated: true)
    }
    
    func documentCameraViewController(_ controller: VNDocumentCameraViewController,
                                      didFailWithError error: Error) {
        controller.dismiss(animated: true)
        print("Ошибка сканирования: \(error)")
    }
}

// метод для отбеления фона для подписей и штампа
extension ModalMenuViewController {
    
    fileprivate func cleanSignatureBackground(from image: UIImage) -> UIImage? {
        guard let cgUp = cgImageUp(from: image) else { return nil }
        let input = CIImage(cgImage: cgUp)

        // 1. Усиливаем контраст и тени, снижаем светлые участки
        let highlightsShadows = CIFilter(name: "CIHighlightShadowAdjust")
        highlightsShadows?.setValue(input, forKey: kCIInputImageKey)
        highlightsShadows?.setValue(1.0, forKey: "inputShadowAmount")   // максимум тёмные участки
        highlightsShadows?.setValue(0.0, forKey: "inputHighlightAmount") // минимум светлые участки
        
        // 2. Повышаем контраст и яркость
        let colorControls = CIFilter(name: "CIColorControls")
        colorControls?.setValue(highlightsShadows?.outputImage, forKey: kCIInputImageKey)
        colorControls?.setValue(0.5, forKey: kCIInputBrightnessKey)
        colorControls?.setValue(4.0, forKey: kCIInputContrastKey)
//        colorControls?.setValue(0.0, forKey: kCIInputSaturationKey) // убираем лишние цвета (можно закомментировать)
        
        // 3. Подчёркиваем границы, как «выдержка»
        let toneCurve = CIFilter(name: "CIToneCurve")
        toneCurve?.setValue(colorControls?.outputImage, forKey: kCIInputImageKey)
        toneCurve?.setValue(CIVector(x: 0.0, y: 0.0), forKey: "inputPoint0")
        toneCurve?.setValue(CIVector(x: 0.25, y: 0.1), forKey: "inputPoint1")
        toneCurve?.setValue(CIVector(x: 0.5, y: 0.9), forKey: "inputPoint2")
        toneCurve?.setValue(CIVector(x: 0.75, y: 1.0), forKey: "inputPoint3")
        toneCurve?.setValue(CIVector(x: 1.0, y: 1.0), forKey: "inputPoint4")
        
        // 4. Конвертируем обратно в UIImage
        guard let output = toneCurve?.outputImage else { return nil }
        let ctx = CIContext()
        guard let outCG = ctx.createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: outCG, scale: image.scale, orientation: .up) // фиксируем .up
    }
}
