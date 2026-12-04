//
//  SettingsViewModelTests.swift
//  MontaPDFTests
//

import Foundation
import SwiftData
import Testing
@testable import MontaPDF

@MainActor
struct SettingsViewModelTests {
    private let repository: SwiftDataDocumentRepository
    private let dossiers: SwiftDataDossierRepository

    init() throws {
        let container = try makeInMemoryContainer()
        repository = SwiftDataDocumentRepository(container: container)
        dossiers = SwiftDataDossierRepository(container: container)
    }

    private func makeViewModel(iCloud: Bool = true) -> SettingsViewModel {
        SettingsViewModel(
            repository: repository,
            dossiers: dossiers,
            cloudStatus: FakeCloudStatus(isICloudAvailable: iCloud)
        )
    }

    @Test func showsUsage() throws {
        try repository.create(NewDocument(pdfData: Data(count: 100), pageCount: 1))
        try repository.create(NewDocument(pdfData: Data(count: 50), pageCount: 1, originalData: Data(count: 25)))
        let viewModel = makeViewModel()

        viewModel.load()

        #expect(viewModel.documentCount == 2)
        #expect(viewModel.storageBytes == 175)
        #expect(viewModel.appVersion.isEmpty == false)
    }

    @Test func tellsWhenICloudIsOff() {
        #expect(makeViewModel(iCloud: true).isICloudAvailable)
        #expect(makeViewModel(iCloud: false).isICloudAvailable == false)
    }

    @Test func deleteNeedsTheConfirmationWord() throws {
        try repository.create(NewDocument(pdfData: nil, pageCount: 1))
        let viewModel = makeViewModel()
        viewModel.startDeleteAllData()

        viewModel.deleteConfirmationText = "nope"
        #expect(viewModel.canDeleteAllData == false)
        viewModel.confirmDeleteAllData()

        #expect(try repository.fetchAll().count == 1)
    }

    @Test func deleteAllDataRemovesPacketsAndDocuments() throws {
        let document = try repository.create(NewDocument(pdfData: Data(count: 10), pageCount: 1))
        let rental = try #require(DossierTemplates.template(id: .rental, localization: "pt-BR"))
        let dossier = try dossiers.create(from: rental, name: "Apto", coverName: "Ana")
        try dossiers.attach(document, to: try #require(dossier.sortedItems.first))
        let viewModel = makeViewModel()
        viewModel.load()
        viewModel.startDeleteAllData()

        viewModel.deleteConfirmationText = viewModel.deleteConfirmationWord.lowercased()
        #expect(viewModel.canDeleteAllData)
        viewModel.confirmDeleteAllData()

        #expect(try repository.fetchAll().isEmpty)
        #expect(try dossiers.fetchAll().isEmpty)
        #expect(viewModel.documentCount == 0)
        #expect(viewModel.errorMessage == nil)
    }
}
