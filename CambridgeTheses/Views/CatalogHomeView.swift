import SwiftUI

struct CatalogHomeView: View {
    enum Shortcut {
        case advanced, subjects, centres, recent, downloads, favorites, search(String)
    }

    @EnvironmentObject private var library: LibraryStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    let open: (Shortcut) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                header
                HStack {
                    Text("Explore the catalogue")
                        .font(.system(.title2, design: .serif).weight(.semibold))
                        .foregroundStyle(AppTheme.ink)
                    Spacer()
                }.padding(.horizontal, 20)
                searchField
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: typeSize.isAccessibilitySize ? 2 : 3), spacing: 10) {
                    tile("Advanced search", "slider.horizontal.3", 0xF8E2E6, .burgundy, .advanced)
                    tile("Browse subjects", "square.3.layers.3d", 0xE8EFFC, .blue, .subjects)
                    tile("Departments", "building.columns", 0xFBECD4, .ochre, .centres)
                    tile("Recent theses", "clock", 0xE7EFDE, .green, .recent)
                    tile("My downloads", "arrow.down.to.line", 0xF0E7FA, .violet, .downloads)
                    tile("My favourites", "star", 0xFFF1D3, .ochre, .favorites)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)

            }
        }
        .background(AppTheme.cream.ignoresSafeArea())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("APOLLO  /  DOCTORAL RESEARCH", systemImage: "books.vertical.fill")
                .font(.caption.weight(.bold)).tracking(1.2)
                .foregroundStyle(Color(rgb: 0xF5D798))
            Text("Cambridge Theses")
                .font(.system(.largeTitle, design: .serif).weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            Divider().overlay(.white.opacity(0.35))
            if let manifest = library.catalogManifest {
                HStack(spacing: 16) {
                    statistic(manifest.total, "Theses")
                    statistic(library.publicPDFCount, "With PDF")
                    statistic(manifest.authors, "Authors")
                }
            } else if library.isRefreshing {
                ProgressView("Loading catalogue…").tint(.white)
            } else {
                Text("Catalogue unavailable").font(.subheadline)
            }
        }
        .foregroundStyle(.white)
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color(rgb: 0x102F38), Color(rgb: 0x206058)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(.rect(bottomLeadingRadius: 27, bottomTrailingRadius: 27))
    }

    private func statistic(_ value: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value.formatted(.number.locale(Locale(identifier: "en_GB"))))
                .font(.title3.bold()).monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
            Text(label).font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            TextField("Find a thesis, author or supervisor…", text: $query)
                .accessibilityLabel("Search theses")
                .submitLabel(.search)
                .onSubmit { open(.search(query)) }
            Button {
                open(.search(query))
            } label: {
                Image(systemName: "magnifyingglass").frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel("Show results")
        }
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 16))
        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(AppTheme.line) }
        .padding(.horizontal, 16)
    }

    private func tile(_ title: String, _ icon: String, _ fill: UInt32, _ tone: Tone, _ shortcut: Shortcut) -> some View {
        Button {
            open(shortcut)
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2.weight(.medium))
                    .foregroundStyle(tone.color)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 106)
            .background(
                LinearGradient(
                    colors: [Color(rgb: fill).opacity(0.96), Color(rgb: fill)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(.white.opacity(0.82), lineWidth: 1)
            }
            .shadow(color: tone.color.opacity(0.22), radius: 1, x: 0, y: 3)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 6)
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.42), lineWidth: 1)
                    .padding(1)
                    .allowsHitTesting(false)
            }
        }
        .buttonStyle(HomeTileButtonStyle())
    }

    private enum Tone {
        case burgundy, blue, ochre, green, violet
        var color: Color {
            switch self {
            case .burgundy: AppTheme.burgundy
            case .blue: Color(rgb: 0x214F87)
            case .ochre: Color(rgb: 0x825116)
            case .green: Color(rgb: 0x35582A)
            case .violet: Color(rgb: 0x663D95)
            }
        }
    }
}

private struct HomeTileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .brightness(configuration.isPressed ? -0.025 : 0)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

private extension Color {
    init(rgb: UInt32) {
        self.init(red: Double((rgb >> 16) & 255) / 255,
                  green: Double((rgb >> 8) & 255) / 255,
                  blue: Double(rgb & 255) / 255)
    }
}
