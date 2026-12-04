//
//  AppContainer.swift
//  MontaPDF
//

import Foundation
import SwiftData

/// Builds the app dependencies (SwiftData container, repositories, ViewModels).
@MainActor
final class AppContainer {
    static let cloudKitContainerIdentifier = "iCloud.com.crlsribeiro.MontaPDF"

    let modelContainer: ModelContainer
    let documentRepository: DocumentRepository
    let dossierRepository: DossierRepository
    /// UI tests run on the simulator or on a real iPhone, where the camera can't be scanned.
    private let isUITesting: Bool

    /// Throws only when no store can be opened at all; the app then shows `StorageErrorView`.
    init(inMemory: Bool = false, isUITesting: Bool = false) throws {
        self.isUITesting = isUITesting
        modelContainer = try Self.makeModelContainer(inMemory: inMemory)
        documentRepository = SwiftDataDocumentRepository(container: modelContainer)
        dossierRepository = SwiftDataDossierRepository(container: modelContainer)
    }

    /// Opens the iCloud-synced store. If CloudKit can't be set up (for example,
    /// a schema problem), falls back to a store on this device so the app still works.
    private static func makeModelContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = AppSchema.schema
        if inMemory {
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
            return try ModelContainer(for: schema, configurations: [configuration])
        }
        do {
            let synced = ModelConfiguration(schema: schema, cloudKitDatabase: .private(cloudKitContainerIdentifier))
            return try ModelContainer(for: schema, configurations: [synced])
        } catch {
            let local = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            return try ModelContainer(for: schema, configurations: [local])
        }
    }

    /// The three ViewModels of the My Documents screen, already wired together:
    /// after a scan or an import is saved, the list reloads and shows the "saved" banner.
    func makeDocumentsFeature() -> DocumentsFeature {
        let list = DocumentListViewModel(
            repository: documentRepository,
            namer: DocumentNamer(),
            exporter: TemporaryFileExporter()
        )
        let scanner = makeScanner()
        let importer = makeImporter()
        scanner.onSaved = { [weak list] id in list?.documentAdded(id: id) }
        importer.onSaved = { [weak list] id in list?.documentAdded(id: id) }
        return DocumentsFeature(
            list: list,
            scanner: scanner,
            importer: importer,
            makeViewer: { [unowned self] id in self.makeDocumentViewerViewModel(for: id) }
        )
    }

    /// The Dossiers tab and the factories of the dossier checklist and the PDF viewer.
    /// Each checklist gets its own scanner and importer, so a saved document fills its item.
    func makeDossiersFeature() -> DossiersFeature {
        DossiersFeature(
            list: DossierListViewModel(repository: dossierRepository),
            makeDetail: { [unowned self] id in
                DossierDetailViewModel(
                    dossierID: id,
                    repository: self.dossierRepository,
                    documents: self.documentRepository,
                    scanner: self.makeScanner(),
                    importer: self.makeImporter()
                )
            },
            makeViewer: { [unowned self] id in self.makeDocumentViewerViewModel(for: id) },
            makeAssemble: { [unowned self] id in
                AssembleDossierViewModel(
                    dossierID: id,
                    repository: self.dossierRepository,
                    assembler: DossierPDFAssembler(),
                    exporter: TemporaryFileExporter()
                )
            }
        )
    }

    private func makeScanner() -> ScannerViewModel {
        ScannerViewModel(
            repository: documentRepository,
            pdfBuilder: ImagePDFBuilder(),
            scanEnhancer: DocumentScanEnhancer(),
            availability: SystemScannerAvailability(),
            samplePages: makeSamplePages()
        )
    }

    private func makeImporter() -> ImportViewModel {
        ImportViewModel(
            repository: documentRepository,
            pdfBuilder: ImagePDFBuilder(),
            converter: WebKitDocumentConverter()
        )
    }

    /// Fake pages for the Scan button in Debug builds on the simulator (no camera)
    /// and in UI tests, also on a real iPhone (XCUITest can't drive the camera).
    private func makeSamplePages() -> (() -> [PageImage])? {
        #if DEBUG
        #if targetEnvironment(simulator)
        let isSimulator = true
        #else
        let isSimulator = false
        #endif
        return isUITesting || isSimulator ? { SampleScan.pages() } : nil
        #else
        return nil
        #endif
    }

    func makeDocumentViewerViewModel(for id: UUID) -> DocumentViewerViewModel {
        DocumentViewerViewModel(
            documentID: id,
            repository: documentRepository,
            namer: DocumentNamer(),
            exporter: TemporaryFileExporter()
        )
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            repository: documentRepository,
            dossiers: dossierRepository,
            cloudStatus: SystemCloudStatus()
        )
    }
}
