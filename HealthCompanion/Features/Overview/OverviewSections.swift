import SwiftUI

// MARK: - Building blocks + the individual Overview sections.
// Sections are stateless views fed by @Query results from OverviewView, so the
// dashboard composes cleanly and each piece is previewable on its own.

struct OverviewCard<Content: View>: View {
    let title: String
    let systemImage: String
    var tint: Color = .accentColor
    var footnote: String? = nil
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(tint)
            content
            if let footnote {
                Text(footnote)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

struct StatChip: View {
    let value: String
    let caption: String
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.title3.bold())
            Text(caption).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct EmptyHint: View {
    let text: String
    var body: some View {
        Text(text).font(.subheadline).foregroundStyle(.secondary)
    }
}

// MARK: - Health trends (filled in by Phase 2 HealthKit ingest)

struct HealthTrendsSection: View {
    let summaries: [HealthSampleSummary]

    var body: some View {
        OverviewCard(title: "Health trends", systemImage: "heart.fill", tint: .pink) {
            if summaries.isEmpty {
                EmptyHint(text: "Connect Apple Health to see resting heart rate, HRV, sleep, and activity trends from your iPhone and Apple Watch.")
                Text("Arrives in Phase 2")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tint)
            } else {
                ForEach(latestPerMetric) { s in
                    HStack {
                        Text(s.metric.label)
                        Spacer()
                        Text("\(s.value, format: .number.precision(.fractionLength(0...1))) \(s.unit)")
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                }
            }
        }
    }

    /// Most recent summary for each metric (summaries arrive newest-first).
    private var latestPerMetric: [HealthSampleSummary] {
        var seen = Set<String>()
        var result: [HealthSampleSummary] = []
        for s in summaries where !seen.contains(s.metricRaw) {
            seen.insert(s.metricRaw)
            result.append(s)
        }
        return Array(result.prefix(5))
    }
}

// MARK: - Mind (mood + screenings from Phase 1)

struct MindSection: View {
    let moods: [MoodEntry]
    let screenings: [Screening]

    var body: some View {
        OverviewCard(title: "Mind", systemImage: "brain.head.profile", tint: .indigo) {
            if moods.isEmpty && screenings.isEmpty {
                EmptyHint(text: "Log your mood or take a check-in in the Mind tab to see it summarized here.")
            } else {
                if let latest = moods.first {
                    HStack(spacing: 12) {
                        Text(MoodFace.emoji(for: latest.valence)).font(.largeTitle)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(MoodFace.label(for: latest.valence)).font(.subheadline.weight(.semibold))
                            if !latest.labels.isEmpty {
                                Text(latest.labels.joined(separator: ", "))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Text(latest.timestamp, format: .relative(presentation: .named))
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                ForEach(latestPerInstrument) { s in
                    HStack {
                        Text(s.instrument.label).font(.subheadline)
                        Spacer()
                        Text("\(s.totalScore) · \(s.band)")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    /// Most recent result for each instrument.
    private var latestPerInstrument: [Screening] {
        ScreeningInstrument.allCases.compactMap { inst in
            screenings.first { $0.instrument == inst }
        }
    }
}

// MARK: - Journal (notes + pain from Phase 1)

struct JournalSection: View {
    let entries: [JournalEntry]

    var body: some View {
        OverviewCard(title: "Journal", systemImage: "book.fill", tint: .teal) {
            if entries.isEmpty {
                EmptyHint(text: "Your recent entries and pain trend will show here once you start journaling.")
            } else {
                HStack {
                    Text("\(thisWeekCount) this week").font(.subheadline)
                    Spacer()
                    if let pain = latestPain {
                        Text("\(PainScale.face(for: pain)) last pain \(pain)")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(PainScale.color(for: pain))
                    }
                }
                if let latest = entries.first {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(latest.title.isEmpty ? "Latest entry" : latest.title)
                            .font(.subheadline.weight(.semibold))
                        if !latest.body.isEmpty {
                            Text(latest.body).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        }
                    }
                }
            }
        }
    }

    private var thisWeekCount: Int {
        let weekAgo = Date.now.addingTimeInterval(-7 * 24 * 3600)
        return entries.filter { $0.timestamp >= weekAgo }.count
    }

    private var latestPain: Int? {
        entries.first(where: { $0.painScale != nil })?.painScale
    }
}

// MARK: - Insight row + sections driven by the rules engine

func severityColor(_ severity: Severity) -> Color {
    switch severity {
    case .mild: .yellow
    case .moderate: .orange
    case .severe: .red
    }
}

struct InsightRow: View {
    let insight: GeneratedInsight
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 10) {
                Circle()
                    .fill(severityColor(insight.severity))
                    .frame(width: 8, height: 8)
                    .padding(.top, 6)
                VStack(alignment: .leading, spacing: 3) {
                    Text(insight.title).font(.subheadline.weight(.semibold))
                    Text(insight.detail).font(.caption).foregroundStyle(.secondary)
                    if let evidence = insight.evidence.first {
                        Text(evidence).font(.caption2).foregroundStyle(.tertiary)
                    }
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens details")
    }
}

/// Headline section: trends, watch-items, and reminders generated by the engine.
struct ForYouSection: View {
    let insights: [GeneratedInsight]
    var onSelect: (GeneratedInsight) -> Void
    var body: some View {
        OverviewCard(title: "For you", systemImage: "sparkles", tint: .blue) {
            if insights.isEmpty {
                EmptyHint(text: "Nothing notable right now. As you log data, trends and things to keep an eye on will appear here.")
            } else {
                VStack(spacing: 14) {
                    ForEach(insights) { insight in
                        InsightRow(insight: insight) { onSelect(insight) }
                    }
                }
            }
        }
    }
}

/// Risk-factor insights derived from the user's records.
struct RiskFactorsSection: View {
    let items: [GeneratedInsight]
    var onSelect: (GeneratedInsight) -> Void
    var body: some View {
        OverviewCard(
            title: "Things to discuss",
            systemImage: "exclamationmark.triangle.fill",
            tint: .orange,
            footnote: "Informational only — not a diagnosis. Bring these up with your doctor."
        ) {
            if items.isEmpty {
                EmptyHint(text: "As you add family history, conditions, and allergies, anything worth raising with your doctor will appear here.")
            } else {
                VStack(spacing: 14) {
                    ForEach(items) { item in
                        InsightRow(insight: item) { onSelect(item) }
                    }
                }
            }
        }
    }
}
