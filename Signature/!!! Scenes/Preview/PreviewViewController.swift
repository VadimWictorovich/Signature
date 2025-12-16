//
//  PreviewViewController.swift
//  Signature
//
//  Created by Вадим Игнатенко on 23.09.25.
//

import UIKit

final class PreviewViewController: BaseViewController {
    
    private let root = PreviewView()
    
    var viewModel: PreviewView.Model? {
        didSet {
            guard let viewModel else { return }
            root.viewModel = viewModel
            
            if viewModel.images != [] {
                seletedImage = viewModel.images.count - 1
            }
        }
    }
    
    var mode: Mode = .latestFiles {
        didSet {
            root.mode = mode
        }
    }
    
    var seletedImage: Int? {
        didSet {
            guard let seletedImage else { return }
            currentPageIndex = seletedImage
            root.selectedImage = seletedImage
            updateOverlayVisibility()
        }
    }
    
    private var fileName: String?
    
    var showCustomMenu: Bool = false {
        didSet {
            root.showCustomMenu = showCustomMenu
        }
    }
    
    var oldDocumentUUID: UUID?
    
    private var overlayViews: [OverlayImageView] = []
    private var currentPageIndex: Int = 0
    
    override func loadView() {
        view = root
        
        root.actionHandler = { [weak self] action in
            guard let self else { return }
            
            switch action {
            case .back:
                self.navigationController?.popViewController(animated: true)
            case .rightAction:
                self.showCustomMenu.toggle()
            }
        }
        
        root.actionHandlerChild = { [weak self] action in
            guard let self else { return }
            
            switch action {
            case .selectedImage(let index):
                self.seletedImage = index
            case .setStamp:
                self.setStamp()
            case .setSignature:
                self.setSignature()
            case .setInitials:
                self.setInitials()
            case .plus:
                self.showModalMenu()
            case .save:
                if oldDocumentUUID != nil {
                    self.editDocument()
                }
                else {
                    self.showAlertName()
                }
            case .cancel:
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let tabBar = tabBarController as? MainTabBarController {
            tabBar.setTabBarHidden(true, animated: true)  // скрыть
        }
    }
    
    private func showModalMenu() {
        
        let vc = ModalMenuViewController()
        
        vc.preview = self
        
        vc.viewModel =
            .init(
                textTitle: nil,
                items: [
                    .init(
                        icon: UIImage(systemName: "document.viewfinder"),
                        title: TextForModalMenuScene.scanDocument,
                        action: .scan
                    ),
                    .init(
                        icon: UIImage(systemName: "folder"),
                        title: TextForModalMenuScene.selectFromFiles,
                        action: .files
                    ),
                    .init(
                        icon: UIImage(systemName: "photo"),
                        title: TextForModalMenuScene.gallery,
                        action: .galery
                    )
                ]
            )
        
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true // сверху "ручка"
            sheet.preferredCornerRadius = 24   // скругления
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        self.present(vc, animated: true)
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
                
                self.fileName = key
                
                switch mode {
                case .latestFiles:
                    do { try self.savePDFDocument() } catch {}
                case .stamp:
                    self.saveStamp()
                case .signature:
                    self.saveSignature()
                case .initials:
                    break
                }
                
            }
        }))
        self.present(alert, animated: true)
    }
    
    private func savePDFDocument() throws {
        guard let images = composeImagesForSaving(), images.isEmpty == false, let name = self.fileName else {
            print("🚨 [PreviewViewController] в savePDFDocument не прошел guard")
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            return
        }

        let pdfData = PDFService.makePDF(from: images)

        // 2. Определяем путь для сохранения
        let fileName = UUID().uuidString + ".pdf"
        let fileURL = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(fileName)

        // 3. Сохраняем файл на диск
        try pdfData.write(to: fileURL)

        // 4. Получаем мета-инфу
        let pageCount = PDFService.numberOfPages(in: pdfData)
        let fileSize = Int64(pdfData.count)

        // 5. Форматируем дату в строку
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        let dateString = formatter.string(from: Date())

        // 6. Сохраняем метаданные в CoreData
        let document = CoreDataService.shared.createScannedDocument()
        document.id = UUID()
        document.title = name + ".pdf"
        document.createdAt = dateString
        document.pageCount = Int32(pageCount)
        document.fileSize = fileSize
        document.filePath = fileURL.lastPathComponent
        
        CoreDataService.shared.saveData()
        UserDefaultsService.shared.diagnosticsLimit += 1
        self.navigationController?.popViewController(animated: true)
        
        // Удалить
        let bytes = Int64(pdfData.count)
        print("RAW:", bytes,
              "UI:", PDFService.prettySize(bytes),
              "SYS:", ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file))

        let attrs = try FileManager.default.attributesOfItem(atPath: fileURL.path)
        let diskBytes = (attrs[.size] as? NSNumber)?.int64Value ?? 0
        print("ON DISK:", diskBytes,
              "→", ByteCountFormatter.string(fromByteCount: diskBytes, countStyle: .file))
    }
    
    private func editDocument() {
        
        guard let oldDocumentUUID,
              let images = composeImagesForSaving(),
              images.isEmpty == false,
              let oldDoc = CoreDataService.shared.fetchDocument(id: oldDocumentUUID)
        else {
            print("🚨 [PreviewViewController] в editDocument не прошёл guard")
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            return
        }

          // 1. Удаляем старый PDF-файл
          if let path = oldDoc.filePath {
              let fileURL = FileManager.default
                  .urls(for: .documentDirectory, in: .userDomainMask)[0]
                  .appendingPathComponent(path)
              try? FileManager.default.removeItem(at: fileURL)
          }

          // 2. Создаём новый PDF с обновлёнными изображениями
          let pdfData = PDFService.makePDF(from: images)
          let newFileName = UUID().uuidString + ".pdf"
          let newFileURL = FileManager.default
              .urls(for: .documentDirectory, in: .userDomainMask)[0]
              .appendingPathComponent(newFileName)
          try? pdfData.write(to: newFileURL)

          // 3. Обновляем метаинформацию
          let pageCount = PDFService.numberOfPages(in: pdfData)
          let fileSize = Int64(pdfData.count)

          // 4. Перезаписываем CoreData-запись
          oldDoc.title = (self.fileName ?? "Document") + ".pdf"
          oldDoc.pageCount = Int32(pageCount)
          oldDoc.fileSize = fileSize
          oldDoc.filePath = newFileURL.lastPathComponent
        
          CoreDataService.shared.saveData()
          print("✏️ Документ успешно обновлён")
          navigationController?.popViewController(animated: true)
    }
    
    
    private func saveSignature() {
        guard let images = composeImagesForSaving(), let saveImage = images.first else { return }
        
        let dataImage = saveImage.pngData()
        let newSignature = CoreDataService.shared.createSignature()
        newSignature.uuid = UUID()
        newSignature.name = fileName
        newSignature.date = createDateString()
        newSignature.signatureImage = dataImage
        CoreDataService.shared.saveData()
        print("💾 Данные успешно сохранены в CoreData")
        UserDefaultsService.shared.diagnosticsLimit += 1
        self.navigationController?.popViewController(animated: true)
    }
    
    private func saveStamp() {
        guard let images = composeImagesForSaving(), let saveImage = images.first else { return }
        
        let dataImage = saveImage.pngData()
        let newStamp = CoreDataService.shared.createStamp()
        newStamp.uuid = UUID()
        newStamp.name = fileName
        newStamp.date = createDateString()
        newStamp.stampImage = dataImage
        CoreDataService.shared.saveData()
        print("💾 Данные успешно сохранены в CoreData")
        UserDefaultsService.shared.diagnosticsLimit += 1
        self.navigationController?.popViewController(animated: true)
    }
    
    private func setStamp() {
        let vc = SignatureViewController()
        
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchStamps()
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let modelArray: [SignatureView.SignatureItem] = array.compactMap { dataModel in
                    
                    var image: UIImage {
                        if let data = dataModel.stampImage, let img = UIImage(data: data) {
                            return img
                        }
                        return UIImage(systemName: "signature")!
                    }
                    return .init(
                        id: dataModel.uuid ?? UUID(),
                        title: dataModel.name ?? "No value",
                        date: "",
                        image: image
                    )
                }
                vc.isList = true
                vc.topTitle = "stamp".localized
                vc.content = modelArray
                self.present(vc, animated: true)
            }
        }
    }
    
    private func setSignature() {
        let vc = SignatureViewController()
        
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchSugnatures()
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let modelArray: [SignatureView.SignatureItem] = array.compactMap { dataModel in
                    
                    var image: UIImage {
                        if let data = dataModel.signatureImage, let img = UIImage(data: data) {
                            return img
                        }
                        return UIImage(systemName: "signature")!
                    }
                    return .init(
                        id: dataModel.uuid ?? UUID(),
                        title: dataModel.name ?? "No value",
                        date: "",
                        image: image
                    )
                }
                vc.isList = true
                vc.topTitle = "signature".localized
                vc.content = modelArray
                self.present(vc, animated: true)
            }
        }
    }
    
    private func setInitials() {
        let vc = SignatureViewController()
        
        DispatchQueue.global(qos: .background).async {
            let array = CoreDataService.shared.fetchInitialsSet()
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                let modelArray: [SignatureView.SignatureItem] = array.compactMap { dataModel in
                    
                    var image: UIImage {
                        if let data = dataModel.initialsImage, let img = UIImage(data: data) {
                            return img
                        }
                        return UIImage(systemName: "signature")!
                    }
                    return .init(
                        id: dataModel.id ?? UUID(),
                        title: dataModel.name ?? "No value",
                        date: "",
                        image: image
                    )
                }
                vc.isList = true
                vc.topTitle = "initials".localized
                vc.content = modelArray
                self.present(vc, animated: true)
            }
        }
    }
    
    func addOverlayCentered(_ image: UIImage) {
        root.previewImage.layoutIfNeeded()
        
        let overlay = OverlayImageView(image: image)
        overlay.pageIndex = currentPageIndex
        overlay.boundaryProvider = { [weak self, weak overlay] in
            guard let self else { return .zero }
            let page = overlay?.pageIndex ?? self.currentPageIndex
            let rect = self.boundaryRect(for: page)
            return rect == .zero ? self.root.previewImage.bounds : rect
        }
        
        let targetFrame = boundaryRect(for: currentPageIndex)
        let container = targetFrame == .zero ? root.previewImage.bounds : targetFrame
        if container.width <= 0 || container.height <= 0 {
            root.previewImage.addSubview(overlay)
            overlay.configureInitialFrame(
                size: .init(width: 120, height: 120),
                center: CGPoint(x: root.previewImage.bounds.midX, y: root.previewImage.bounds.midY)
            )
            root.previewImage.bringSubviewToFront(overlay)
            overlayViews.append(overlay)
            updateOverlayVisibility()
            return
        }
        let aspectRatio = image.size.width == 0 ? 1 : image.size.height / image.size.width
        let rawBaseWidth = min(container.width, container.height) * 0.5
        let baseWidth = max(40, min(rawBaseWidth, container.width * 0.9))
        var width = baseWidth
        var height = baseWidth * aspectRatio
        if height > container.height * 0.9 && aspectRatio != 0 {
            height = container.height * 0.9
            width = height / aspectRatio
        }
        
        overlay.configureInitialFrame(
            size: .init(width: width, height: height),
            center: CGPoint(x: container.midX, y: container.midY)
        )
        
        root.previewImage.addSubview(overlay)
        root.previewImage.bringSubviewToFront(overlay)
        overlayViews.append(overlay)
        updateOverlayVisibility()
    }

    private func updateOverlayVisibility() {
        for overlay in overlayViews {
            let isActive = overlay.pageIndex == currentPageIndex
            overlay.isHidden = !isActive
            overlay.isUserInteractionEnabled = isActive
            if isActive {
                root.previewImage.bringSubviewToFront(overlay)
            }
        }
    }
    
    private func composeImagesForSaving() -> [UIImage]? {
        guard let baseImages = viewModel?.images else { return nil }
        root.previewImage.layoutIfNeeded()
        let previewBounds = root.previewImage.bounds
        if previewBounds.width <= 0 || previewBounds.height <= 0 { return baseImages }
        var result = baseImages
        for index in result.indices {
            let overlaysForPage = overlayViews.filter { $0.pageIndex == index && $0.image != nil }
            guard overlaysForPage.isEmpty == false else { continue }
            if let composed = composedImage(base: result[index], overlays: overlaysForPage, pageIndex: index) {
                result[index] = composed
            }
        }
        return result
    }
    
    private func composedImage(base: UIImage, overlays: [OverlayImageView], pageIndex: Int) -> UIImage? {
        guard base.size.width > 0, base.size.height > 0 else { return base }
        let imageFrame = boundaryRect(for: pageIndex)
        if imageFrame.width <= 0 || imageFrame.height <= 0 { return base }
        let scaleX = base.size.width / imageFrame.width
        let scaleY = base.size.height / imageFrame.height
        let renderer = UIGraphicsImageRenderer(size: base.size)
        return renderer.image { ctx in
            ctx.cgContext.interpolationQuality = .high
            base.draw(in: CGRect(origin: .zero, size: base.size))
            for overlay in overlays {
                guard let overlayImage = overlay.image else { continue }
                let frame = overlay.frame
                var rect = CGRect(
                    x: (frame.minX - imageFrame.minX) * scaleX,
                    y: (frame.minY - imageFrame.minY) * scaleY,
                    width: frame.width * scaleX,
                    height: frame.height * scaleY
                )
                if rect.maxX <= 0 || rect.maxY <= 0 || rect.minX >= base.size.width || rect.minY >= base.size.height {
                    continue
                }
                rect.origin.x = max(rect.origin.x, 0)
                rect.origin.y = max(rect.origin.y, 0)
                if rect.maxX > base.size.width { rect.size.width = base.size.width - rect.origin.x }
                if rect.maxY > base.size.height { rect.size.height = base.size.height - rect.origin.y }
                overlayImage.draw(in: rect)
            }
        }
    }
    
    private func aspectFitRect(for imageSize: CGSize, in bounds: CGRect) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0, bounds.width > 0, bounds.height > 0 else { return .zero }
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let width = imageSize.width * scale
        let height = imageSize.height * scale
        let originX = bounds.midX - width / 2
        let originY = bounds.midY - height / 2
        return CGRect(x: originX, y: originY, width: width, height: height)
    }

    private func boundaryRect(for pageIndex: Int) -> CGRect {
        guard let images = viewModel?.images, pageIndex >= 0, pageIndex < images.count else {
            return root.previewImage.bounds
        }
        let rect = aspectFitRect(for: images[pageIndex].size, in: root.previewImage.bounds)
        return rect == .zero ? root.previewImage.bounds : rect
    }
}

