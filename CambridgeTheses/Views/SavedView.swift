import SwiftUI

struct SavedView: View {
    @EnvironmentObject private var library: LibraryStore
    var downloads = false
    @State private var pendingRemoval: Thesis?

    var body: some View {
        let theses = downloads ? library.downloadedTheses : library.savedTheses
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 11) {
                    if theses.isEmpty {
                        ContentUnavailableView(
                            downloads ? "No downloads" : "Your personal library",
                            systemImage: downloads ? "arrow.down.to.line" : "star",
                            description: Text(downloads ? "Download a PDF from a thesis record to read it offline." : "Tap the star on a thesis to save it here.")
                        )
                    }
                    ForEach(theses) { thesis in
                        VStack(alignment: .trailing, spacing: 0) {
                            ThesisResultCard(thesis: thesis)
                            if downloads {
                                Button("Delete download", systemImage: "trash", role: .destructive) {
                                    pendingRemoval = thesis
                                }
                                .font(.footnote)
                                .padding(10)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(AppTheme.cream.ignoresSafeArea())
            .navigationTitle(downloads ? "Downloads" : "Library")
            .confirmationDialog("Delete the downloaded PDF?", isPresented: Binding(
                get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }
            ), titleVisibility: .visible, presenting: pendingRemoval) { thesis in
                Button("Delete download", role: .destructive) {
                    library.removeDownloadedPDF(for: thesis)
                    pendingRemoval = nil
                }
            }
        }
    }
}
