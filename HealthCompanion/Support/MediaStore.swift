import Foundation
import UIKit

// MARK: - On-device photo storage for journal entries (ARCHITECTURE.md §4).
// Images are written as files in the app container (protected at rest) and
// referenced by file name from SwiftData — never blobbed into the database.

enum MediaStore {
    /// Directory for journal media, created lazily. Lives in Application Support
    /// so it's backed up with the app but excluded from the user's photo library.
    private static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory,
                                            in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("JournalMedia", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(
                at: dir,
                withIntermediateDirectories: true,
                attributes: [.protectionKey: FileProtectionType.complete]
            )
        }
        return dir
    }

    static func url(for fileName: String) -> URL {
        directory.appendingPathComponent(fileName)
    }

    /// Compresses to JPEG, writes with complete file protection, returns the file name.
    static func save(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let name = "\(UUID().uuidString).jpg"
        do {
            try data.write(to: url(for: name), options: [.completeFileProtection, .atomic])
            return name
        } catch {
            return nil
        }
    }

    static func loadImage(_ fileName: String) -> UIImage? {
        UIImage(contentsOfFile: url(for: fileName).path)
    }

    static func delete(_ fileName: String) {
        try? FileManager.default.removeItem(at: url(for: fileName))
    }
}
