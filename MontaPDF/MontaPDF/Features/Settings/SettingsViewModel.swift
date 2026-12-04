//
//  SettingsViewModel.swift
//  MontaPDF
//

import Foundation
import Observation

/// Settings: iCloud usage, links, version and "Delete all data".
@Observable
@MainActor
final class SettingsViewModel {
    private(set) var documentCount = 0
    private(set) var storageBytes: Int64 = 0
    private(set) var errorMessage: String?

    var isConfirmingDelete = false
    var deleteConfirmationText = ""

    private let repository: DocumentRepository
    private let dossiers: DossierRepository
    private let cloudStatus: CloudStatusProviding
    private let bundle: Bundle

    init(
        repository: DocumentRepository,
        dossiers: DossierRepository,
        cloudStatus: CloudStatusProviding,
        bundle: Bundle = .main
    ) {
        self.repository = repository
        self.dossiers = dossiers
        self.cloudStatus = cloudStatus
        self.bundle = bundle
    }

    /// When iCloud is off, documents stay only on this iPhone.
    var isICloudAvailable: Bool { cloudStatus.isICloudAvailable }

    /// e.g. "1.0 (1)"
    var appVersion: String {
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(version) (\(build))"
    }

    /// The word the user must type to delete everything ("DELETE", "EXCLUIR", "ELIMINAR").
    var deleteConfirmationWord: String {
        String(localized: "DELETE", comment: "Word typed to confirm account deletion")
    }

    var canDeleteAllData: Bool {
        deleteConfirmationText.trimmingCharacters(in: .whitespaces).uppercased()
            == deleteConfirmationWord.uppercased()
    }

    func load() {
        do {
            let documents = try repository.fetchAll()
            documentCount = documents.count
            storageBytes = documents.reduce(0) { total, document in
                total + Int64(document.pdfData?.count ?? 0) + Int64(document.originalData?.count ?? 0)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func startDeleteAllData() {
        deleteConfirmationText = ""
        isConfirmingDelete = true
    }

    /// Deletes every packet and document, on this iPhone and in iCloud.
    func confirmDeleteAllData() {
        guard canDeleteAllData else { return }
        do {
            try dossiers.deleteAll()
            try repository.deleteAll()
            load()
        } catch {
            errorMessage = String(localized: "Couldn't delete your data. Please try again.")
        }
    }

    func dismissError() {
        errorMessage = nil
    }
}
