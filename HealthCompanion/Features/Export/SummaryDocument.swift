import SwiftUI

// MARK: - Print-friendly health summary, rendered to PDF for sharing with a clinician.
// Black-on-white, text-based. Informational framing preserved.

struct SummaryDocument: View {
    let generatedAt: Date
    let conditions: [Condition]
    let medications: [Medication]
    let allergies: [Allergy]
    let immunizations: [Immunization]
    let family: [FamilyMember]
    let insights: [GeneratedInsight]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Health Summary").font(.system(size: 26, weight: .bold))
                Text("Generated \(generatedAt.formatted(date: .long, time: .shortened))")
                    .font(.caption).foregroundStyle(.secondary)
                Text("Prepared from a personal health app for discussion with a clinician. Informational only — not a diagnosis.")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            Divider()

            section("Active Medications") {
                let active = medications.filter(\.isActive)
                if active.isEmpty { empty() } else {
                    ForEach(active) { med in
                        line("\(med.name)", detail: medDetail(med))
                    }
                }
            }

            section("Allergies") {
                if allergies.isEmpty { empty() } else {
                    ForEach(allergies) { a in
                        line(a.substance, detail: "\(a.severity.label)\(a.reaction.isEmpty ? "" : " · \(a.reaction)")")
                    }
                }
            }

            section("Conditions") {
                if conditions.isEmpty { empty() } else {
                    ForEach(conditions) { c in
                        line(c.name, detail: c.status.label)
                    }
                }
            }

            section("Family History") {
                if family.isEmpty { empty() } else {
                    ForEach(family) { f in
                        line(f.relation.label, detail: f.conditions.isEmpty ? "—" : f.conditions.joined(separator: ", "))
                    }
                }
            }

            section("Immunizations") {
                if immunizations.isEmpty { empty() } else {
                    ForEach(immunizations) { i in
                        line(i.name, detail: i.date.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? "—")
                    }
                }
            }

            if !insights.isEmpty {
                section("Recent observations") {
                    ForEach(insights) { insight in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("• \(insight.title)").font(.system(size: 13, weight: .semibold))
                            Text(insight.detail).font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(.bottom, 2)
                    }
                }
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.black)
    }

    private func medDetail(_ med: Medication) -> String {
        var parts: [String] = []
        let dose = "\(med.dose) \(med.unit)".trimmingCharacters(in: .whitespaces)
        if !dose.isEmpty { parts.append(dose) }
        parts.append(med.frequency.label)
        if med.withFood { parts.append("with food") }
        return parts.joined(separator: " · ")
    }

    @ViewBuilder private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func line(_ title: String, detail: String) -> some View {
        HStack(alignment: .top) {
            Text(title).font(.system(size: 13, weight: .medium))
            Spacer()
            Text(detail).font(.system(size: 12)).foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }

    private func empty() -> some View {
        Text("None recorded").font(.system(size: 12)).foregroundStyle(.secondary)
    }
}
