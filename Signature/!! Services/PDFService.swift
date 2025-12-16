//
//  PDFService.swift
//  Signature
//
//  Created by Вадим Игнатенко on 2.10.25.
//

import UIKit
import PDFKit

final class PDFService {
    
    // Генерация в PDF
    static func makePDF(from images: [UIImage]) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        let bounds = CGRect(origin: .zero, size: images.first?.size ?? .zero)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds, format: format)
        
        return renderer.pdfData { ctx in
            for image in images {
                ctx.beginPage()
                image.draw(in: CGRect(origin: .zero, size: image.size))
            }
        }
    }
    
    // Получение количества страниц
    static func numberOfPages(in data: Data) -> Int {
        guard let pdfDoc = PDFDocument(data: data) else { return 0 }
        return pdfDoc.pageCount
    }
    
    // получение картинки первого листа
    static func getPreviewFromPDF(for doc: ScannedDocument, maxDimension: CGFloat = 320) -> UIImage? {
        guard let path = doc.filePath else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(path)

        guard let pdf = PDFDocument(url: url),
              let page = pdf.page(at: 0) else { return nil }

        let rect = page.bounds(for: PDFDisplayBox.mediaBox)
        let scale = min(maxDimension / max(rect.width, rect.height), 1)
        let size  = CGSize(width: rect.width * scale, height: rect.height * scale)

        return UIGraphicsImageRenderer(size: size).image { ctx in
            ctx.cgContext.setFillColor(UIColor.white.cgColor)
            ctx.cgContext.fill(CGRect(origin: .zero, size: size))
            ctx.cgContext.scaleBy(x: scale, y: scale)
            page.draw(with: PDFDisplayBox.mediaBox, to: ctx.cgContext)
        }
    }
    
    static func extractImages(from pdfURL: URL) -> [UIImage] {
        guard let pdf = CGPDFDocument(pdfURL as CFURL) else { return [] }
        var images: [UIImage] = []

        for i in 1...pdf.numberOfPages {
            guard let page = pdf.page(at: i) else { continue }

            let pageRect = page.getBoxRect(.mediaBox)
            let renderer = UIGraphicsImageRenderer(size: pageRect.size)
            let image = renderer.image { ctx in
                UIColor.white.setFill()
                ctx.fill(pageRect)
                ctx.cgContext.translateBy(x: 0.0, y: pageRect.size.height)
                ctx.cgContext.scaleBy(x: 1.0, y: -1.0)
                ctx.cgContext.drawPDFPage(page)
            }
            images.append(image)
        }
        return images
    }
}

extension PDFService {
    
    static func prettySize(_ bytes: Int64) -> String {
        let b = Double(bytes), kb = 1024.0, mb = kb*1024, gb = mb*1024
        
        switch b {
        case 0..<kb:   return "\(bytes) B"
        case kb..<mb:  return String(format: "%.1f KB", b/kb)
        case mb..<gb:  return String(format: "%.1f MB", b/mb)
        default:       return String(format: "%.1f GB", b/gb)
        }
    }
}
