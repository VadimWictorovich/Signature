//
//  Enums.swift
//  Signature
//
//  Created by Вадим Игнатенко on 22.09.25.
//

import Foundation

enum TextForLatestFilesScene {
    
    static let latestFiles = "latest_files".localized
    static let addNew = "add_new".localized
    static let tabToAddFile = "tab_to_add_file".localized
    static let chooseOption = "choose_option".localized
}

enum TextForModalMenuScene {
    static let scanDocument = "scan_document".localized
    static let selectFromFiles = "select_from_files".localized
    static let gallery = "gallery".localized
    static let createSignature = "create_signature".localized
    static let save = "save".localized
    static let cancel = "cancel".localized
}

enum TextForPreview {
    static let addFile = "add_file".localized
    static let preview = "preview".localized
}

enum TextForStampScene {
    static let stamp = "stamp".localized
}

enum TextForSignatureScene {
    static let signature = "signature".localized
    static let createSignature = "create_signature".localized
    static let writeYour = "write_your".localized
}

enum TextForHomeScene {
    static let seeAll = "see_all".localized
    static let quickAction = "quick_action".localized
    static let initials = "initials".localized
    static let compress = "compress".localized
    
    enum TextForQuickActions {
        static let stampSubtitle = "stamp_subtitle".localized
        static let signatureSubtitle = "signature_subtitle".localized
        static let initialsSubtitle = "initials_subtitle".localized
        static let ocrSubtitle = "ocr_subtitle".localized
        static let compressSubtitle = "compress_subtitle".localized
    }
}

enum TextForCreateInitialsScene {
    static let createInitials = "create_initials".localized
}

enum TextForSettingsScene {
    static let privacy = "settings_privacy".localized
    static let terms = "settings_terms".localized
    static let rate = "settings_rate".localized
    static let support = "settings_support".localized
}

enum TextForOnboardingScene {
    static let signDocuments = "sign_documents".localized
    static let signDocumentsSubtitle = "sign_documents_subtitle".localized
    
    static let usersChoice = "users_choice".localized
    static let usersChoiceSubtitle = "users_choice_subtitle".localized
    
    static let scanAndSign = "scan_and_sign".localized
    static let scanAndSignSubtitle = "scan_and_sign_subtitle".localized
    
    static let `continue` = "continue".localized
    static let termsOfUse = "terms_of_use".localized
    static let privacyPolicy = "privacy_policy".localized
    static let restore = "restore".localized
}