// MARK: - OverlayImageView
private final class OverlayImageView: UIImageView, UIGestureRecognizerDelegate {
    
    var boundaryProvider: (() -> CGRect)?
    var pageIndex: Int = 0
    
    private var currentScale: CGFloat = 1
    private let minScale: CGFloat = 0.3
    private let maxScale: CGFloat = 3.0
    
    override init(image: UIImage?) {
        super.init(image: image)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        translatesAutoresizingMaskIntoConstraints = true
        isUserInteractionEnabled = true
        isMultipleTouchEnabled = true
        contentMode = .scaleAspectFit
        
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.delegate = self
        addGestureRecognizer(pan)
        
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        pinch.delegate = self
        addGestureRecognizer(pinch)
    }
    
    func configureInitialFrame(size: CGSize, center: CGPoint) {
        bounds = CGRect(origin: .zero, size: size)
        self.center = center
        clampPositionWithinBounds()
    }
    
    @objc
    private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard let superview = superview else { return }
        if recognizer.state == .began {
            superview.bringSubviewToFront(self)
        }
        let translation = recognizer.translation(in: superview)
        center = CGPoint(x: center.x + translation.x, y: center.y + translation.y)
        recognizer.setTranslation(.zero, in: superview)
        clampPositionWithinBounds()
    }
    
    @objc
    private func handlePinch(_ recognizer: UIPinchGestureRecognizer) {
        guard recognizer.view !== nil else { return }
        if recognizer.state == .began || recognizer.state == .changed {
            if recognizer.state == .began {
                superview?.bringSubviewToFront(self)
            }
            var newScale = currentScale * recognizer.scale
            newScale = min(max(newScale, minScale), maxScale)
            let scaleFactor = newScale / currentScale
            transform = transform.scaledBy(x: scaleFactor, y: scaleFactor)
            currentScale = newScale
            recognizer.scale = 1
            clampPositionWithinBounds()
        }
    }
    
    private func clampPositionWithinBounds() {
        guard let superview = superview else { return }
        let boundsRect = boundaryProvider?() ?? superview.bounds
        let frameWidth = frame.width
        let frameHeight = frame.height
        
        var minX = boundsRect.minX + frameWidth / 2
        var maxX = boundsRect.maxX - frameWidth / 2
        if minX > maxX {
            minX = boundsRect.midX
            maxX = boundsRect.midX
        }
        
        var minY = boundsRect.minY + frameHeight / 2
        var maxY = boundsRect.maxY - frameHeight / 2
        if minY > maxY {
            minY = boundsRect.midY
            maxY = boundsRect.midY
        }
        
        var newCenter = center
        newCenter.x = min(max(newCenter.x, minX), maxX)
        newCenter.y = min(max(newCenter.y, minY), maxY)
        center = newCenter
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        true
    }
}
