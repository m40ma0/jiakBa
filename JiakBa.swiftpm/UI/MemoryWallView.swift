import PhotosUI
import Foundation
import SwiftUI

struct MemoryWallView: View {
    @ObservedObject var state: GameState
    @ObservedObject private var recorder = RecorderService.shared
    @State private var title = "A family memory"
    @State private var note = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var pendingPhotoName: String?
    @State private var pendingAudioURL: URL?
    @State private var status: String?
    @State private var explainPermission = false
    @State private var showDeleteConfirmation = false
    @State private var memoryToDelete: MemoryRecord?

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x4) {
            Text("Memory Wall").font(JBType.display)
            Text(UIStrings.privateDevice.text(state.language)).font(JBType.headline)
            Text("Record a story or add a photo. Memories stay on this device and can appear as frames in Ah Ma's flat.")
                .font(JBType.subheadline)
            Form {
                TextField("Memory title", text: $title)
                TextField("A note about this memory", text: $note, axis: .vertical)
                    .lineLimit(2...5)
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("Attach a photo", systemImage: "photo")
                }
                .onChange(of: photoItem) { _, item in Task { await loadPhoto(item) } }
                if recorder.isRecording {
                    ProgressView(value: recorder.inputLevel)
                        .accessibilityLabel("Memory recording input level")
                    Text("Recording input level · maximum 5 minutes")
                        .font(JBType.caption)
                    Button("Stop memory recording") {
                        pendingAudioURL = recorder.stopRecording()
                        status = "Memory audio saved on this device."
                    }
                } else {
                    Button("Record a memory") { explainPermission = true }
                }
                Button("Add to the Memory Wall") { saveMemory() }
                    .buttonStyle(JBButtonStyle(variant: .primary))
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || recorder.isRecording)
                if let status { Text(status).font(JBType.caption) }
            }
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: Space.x3)], spacing: Space.x3) {
                    ForEach(Array(state.save.memories.enumerated()), id: \.element.id) { index, memory in
                        VStack(alignment: .leading, spacing: Space.x2) {
                            memoryPhoto(memory)
                            Text(memory.title).font(JBType.headline)
                            Text(memory.note).font(JBType.caption)
                            if let audioFilename = memory.audioFilename {
                                Button("Play memory") { playMemory(audioFilename) }
                            }
                            Button("Delete memory", role: .destructive) {
                                memoryToDelete = memory
                                showDeleteConfirmation = true
                            }
                        }
                        .padding(Space.x3)
                        .background(JBColor.surfaceRaised, in: RoundedRectangle(cornerRadius: Radius.lg))
                        .accessibilityElement(children: .contain)
                        .jbStaggered(index: index)
                    }
                }
            }
        }
        .padding(Space.x4)
        .foregroundStyle(JBColor.ink)
        .background(JBColor.surface.ignoresSafeArea())
        .onDisappear { discardUnsavedDraft() }
        .alert("Before recording a memory", isPresented: $explainPermission) {
            Button("Cancel", role: .cancel) { }
            Button("Continue") {
                Task {
                    do {
                        pendingAudioURL = try await RecorderService.shared.startRecording(fileStem: "memory", folder: "Memories")
                        status = "Recording… Tap Stop memory recording when done."
                    } catch { status = "Microphone permission was denied or recording could not start." }
                }
            }
        } message: {
            Text("Recording starts only after you choose Continue. Audio stays on this device.")
        }
        .confirmationDialog("Delete this memory and its local audio and photo?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete permanently", role: .destructive) {
                if let memoryToDelete { state.deleteMemory(memoryToDelete) }
                memoryToDelete = nil
            }
            Button("Cancel", role: .cancel) { memoryToDelete = nil }
        }
    }

    @MainActor
    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item, let data = try? await item.loadTransferable(type: Data.self) else {
            status = "That image could not be opened. Choose another photo."
            return
        }
        let filename = "memory_\(UUID().uuidString).photo"
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Memories", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: folder.appendingPathComponent(filename), options: .atomic)
            pendingPhotoName = filename
            status = "Photo saved on this device."
        } catch { status = "Could not save that photo." }
    }

    private func saveMemory() {
        state.saveMemory(title: title, note: note, audioFilename: pendingAudioURL?.lastPathComponent, photoFilename: pendingPhotoName)
        status = "Added to the Memory Wall."
        title = "A family memory"
        note = ""
        pendingAudioURL = nil
        pendingPhotoName = nil
    }

    private func discardUnsavedDraft() {
        let audioURL = recorder.isRecording ? recorder.stopRecording() : pendingAudioURL
        if let audioURL { try? FileManager.default.removeItem(at: audioURL) }
        if let pendingPhotoName {
            let photoURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Memories", isDirectory: true).appendingPathComponent(pendingPhotoName)
            try? FileManager.default.removeItem(at: photoURL)
        }
    }

    private func playMemory(_ filename: String) {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Memories", isDirectory: true).appendingPathComponent(filename)
        RecorderService.shared.play(url)
    }

    @ViewBuilder private func memoryPhoto(_ memory: MemoryRecord) -> some View {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Memories", isDirectory: true)
        if let filename = memory.photoFilename,
           let data = try? Data(contentsOf: folder.appendingPathComponent(filename)),
           let thumbnail = Platform.thumbnail(from: data) {
            Image(decorative: thumbnail, scale: 1)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, minHeight: 95, maxHeight: 95)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                .accessibilityLabel("Family memory photo")
        } else {
            Image(systemName: "photo.artframe")
                .font(JBType.icon)
                .frame(maxWidth: .infinity, minHeight: 95)
                .background(JBColor.surfaceButter, in: RoundedRectangle(cornerRadius: Radius.md))
                .accessibilityLabel("No photo attached")
        }
    }
}
