//
//  MontaPDFApp.swift
//  MontaPDF
//
//  Created by Carlos Ribeiro on 10/31/26.
//

import SwiftUI

@main
struct MontaPDFApp: App {
    @State private var startup: AppStartup

    init() {
        let options = LaunchOptions()
        _startup = State(initialValue: AppStartup {
            try AppContainer(
                inMemory: options.usesInMemoryStore,
                isUITesting: options.isUITesting
            )
        })
    }

    var body: some Scene {
        WindowGroup {
            if let container = startup.container {
                ContentView(container: container)
            } else {
                StorageErrorView(onRetry: startup.start)
            }
        }
    }
}
