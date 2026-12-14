import SwiftUI

struct CatalogFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    let page: CatalogSheet
    let theses: [Thesis]
    @Binding var filters: CatalogFilters

    var body: some View {
        NavigationStack {
            Form {
                if page == .advanced {
                    Section("Thesis details") {
                        TextField("Author", text: $filters.author)
                        TextField("Supervisor", text: $filters.director)
                        choice("Year", options: Set(theses.compactMap(\.year)).sorted(by: >).map(String.init), value: $filters.year)
                    }
                }
                if page != .centres {
                    Section("Subjects") {
                        choice("Subject", options: options(theses.flatMap(\.subjectsUCM)), value: $filters.subject)
                        choice("UNESCO subject", options: options(theses.flatMap(\.subjectsUNESCO)), value: $filters.unescoSubject)
                    }
                }
                if page != .subjects {
                    Section("Departments") {
                        let faculties = options(theses.compactMap(\.faculty))
                        if faculties.isEmpty {
                            Text("Department information is unavailable in this catalogue.")
                                .foregroundStyle(AppTheme.muted)
                            Link("Visit Apollo", destination: URL(string: "https://www.repository.cam.ac.uk/")!)
                        } else {
                            choice("Department", options: faculties, value: $filters.faculty)
                        }
                        let languages = options(theses.compactMap(\.language))
                        if !languages.isEmpty {
                            choice("Language", options: languages, value: $filters.language)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.cream)
            .navigationTitle(page.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear") { filters = CatalogFilters(query: filters.query) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func options(_ values: [String]) -> [String] {
        Set(values.filter { !$0.isEmpty }).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private func choice(_ title: String, options: [String], value: Binding<String>) -> some View {
        NavigationLink {
            CatalogFacet(title: title, options: options, selection: value)
        } label: {
            LabeledContent(title, value: value.wrappedValue.isEmpty ? "Any" : value.wrappedValue)
        }
    }
}

private struct CatalogFacet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let options: [String]
    @Binding var selection: String
    @State private var query = ""

    var body: some View {
        List {
            row("Any", value: "")
            ForEach(options.filter { query.isEmpty || $0.localizedStandardContains(query) }, id: \.self) { option in
                row(option, value: option)
            }
        }
        .searchable(text: $query, prompt: "Filter options")
        .navigationTitle(title)
    }

    private func row(_ label: String, value: String) -> some View {
        Button {
            selection = value
            dismiss()
        } label: {
            HStack {
                Text(label)
                Spacer()
                if selection == value { Image(systemName: "checkmark") }
            }
        }
        .accessibilityAddTraits(selection == value ? .isSelected : [])
    }
}
