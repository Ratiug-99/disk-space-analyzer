import SwiftUI

struct FilterBarView: View {
    @Binding var criteria: FilterCriteria

    var body: some View {
        HStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search files...", text: $criteria.searchText)
                    .textFieldStyle(.plain)
                if !criteria.searchText.isEmpty {
                    Button {
                        criteria.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(6)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 6))

            Menu {
                ForEach(FileCategory.allCases) { category in
                    Toggle(isOn: Binding(
                        get: { criteria.selectedCategories.contains(category) },
                        set: { isOn in
                            if isOn {
                                criteria.selectedCategories.insert(category)
                            } else {
                                criteria.selectedCategories.remove(category)
                            }
                        }
                    )) {
                        Label(category.displayName, systemImage: category.sfSymbol)
                    }
                }

                if !criteria.selectedCategories.isEmpty {
                    Divider()
                    Button("Clear Filters") {
                        criteria.selectedCategories.removeAll()
                    }
                }
            } label: {
                Label(
                    criteria.selectedCategories.isEmpty ? "Type" : "\(criteria.selectedCategories.count) types",
                    systemImage: "line.3.horizontal.decrease.circle"
                )
            }

            Menu {
                Button("Any size") { criteria.minimumSize = nil }
                Divider()
                Button("> 1 MB") { criteria.minimumSize = 1_048_576 }
                Button("> 10 MB") { criteria.minimumSize = 10_485_760 }
                Button("> 100 MB") { criteria.minimumSize = 104_857_600 }
                Button("> 1 GB") { criteria.minimumSize = 1_073_741_824 }
            } label: {
                Label(
                    minimumSizeLabel,
                    systemImage: "arrow.up.right"
                )
            }

            if criteria.isActive {
                Button("Clear All") {
                    criteria = FilterCriteria()
                }
                .foregroundStyle(.red)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var minimumSizeLabel: String {
        guard let size = criteria.minimumSize else { return "Size" }
        return "> \(ByteFormatter.format(size))"
    }
}
