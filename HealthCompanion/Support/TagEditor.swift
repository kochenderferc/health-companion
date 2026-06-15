import SwiftUI

// MARK: - Reusable comma/return-driven tag input with removable chips.
// Used by the journal (and reusable elsewhere) for free-form tags.

struct TagEditor: View {
    @Binding var tags: [String]
    var placeholder: String = "Add a tag"
    /// Optional bundled suggestions for autocomplete. Empty = plain free-text tags.
    var suggestions: [String] = []
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(tags, id: \.self) { tag in
                        chip(tag)
                    }
                }
            }
            HStack {
                TextField(placeholder, text: $draft)
                    .textInputAutocapitalization(.never)
                    .focused($isFocused)
                    .onSubmit(commit)
                Button("Add", action: commit)
                    .disabled(trimmed.isEmpty)
            }

            if !matches.isEmpty {
                Divider()
                ForEach(matches, id: \.self) { match in
                    Button { add(match) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.magnifyingglass")
                                .font(.caption).foregroundStyle(.tint)
                            Text(match).foregroundStyle(.primary)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                    if match != matches.last { Divider() }
                }
            }
        }
    }

    private var trimmed: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var matches: [String] {
        let query = trimmed.lowercased()
        guard isFocused, !query.isEmpty, !suggestions.isEmpty else { return [] }
        let existing = Set(tags.map { $0.lowercased() })
        let prefix = suggestions.filter { $0.lowercased().hasPrefix(query) && !existing.contains($0.lowercased()) }
        let contains = suggestions.filter { !$0.lowercased().hasPrefix(query) && $0.lowercased().contains(query) && !existing.contains($0.lowercased()) }
        var seen = Set<String>()
        let ordered = (prefix + contains).filter { seen.insert($0).inserted }
        return Array(ordered.prefix(6))
    }

    private func add(_ value: String) {
        if !tags.contains(value) { tags.append(value) }
        draft = ""
    }

    private func commit() {
        let value = trimmed
        guard !value.isEmpty, !tags.contains(value) else { draft = ""; return }
        tags.append(value)
        draft = ""
    }

    private func chip(_ tag: String) -> some View {
        HStack(spacing: 4) {
            Text(tag)
            Button {
                tags.removeAll { $0 == tag }
            } label: {
                Image(systemName: "xmark.circle.fill")
            }
            .buttonStyle(.plain)
        }
        .font(.subheadline)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.tint.opacity(0.15), in: Capsule())
        .foregroundStyle(.tint)
    }
}

// MARK: - Minimal wrapping layout so chips flow onto multiple lines.

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubviews.Element]] = [[]]
        var x: CGFloat = 0
        var totalHeight: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([])
                totalHeight += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            rows[rows.count - 1].append(subview)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth == .infinity ? x : maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
