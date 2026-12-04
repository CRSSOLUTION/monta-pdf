//
//  AppLinks.swift
//  MontaPDF
//

import Foundation

nonisolated enum AppLinks {
    static let privacyPolicy = URL(string: "https://crssolution.github.io/monta-pdf/privacy.html")!
    static let termsOfUse = URL(string: "https://crssolution.github.io/monta-pdf/terms.html")!
    /// Shown in Settings.
    static let developerName = "Carlos Ribeiro · CrSolutions"
    static let supportEmail = "crls_ribeiro@icloud.com"
    static let support = URL(string: "mailto:\(supportEmail)")!
}
