import Foundation
import SwiftUI

struct VoiceStudioView: View {
    @ObservedObject var state: GameState
    @ObservedObject private var recorder = RecorderService.shared
    @State private var selectedLine = "fam_r02"
    @State private var voicePack = "Family"
    @State private var speakerName = "Family"
    @State private var relationship = ""
    @State private var consent = false
    @State private var activeURL: URL?
    @State private var message: String?
    @State private var explainPermission = false

    private var lines: [String] {
        if voicePack == "Helper" {
            return Words.all.filter { $0.gloss.hasTranslation(for: state.language) }.map { "helper_\($0.id)" }
        }
        let all = Utterances.all.compactMap(\.audioID)
            + Responses.all.compactMap(\.audioID)
            + EnglishLines.all.compactMap(\.audioID)
            + Words.all.compactMap(\.wordAudioID)
        return Array(Set(all)).sorted()
    }

    private var selectedLinePrompt: String {
        if voicePack == "Helper", selectedLine.hasPrefix("helper_"),
           let word = Words.byID[String(selectedLine.dropFirst("helper_".count))] {
            return "Helper phrase · \(word.gloss.text(state.language))\(state.language == .en ? "" : " · draft; ask the speaker to correct it")"
        }
        if let utterance = Utterances.all.first(where: { $0.audioID == selectedLine }) {
            return "\(utterance.speaker.rawValue) · Hokkien draft: \(spokenForm(utterance.tokens))\nMeaning: \(utterance.translation.en)"
        }
        if let response = Responses.all.first(where: { $0.audioID == selectedLine }) {
            return "Hokkien draft: \(spokenForm(response.tokens))\nMeaning: \(response.meaning.en)"
        }
        if let word = Words.all.first(where: { $0.wordAudioID == selectedLine }) {
            return "Hokkien draft · \(word.roman)\nMeaning: \(word.gloss.en)"
        }
        if let line = EnglishLines.all.first(where: { $0.audioID == selectedLine }) {
            return "\(line.speaker.rawValue) · English line: \(line.text.en)"
        }
        return selectedLine
    }

    private func spokenForm(_ tokens: [Token]) -> String {
        tokens.map { token in
            switch token {
            case let .word(id): Words.byID[id]?.roman ?? id
            case let .particle(text), let .text(text): text
            }
        }
        .joined(separator: " ")
    }

    var body: some View {
        Form {
            Section {
                Text(UIStrings.privateDevice.text(state.language)).font(JBType.headline)
                Text(voicePack == "Family"
                    ? "Record a family Hokkien line. New takes are stored as separate files; earlier recordings are kept."
                    : "Record a helper-language phrase. New takes are stored as separate files; earlier recordings are kept.")
            }
            Section("Voice pack") {
                TextField("Speaker or credit name", text: $speakerName)
                    .accessibilityLabel("Speaker or credit name")
                    .disabled(recorder.isRecording)
                TextField("Relationship or role (optional)", text: $relationship)
                    .disabled(recorder.isRecording)
                Toggle("I have consent to use this voice in this project", isOn: $consent)
                    .accessibilityHint("Consent is required before recording a voice pack")
                    .disabled(recorder.isRecording)
                if lines.isEmpty {
                    Text("There are no helper-language phrases for \(state.language.displayName) yet. The translation pack has no reviewed or draft phrase entries for this language.")
                        .font(JBType.subheadline)
                        .foregroundStyle(JBColor.accentRust)
                } else {
                    Picker("Line", selection: $selectedLine) {
                        ForEach(lines, id: \.self) { line in Text(line).tag(line) }
                    }
                    .disabled(recorder.isRecording)
                    Text(selectedLinePrompt)
                        .font(JBType.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text("The recorded file is private to this device. The chosen speaker name and consent note are stored in the local pack manifest.")
                    .font(JBType.caption)
            }
            Section("Recording") {
                Picker("Voice pack", selection: $voicePack) {
                    Text("Family · Hokkien").tag("Family")
                    Text("Helper · \(state.language.displayName)").tag("Helper")
                }
                .disabled(recorder.isRecording)
                .onChange(of: voicePack) { _, _ in selectedLine = lines.first ?? "" }
                if recorder.isRecording {
                    ProgressView(value: recorder.inputLevel)
                        .accessibilityLabel("Microphone input level")
                    Text("Recording input level · stops automatically after 30 seconds")
                        .font(JBType.caption)
                    Button("Stop recording") {
                        let completedURL = recorder.stopRecording()
                        activeURL = completedURL
                        if completedURL != nil {
                            message = "Recording saved locally for \(selectedLine)."
                        }
                    }
                    .buttonStyle(JBButtonStyle(variant: .primary))
                } else {
                Button("Record this line") { explainPermission = true }
                        .buttonStyle(JBButtonStyle(variant: .primary))
                    .disabled(!consent || speakerName.trimmingCharacters(in: .whitespaces).isEmpty || selectedLine.isEmpty)
                        .accessibilityHint("Opens the microphone explanation before requesting access")
                }
                if !recorder.isRecording, let activeURL {
                    Button("Play this take") { RecorderService.shared.play(activeURL) }
                }
                if let message { Text(message).font(JBType.subheadline) }
                Text("Record no more than 30 seconds per line. Keep originals in your project recordings folder.")
                    .font(JBType.caption)
            }
        }
        .navigationTitle("Voice Studio")
        .onDisappear {
            if recorder.isRecording, let url = recorder.stopRecording() {
                VoiceBank.setRecording(url.lastPathComponent, for: selectedLine, speaker: speakerName, relationship: relationship, consent: consent, pack: voicePack)
            }
        }
        .onChange(of: recorder.lastCompletedURL) { _, url in
            guard let url else { return }
            activeURL = url
            VoiceBank.setRecording(url.lastPathComponent, for: selectedLine, speaker: speakerName, relationship: relationship, consent: consent, pack: voicePack)
            message = "Recording saved locally for \(selectedLine)."
        }
        .onChange(of: state.language) { _, _ in
            if voicePack == "Helper" { selectedLine = lines.first ?? "" }
        }
        .alert("Before recording", isPresented: $explainPermission) {
            Button("Cancel", role: .cancel) { }
            Button("Continue") {
                Task {
                    do {
                        activeURL = try await RecorderService.shared.startRecording(fileStem: selectedLine, folder: "VoicePacks/\(voicePack)")
                        message = "Recording. Tap Stop when the line is complete."
                    } catch {
                        message = "Microphone permission was denied or recording could not start."
                    }
                }
            }
        } message: {
            Text("Jiak Ba? records only after you press Record. Audio stays on this device. You can stop at any time.")
        }
    }
}
