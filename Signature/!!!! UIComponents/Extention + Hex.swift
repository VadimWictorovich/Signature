//
//  Extention + Hex.swift
//  Signature
//
//  Created by Вадим Игнатенко on 8.10.25.
//

import UIKit

extension UIColor {
    var hexString: String {
        guard let components = cgColor.components else { return "#000000FF" }
        let r, g, b, a: CGFloat
        
        if components.count >= 3 {
            r = components[0]
            g = components[1]
            b = components[2]
            a = components.count >= 4 ? components[3] : 1
        } else {
            // grayscale color
            r = components[0]
            g = components[0]
            b = components[0]
            a = components.count == 2 ? components[1] : 1
        }
        
        return String(format: "#%02X%02X%02X%02X",
                      Int(r * 255),
                      Int(g * 255),
                      Int(b * 255),
                      Int(a * 255))
    }

    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var rgba: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgba) else { return nil }
        let r, g, b, a: CGFloat
        if hexSanitized.count == 8 {
            r = CGFloat((rgba >> 24) & 0xFF) / 255
            g = CGFloat((rgba >> 16) & 0xFF) / 255
            b = CGFloat((rgba >> 8) & 0xFF) / 255
            a = CGFloat(rgba & 0xFF) / 255
        } else {
            r = CGFloat((rgba >> 16) & 0xFF) / 255
            g = CGFloat((rgba >> 8) & 0xFF) / 255
            b = CGFloat(rgba & 0xFF) / 255
            a = 1
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}

