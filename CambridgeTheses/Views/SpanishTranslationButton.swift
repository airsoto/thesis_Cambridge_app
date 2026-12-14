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
    @Environment(\.openURL) private var openURL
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
        .confirmationDialog("Open Google Translate?", isPresented: $showConfirmation, titleVisibility: .visible) {
            ForEach(parts.indices, id: \.self) { index in
                Button(parts.count == 1 ? "Open in Google Translate" : "Translate part \(index + 1) of \(parts.count)") {
                    if let url = Self.translationURL(parts[index]) { openURL(url) }
                }
            }
        } message: {
            Text("Google will receive the chosen excerpt and display the Spanish translation in your browser.")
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
