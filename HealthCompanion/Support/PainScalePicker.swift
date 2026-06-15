import SwiftUI

// MARK: - Faces-based pain scale (0–10), inspired by the familiar clinical faces
// scales but drawn with our own emoji so there are no trademark concerns.

enum PainScale {
    /// Emoji face for a 0–10 pain value.
    static func face(for value: Int) -> String {
        switch value {
        case ...0: "😀"
        case 1...2: "🙂"
        case 3...4: "😐"
        case 5...6: "😟"
        case 7...8: "😣"
        default: "😭"
        }
    }

    /// Short plain-language descriptor.
    static func descriptor(for value: Int) -> String {
        switch value {
        case ...0: "No pain"
        case 1...2: "Hurts a little"
        case 3...4: "Hurts a little more"
        case 5...6: "Hurts even more"
        case 7...8: "Hurts a whole lot"
        default: "Hurts worst"
        }
    }

    static func color(for value: Int) -> Color {
        switch value {
        case 0...3: .green
        case 4...6: .orange
        default: .red
        }
    }
}

/// Tappable faces (0,2,4,6,8,10) with a slider underneath for fine control.
struct PainScalePicker: View {
    @Binding var value: Int   // 0...10
    private let faceValues = [0, 2, 4, 6, 8, 10]

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 0) {
                ForEach(faceValues, id: \.self) { v in
                    let selected = nearestFace == v
                    Button {
                        withAnimation(.snappy) { value = v }
                    } label: {
                        VStack(spacing: 4) {
                            Text(PainScale.face(for: v))
                                .font(.system(size: selected ? 38 : 28))
                                .grayscale(selected ? 0 : 0.7)
                                .opacity(selected ? 1 : 0.5)
                            Text("\(v)")
                                .font(.caption2.weight(selected ? .bold : .regular))
                                .foregroundStyle(selected ? PainScale.color(for: v) : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Pain level \(v), \(PainScale.descriptor(for: v))")
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }

            Text(PainScale.descriptor(for: value))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(PainScale.color(for: value))

            Slider(
                value: Binding(get: { Double(value) },
                               set: { value = Int($0.rounded()) }),
                in: 0...10, step: 1
            )
        }
    }

    /// The face bucket (0,2,4,6,8,10) closest to the current value.
    private var nearestFace: Int {
        faceValues.min(by: { abs($0 - value) < abs($1 - value) }) ?? 0
    }
}

#Preview {
    @Previewable @State var pain = 5
    return Form { PainScalePicker(value: $pain) }
}
