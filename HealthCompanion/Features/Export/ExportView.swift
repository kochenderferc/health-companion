import SwiftUI
import SwiftData

// MARK: - Builds the summary PDF and offers it via the system share sheet.

struct ExportView: View {
    @Query(sort: \Condition.createdAt) private var conditions: [Condition]
    @Query private var medications: [Medication]
    @Query(sort: \Allergy.substance) private var allergies: [Allergy]
    @Query(sort: \Immunization.date) private var immunizations: [Immunization]
    @Query private var family: [FamilyMember]
    @Query private var moods: [MoodEntry]
    @Query private var journal: [JournalEntry]
    @Query private var screenings: [Screening]
    @Query private var summaries: [HealthSampleSummary]

    @State private var pdfURL: URL?

    private var document: SummaryDocument {
        SummaryDocument(
            generatedAt: .now,
            conditions: conditions,
            medications: medications,
            allergies: allergies,
            immunizations: immunizations,
            family: family,
            insights: InsightsEngine.generate(InsightInput(
                summaries: summaries, moods: moods, journal: journal,
                medications: medications, conditions: conditions,
                family: family, allergies: allergies, screenings: screenings
            ))
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                document
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .shadow(radius: 1)
                    .padding()
            }
            .background(Color(.systemGroupedBackground))

            VStack(spacing: 8) {
                if let pdfURL {
                    ShareLink(item: pdfURL) {
                        Label("Share PDF", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                } else {
                    ProgressView("Preparing…")
                }
                Text("Shared as a PDF you control — AirDrop, Messages, Mail, or print. Nothing is uploaded by the app.")
                    .font(.caption2).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(.bar)
        }
        .navigationTitle("Doctor Summary")
        .navigationBarTitleDisplayMode(.inline)
        .task { pdfURL = PDFExporter.render(document, fileName: "Health Summary.pdf") }
    }
}
