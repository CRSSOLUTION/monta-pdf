//
//  ContentView.swift
//  MontaPDF
//
//  Created by Carlos Ribeiro on 10/31/26.
//

import SwiftUI

/// The Packets and Documents tabs. No sign-in: documents are kept in the
/// user's own iCloud, so nothing in the app needs an account.
struct ContentView: View {
    let container: AppContainer
    @State private var dossiers: DossiersFeature
    @State private var documents: DocumentsFeature
    @State private var isSettingsPresented = false
    @State private var selectedTab: AppTab = .dossiers

    init(container: AppContainer) {
        self.container = container
        _dossiers = State(initialValue: container.makeDossiersFeature())
        _documents = State(initialValue: container.makeDocumentsFeature())
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DossierListView(
                viewModel: dossiers.list,
                makeDetail: dossiers.makeDetail,
                makeViewer: dossiers.makeViewer,
                makeAssemble: dossiers.makeAssemble
            ) {
                isSettingsPresented = true
            }
            .tabItem { Label("Packets", systemImage: "folder") }
            .tag(AppTab.dossiers)

            DocumentListView(
                viewModel: documents.list,
                scanner: documents.scanner,
                importer: documents.importer,
                makeViewer: documents.makeViewer
            )
            .tabItem { Label("Documents", systemImage: "doc.text") }
            .tag(AppTab.documents)
        }
        .sheet(isPresented: $isSettingsPresented, onDismiss: reloadAfterSettings) {
            SettingsView(viewModel: container.makeSettingsViewModel())
        }
    }

    private func reloadAfterSettings() {
        dossiers.list.load()
        documents.list.load()
    }
}

#Preview {
    if let container = try? AppContainer(inMemory: true) {
        ContentView(container: container)
    } else {
        StorageErrorView {}
    }
}
