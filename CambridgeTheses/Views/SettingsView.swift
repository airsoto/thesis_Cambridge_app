
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var library: LibraryStore

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "books.vertical.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.burgundy)
                            .frame(width: 42, height: 42)
                            .background(
                                AppTheme.cream,
                                in: RoundedRectangle(cornerRadius: 12)
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Cambridge Theses")
                                .font(.headline)
                                .foregroundStyle(AppTheme.ink)

                            Text("Academic library for iPhone")
                                .font(.caption)
                                .foregroundStyle(AppTheme.muted)
                        }
                    }
                    .padding(.vertical, 5)
                }

                Section("Catalogue") {
                    if library.catalogManifest?.version == 1 {
                        Text("Preview catalogue")
                    }
                    LabeledContent(
                        "Available records",
                        value: "\(library.theses.count)"
                    )

                    LabeledContent(
                        "Catalogue version",
                        value: library.catalogManifest.map {
                            String($0.version)
                        } ?? "Unavailable"
                    )

                    Button {
                        Task {
                            await library.refreshCatalog()
                        }
                    } label: {
                        HStack {
                            Label(
                                "Refresh catalogue",
                                systemImage: "arrow.clockwise"
                            )

                            Spacer()

                            if library.isRefreshing {
                                ProgressView()
                            }
                        }
                        .foregroundStyle(AppTheme.burgundy)
                    }
                    .disabled(library.isRefreshing)
                }

                Section("App") {
                    LabeledContent("Version", value: appVersion)
                    LabeledContent("Platform", value: "iPhone")
                    LabeledContent("Reader", value: "PDFKit")

                    LabeledContent("Developed by") {
                        if let url = URL(
                            string: "https://airsoto.github.io/vet/"
                        ) {
                            Link(destination: url) {
                                HStack(spacing: 5) {
                                    Text("Ángel Soto")

                                    Image(systemName: "arrow.up.right")
                                        .font(.caption)
                                }
                                .foregroundStyle(AppTheme.burgundy)
                            }
                        } else {
                            Text("Ángel Soto")
                        }
                    }
                }

                Section {
                    Text("Notes, bookmarks, favourites and reading progress are stored on this device.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.muted)

                    Text("Downloaded documents are stored on this device for offline reading.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.muted)

                    Text("When you choose to translate an excerpt, it is sent to Google Translate and displayed inside the app.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.muted)
                } header: {
                    Text("Privacy and storage")
                }

                Section("Rights and copyright") {
                    Text("Copyright and reuse terms vary by thesis. See the original Apollo record for the rights and licence.")

                    Text("Cambridge Theses is an independent app developed by Ángel Soto. Records and PDF links are sourced from Apollo, the University of Cambridge repository.")

                    Text("This app is not affiliated with or endorsed by the University of Cambridge.")
                }
                .font(.footnote)
                .foregroundStyle(AppTheme.muted)

                if let error = library.lastError {
                    Section("Status") {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.cream)
            .navigationTitle("Settings")
        }
    }
}
