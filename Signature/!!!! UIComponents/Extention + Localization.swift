//
//  Extention + Localization.swift
//  AutoClicker
//
//  Created by Вадим Игнатенко on 15.09.25.
//

import Foundation

extension String {
    /// Возвращает локализованную строку для текущего языка
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    /// Позволяет подставлять параметры в локализованные строки
    func localizedFormat(_ args: CVarArg...) -> String {
        return String(format: self.localized, arguments: args)
    }
}
