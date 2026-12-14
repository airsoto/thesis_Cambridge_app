import SwiftUI

struct ThesisDetailView: View {
    let thesis: Thesis

    @EnvironmentObject private var library: LibraryStore
    @State private var noteText = ""
    @State private var isDownloading = false
    @State private var showDownloadError = false
    @State private var downloadError = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                titleBlock
                actionBlock
                metadataBlock

                if let abstract = thesis.abstract, !abstract.isEmpty {
                    VStack(alignment: .leading, spacing: 9) {
                        sectionTitle("Abstract")
                        Text(abstract)
                            .font(.body)
                            .foregroundStyle(AppTheme.ink)
                            .lineSpacing(4)
                        SpanishTranslationButton(text: abstract)
                    }
                }

                notesBlock
                citationBlock

                if let landingURL = thesis.landingURL {
                    Link(destination: landingURL) {
                        Label("View repository record", systemImage: "arrow.up.right.square")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.burgundy)
                    }
                    .padding(.top, 4)
                }
            }
            .padding(20)
        }
        .background(AppTheme.cream.ignoresSafeArea())
        .navigationTitle("Thesis")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    library.toggleSaved(thesis)
                } label: {
                    Image(systemName: library.isSaved(thesis) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel(library.isSaved(thesis) ? "Remove from favourites" : "Add to favourites")
            }
        }
        .onAppear {
            noteText = library.notes[thesis.id] ?? ""
        }
        .alert("Could not download the PDF", isPresented: $showDownloadError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(downloadError)
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if let year = thesis.year {
                    Text(String(year))
                }
                if thesis.hasPDF {
                    Label("PDF", systemImage: "doc.richtext")
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(AppTheme.burgundy)

            Text(thesis.title)
                .font(.system(size: 29, weight: .regular, design: .serif))
                .foregroundStyle(AppTheme.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text(thesis.authorsText)
                .font(.headline.weight(.regular))
                .foregroundStyle(AppTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var actionBlock: some View {
        if thesis.hasPDF {
            VStack(spacing: 10) {
                NavigationLink {
                    PDFReaderView(thesis: thesis)
                } label: {
                    let savedPage = library.progress[thesis.id]?.page
                    VStack(spacing: 4) {
                        Label(savedPage == nil ? "Read thesis" : "Continue reading", systemImage: "book.pages")
                            .font(.headline)
                        if let savedPage {
                            Text("Page \(savedPage)")
                                .font(.caption)
                        }
                    }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(AppTheme.burgundy, in: RoundedRectangle(cornerRadius: 14))
                }

                Button {
                    Task {
                        isDownloading = true
                        do {
                            _ = try await library.downloadPDF(for: thesis)
                        } catch {
                            downloadError = error.localizedDescription
                            showDownloadError = true
                        }
                        isDownloading = false
                    }
                } label: {
                    HStack(spacing: 8) {
                        if isDownloading {
                            ProgressView()
                                .tint(AppTheme.burgundy)
                        } else {
                            Image(systemName: library.isDownloaded(thesis) ? "checkmark.circle" : "arrow.down.circle")
                        }
                        Text(
                            isDownloading
                            ? "Downloading…"
                            : (library.isDownloaded(thesis) ? "Available offline" : "Download for offline reading")
                        )
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.burgundy)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.line, lineWidth: 1))
                }
                .disabled(isDownloading || library.isDownloaded(thesis))
            }
        } else {
            Text("A public PDF is unavailable for this thesis.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(15)
                .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private var metadataBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Academic details")

            metadataRow("Supervisor", value: thesis.directorsText)

            if let defenseDate = thesis.defenseDate, !defenseDate.isEmpty {
                metadataRow("Defence date", value: defenseDate)
            }

            if let pubDate = thesis.pubDate, !pubDate.isEmpty {
                metadataRow("Publication date", value: pubDate)
            }

            if !thesis.subjectsUCM.isEmpty {
                metadataRow("Subjects", value: thesis.subjectsUCM.joined(separator: ", "))
            }

            if !thesis.subjectsUNESCO.isEmpty {
                metadataRow("UNESCO subjects", value: thesis.subjectsUNESCO.joined(separator: ", "))
            }

            if let year = thesis.year {
                metadataRow("Year", value: String(year))
            }
        }
        .padding(16)
        .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 16))
    }

    private var notesBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("My notes")

            TextEditor(text: $noteText)
                .frame(minHeight: 120)
                .padding(8)
                .scrollContentBackground(.hidden)
                .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.line, lineWidth: 1))

            Button {
                library.saveNote(noteText, for: thesis)
            } label: {
                Label("Save note", systemImage: "square.and.arrow.down")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.burgundy)
            }
        }
    }

    private var citationBlock: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionTitle("Cite and share")
            ShareLink(item: thesis.apaCitation) {
                Label("Share APA citation", systemImage: "quote.closing")
            }
            ShareLink(item: thesis.bibTeXCitation) {
                Label("Share BibTeX", systemImage: "curlybraces")
            }
            if let url = thesis.citationLink {
                ShareLink(item: url) {
                    Label("Share link", systemImage: "square.and.arrow.up")
                }
            }
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(AppTheme.burgundy)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 16))
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 20, weight: .regular, design: .serif))
            .foregroundStyle(AppTheme.ink)
    }

    private func metadataRow(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(AppTheme.muted)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(AppTheme.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
