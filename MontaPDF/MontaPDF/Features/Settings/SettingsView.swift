//
//  SettingsView.swift
//  MontaPDF
//

import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Documents", value: viewModel.documentCount, format: .number)
                    LabeledContent("Space used") {
                        Text(viewModel.storageBytes, format: .byteCount(style: .file))
                    }
                } header: {
                    Text("iCloud")
                } footer: {
                    if !viewModel.isICloudAvailable {
                        Text("iCloud is off. Your documents will stay only on this iPhone until you turn on iCloud.")
                    }
                }

                Section {
                    Link(destination: AppLinks.privacyPolicy) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    Link(destination: AppLinks.termsOfUse) {
                        Label("Terms of Use", systemImage: "doc.plaintext")
                    }
                    Link(destination: AppLinks.support) {
                        Label("Support", systemImage: "envelope")
                    }
                    LabeledContent("Version", value: viewModel.appVersion)
                    LabeledContent("Developer") {
                        Text(verbatim: AppLinks.developerName)
                    }
                }

                Section {
                    Button("Delete All Data", role: .destructive) {
                        viewModel.startDeleteAllData()
                    }
                    .accessibilityIdentifier("deleteAllDataButton")
                } footer: {
                    Text("Deletes every packet and document from this iPhone and from your iCloud.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("settingsDoneButton")
                }
            }
            .alert("Delete all data?", isPresented: $viewModel.isConfirmingDelete) {
                TextField(viewModel.deleteConfirmationWord, text: $viewModel.deleteConfirmationText)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                Button("Delete All Data", role: .destructive) {
                    viewModel.confirmDeleteAllData()
                }
                .disabled(!viewModel.canDeleteAllData)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("All your packets and documents will be deleted from this iPhone and from iCloud. This can't be undone. Type \(viewModel.deleteConfirmationWord) to confirm.")
            }
            .alert(
                "Something went wrong",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.dismissError() } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .task {
                viewModel.load()
            }
        }
    }
}
