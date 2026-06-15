import SwiftUI
import SwiftData
import PhotosUI

// MARK: - Create / edit a journal entry. Designed for fast capture (ARCHITECTURE.md §5.5).

struct JournalEntryEditView: View {
    /// nil == creating a new entry.
    let entry: JournalEntry?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var timestamp = Date.now
    @State private var title = ""
    @State private var body_ = ""
    @State private var hasPain = false
    @State private var pain = 5
    @State private var tags: [String] = []
    @State private var photoFileNames: [String] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isLoadingPhotos = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title (optional)", text: $title)
                    TextField("How are you feeling?", text: $body_, axis: .vertical)
                        .lineLimit(3...8)
                    DatePicker("When", selection: $timestamp)
                }

                Section("Pain") {
                    Toggle("Log a pain level", isOn: $hasPain.animation())
                    if hasPain {
                        PainScalePicker(value: $pain)
                            .padding(.vertical, 4)
                    }
                }

                Section("Tags") {
                    TagEditor(tags: $tags, placeholder: "e.g. migraine, post-workout",
                              suggestions: MedicalReference.journalTags)
                }

                Section("Photos") {
                    if !photoFileNames.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(photoFileNames, id: \.self) { name in
                                    thumbnail(name)
                                }
                            }
                        }
                    }
                    PhotosPicker(selection: $pickerItems, maxSelectionCount: 6, matching: .images) {
                        Label(isLoadingPhotos ? "Adding…" : "Add photos", systemImage: "photo.badge.plus")
                    }
                    .disabled(isLoadingPhotos)
                }
            }
            .navigationTitle(entry == nil ? "New Entry" : "Edit Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.bold()
                }
            }
            .onAppear(perform: loadIfEditing)
            .onChange(of: pickerItems) { _, items in importPhotos(items) }
        }
    }

    private func thumbnail(_ name: String) -> some View {
        ZStack(alignment: .topTrailing) {
            if let image = MediaStore.loadImage(name) {
                Image(uiImage: image)
                    .resizable().scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            Button {
                photoFileNames.removeAll { $0 == name }
                MediaStore.delete(name)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.white, .black.opacity(0.5))
            }
            .padding(2)
        }
    }

    private func loadIfEditing() {
        guard let entry, title.isEmpty, body_.isEmpty, photoFileNames.isEmpty else { return }
        timestamp = entry.timestamp
        title = entry.title
        body_ = entry.body
        if let p = entry.painScale { hasPain = true; pain = p }
        tags = entry.tags
        photoFileNames = entry.photoFileNames
    }

    private func importPhotos(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        isLoadingPhotos = true
        Task {
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let name = MediaStore.save(image) {
                    photoFileNames.append(name)
                }
            }
            pickerItems = []
            isLoadingPhotos = false
        }
    }

    private func save() {
        let target = entry ?? JournalEntry()
        target.timestamp = timestamp
        target.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        target.body = body_.trimmingCharacters(in: .whitespacesAndNewlines)
        target.painScale = hasPain ? pain : nil
        target.tags = tags
        target.photoFileNames = photoFileNames
        if entry == nil { context.insert(target) }
        dismiss()
    }
}

#Preview {
    JournalEntryEditView(entry: nil)
        .modelContainer(AppSchema.makeContainer(inMemory: true))
}
