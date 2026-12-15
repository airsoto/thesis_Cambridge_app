import WebKit
import SwiftUI

struct ReaderPageTranslationView: View {
    let page: Int
    let source: PDFReadingText
    @State private var text: String?

    var body: some View {
        Group {
            if let text {
                if text.isEmpty {
                    ContentUnavailableView("Text unavailable", systemImage: "doc.text",
                                           description: Text("This page may be a scan."))
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            SpanishTranslationButton(text: text)
                            Text(text).textSelection(.enabled)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                    }
                }
            } else {
                ProgressView("Preparing the page…")
            }
        }
        .task(id: page) {
            let extracted = await source.page(page)
            if !Task.isCancelled { text = extracted.paragraphs.joined(separator: "\n\n") }
        }
    }
}

struct SpanishTranslationButton: View {
    let text: String
    @State private var showingTranslation = false
    @State private var part = 0
    @State private var showConfirmation = false

    private var excerpts: [String] {
        var excerpts: [String] = []
        var excerpt = ""
        var bytes = 0
        for character in text {
            let size = String(character).utf8.count
            // Percent encoding can use three URL bytes for each UTF-8 byte.
            if bytes + size > 1_500, !excerpt.isEmpty {
                excerpts.append(excerpt)
                excerpt = ""
                bytes = 0
            }
            excerpt.append(character)
            bytes += size
        }
        if !excerpt.isEmpty { excerpts.append(excerpt) }
        return excerpts
    }

    var body: some View {
        let parts = excerpts
        Button("Translate into Spanish", systemImage: "translate") {
            showConfirmation = true
        }
        .buttonStyle(.borderedProminent)
        .tint(AppTheme.burgundy)
        .disabled(parts.isEmpty)
        .confirmationDialog("Translate with Google?", isPresented: $showConfirmation, titleVisibility: .visible) {
            Button("Translate into Spanish") {
                part = 0
                showingTranslation = true
            }
        } message: {
            Text("Google receives each excerpt as you view it. The translation opens inside the app.")
        }
        .sheet(isPresented: $showingTranslation) {
            NavigationStack {
                VStack(spacing: 0) {
                    if parts.indices.contains(part), let url = Self.translationURL(parts[part]) {
                        TranslationPanel(url: url).id(url)
                    }
                    if parts.count > 1 {
                        Divider()
                        HStack {
                            Button("Previous") { part -= 1 }.disabled(part == 0)
                            Spacer()
                            Text("Part \(part + 1) of \(parts.count)").font(.caption)
                            Spacer()
                            Button("Next") { part += 1 }.disabled(part + 1 >= parts.count)
                        }.padding()
                    }
                }
                .navigationTitle("Spanish · Google Translate")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showingTranslation = false }
                    }
                }
            }
        }
    }

    private static func translationURL(_ value: String) -> URL? {
        var address = URLComponents()
        address.scheme = "https"
        address.host = "translate.google.com"
        address.path = "/"
        address.queryItems = [
            URLQueryItem(name: "sl", value: "auto"),
            URLQueryItem(name: "tl", value: "es"),
            URLQueryItem(name: "text", value: value),
            URLQueryItem(name: "op", value: "translate"),
        ]
        address.percentEncodedQuery = address.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        return address.url
    }
}

private struct TranslationPanel: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            if (error as NSError).code != NSURLErrorCancelled {
                webView.loadHTMLString("<meta name='viewport' content='width=device-width'><p>Could not reach Google Translate. Check your connection and reopen the translation.</p>", baseURL: nil)
            }
        }
    }
}
