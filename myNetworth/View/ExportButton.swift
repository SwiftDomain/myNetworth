//
//  ExportButton.swift
//  myNetworth
//

import SwiftUI
import UniformTypeIdentifiers

/// Exports a file: through the share sheet, or on the Mac with a Save window, so it can go
/// straight into a folder.
struct ExportButton: View {
    let title: LocalizedStringKey
    let file: URL
    @State private var isSaving = false
    @State private var document: ExportedFile?
    @State private var problem: String?

    init(_ title: LocalizedStringKey, file: URL) {
        self.title = title
        self.file = file
    }

    var body: some View {
        if DeviceWording.current.isMac {
            Button(title, systemImage: "square.and.arrow.down.on.square", action: save)
                .fileExporter(
                    isPresented: $isSaving,
                    document: document,
                    contentType: UTType(filenameExtension: file.pathExtension) ?? .data,
                    defaultFilename: file.deletingPathExtension().lastPathComponent
                ) { result in
                    if case .failure(let error) = result {
                        problem = error.localizedDescription
                    }
                }
                .alert(
                    "Couldn't Save",
                    isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } }),
                    presenting: problem
                ) { _ in
                    Button("OK") {}
                } message: { problem in
                    Text(problem)
                }
        } else {
            ShareLink(title, item: file, preview: SharePreview(file.lastPathComponent))
        }
    }

    private func save() {
        do {
            document = ExportedFile(data: try Data(contentsOf: file))
            isSaving = true
        } catch {
            problem = error.localizedDescription
        }
    }
}

/// A file that's already made, for the Save window.
nonisolated struct ExportedFile: FileDocument {
    static let readableContentTypes: [UTType] = [.commaSeparatedText, .pdf]

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
