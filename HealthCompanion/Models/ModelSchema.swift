import Foundation
import SwiftData

// MARK: - Versioned schema + migration plan.
// Using a VersionedSchema (instead of a bare Schema) means future model changes
// can be handled with explicit migration stages that PRESERVE user data, rather
// than the prototype's wipe-and-recreate. Bump to SchemaV2 and add a stage when
// the model changes in a non-lightweight way.

enum SchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] = [
        Person.self,
        Condition.self,
        Procedure.self,
        Allergy.self,
        Immunization.self,
        FamilyMember.self,
        Medication.self,
        MedicationEvent.self,
        JournalEntry.self,
        MoodEntry.self,
        Screening.self,
        HealthSampleSummary.self,
        Insight.self,
    ]
}

enum AppMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] = [SchemaV1.self]
    // No stages yet — SchemaV1 is the first released version. Add
    // `.custom`/`.lightweight` stages here as the schema evolves.
    static var stages: [MigrationStage] = []
}

enum AppSchema {
    static var models: [any PersistentModel.Type] { SchemaV1.models }

    /// On-device, file-protected store. No CloudKit, no network.
    @MainActor
    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema,
                                      migrationPlan: AppMigrationPlan.self,
                                      configurations: configuration)
        } catch {
            // Last-resort recovery (prototype only): if the store still can't be
            // opened after migration, recreate it rather than hard-crashing.
            if !inMemory {
                let url = configuration.url
                for suffix in ["", "-wal", "-shm"] {
                    try? FileManager.default.removeItem(
                        at: url.deletingLastPathComponent()
                            .appendingPathComponent(url.lastPathComponent + suffix))
                }
                if let container = try? ModelContainer(for: schema,
                                                       migrationPlan: AppMigrationPlan.self,
                                                       configurations: configuration) {
                    return container
                }
            }
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
