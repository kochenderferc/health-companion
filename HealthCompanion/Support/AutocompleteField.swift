import SwiftUI

// MARK: - Text field with offline suggestions from a bundled list.
// Renders as a single Form cell: the field plus, while focused and typing,
// up to a handful of matching suggestions. Free text is always allowed.

struct AutocompleteField: View {
    let placeholder: String
    @Binding var text: String
    let options: [String]
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField(placeholder, text: $text)
                .focused($isFocused)
                .autocorrectionDisabled()

            if !matches.isEmpty {
                Divider().padding(.vertical, 8)
                ForEach(Array(matches.enumerated()), id: \.element) { index, match in
                    Button {
                        text = match
                        isFocused = false
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.magnifyingglass")
                                .font(.caption)
                                .foregroundStyle(.tint)
                            Text(match)
                                .foregroundStyle(.primary)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    if index != matches.count - 1 { Divider() }
                }
            }
        }
    }

    private var matches: [String] {
        let query = text.trimmingCharacters(in: .whitespaces).lowercased()
        guard isFocused, query.count >= 1 else { return [] }
        // Already an exact match → nothing useful to suggest.
        if options.contains(where: { $0.lowercased() == query }) { return [] }
        let prefix = options.filter { $0.lowercased().hasPrefix(query) }
        let contains = options.filter { !$0.lowercased().hasPrefix(query) && $0.lowercased().contains(query) }
        var seen = Set<String>()
        let ordered = (prefix + contains).filter { seen.insert($0).inserted }
        return Array(ordered.prefix(6))
    }
}
