//
//  Extentions + Keyboard.swift
//  Signature
//
//  Created by Вадим Игнатенко on 8.10.25.
//

import UIKit

extension BaseViewController {
    // скрыть клавиатуру
    func hideKeyboardWhenTappedAround() {
        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension UITextField {
    func enableReturnKeyToDismissKeyboard() {
        returnKeyType = .search
        addTarget(self, action: #selector(dismissKeyboard), for: .editingDidEndOnExit)
    }
    
    @objc private func dismissKeyboard() {
        resignFirstResponder()
    }
}
