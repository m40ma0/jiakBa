import SwiftUI

struct SettingsView: View {
    @ObservedObject var state: GameState
    @State private var showDraftLanguages = false

    var body: some View {
        Form {
            Section("Language") {
                LanguagePicker(state: state, showDraftLanguages: $showDraftLanguages)
                    .listRowBackground(JBColor.teal)
            }
            Section {
                Button("Back") {
                    if case .game = state.route { state.closePanel() }
                    else { state.route = .title }
                }
            }
            Section("Reading") {
                Toggle("Read aloud", isOn: $state.save.settings.readAloud)
                Toggle("Show Hanzi", isOn: $state.save.settings.showHanzi)
                Toggle("Show Pe̍h-ōe-jī", isOn: $state.save.settings.showPOJ)
                Toggle("Always show captions", isOn: $state.save.settings.alwaysCaptions)
                VStack(alignment: .leading) {
                    Text("Text size · \(Int(state.save.settings.textScale * 100))%")
                    Slider(value: $state.save.settings.textScale, in: 0.9...1.6, step: 0.1)
                        .accessibilityLabel("Text size")
                }
            }
            Section("Accessibility") {
                Toggle("High contrast", isOn: $state.save.settings.highContrast)
                Toggle("Reduce motion", isOn: $state.save.settings.reduceMotionOverride)
                Toggle("Visual sound cues", isOn: $state.save.settings.soundCues)
            }
            Section("Sound") {
                volumeSlider("Master", value: $state.save.settings.masterVolume)
                volumeSlider("Music", value: $state.save.settings.musicVolume)
                volumeSlider("Voice", value: $state.save.settings.voiceVolume)
                volumeSlider("Ambience", value: $state.save.settings.ambienceVolume)
            }
            Section("World") {
                Toggle("Use real time", isOn: $state.save.settings.realTimeClock)
                if !state.save.settings.realTimeClock {
                    Slider(value: $state.worldHour, in: 6...22, step: 0.5)
                    Text("\(Int(state.worldHour)):00").monospacedDigit()
                }
            }
        }
        .navigationTitle("Settings")
    }

    private func volumeSlider(_ title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading) { Text(title); Slider(value: value, in: 0...1) }
    }
}

struct AboutView: View {
    @ObservedObject var state: GameState

    var body: some View {
        NavigationStack {
            List {
                Section("About Jiak Ba?") {
                    Text("An offline story game and family Talk Board about learning Hokkien through care and context.")
                    Text("Built with SwiftUI and SpriteKit. Family audio and memories remain on this device.")
                    Text("AI use: Code written with the help of Claude Code. Design and content decisions are by the project creator. Family recordings and user testing are still to come.")
                }
                Section("The Ear") {
                    Text("Accuracy: not measured. No trained family model or audio samples are installed in this copy.")
                    Text("The Ear recognizes only its trained keywords. It is not a Hokkien translator.")
                }
                Section("Voice credits") {
                    if VoiceBank.familyCredits.isEmpty {
                        Text("No family recordings are installed. Add contributor names only after consent and ask how they wish to be credited.")
                    } else {
                        ForEach(VoiceBank.familyCredits, id: \.self) { name in
                            Text("Family voice contributor: \(name) · consent noted on this device")
                        }
                    }
                    if VoiceBank.helperCredits.isEmpty {
                        Text("No helper-language voice recordings are installed. Add a contributor only after consent and ask how they wish to be credited.")
                    } else {
                        ForEach(VoiceBank.helperCredits, id: \.self) { name in
                            Text("Helper voice contributor: \(name) · consent noted on this device")
                        }
                    }
                }
                Section("Sources and context") {
                    ForEach(Stats.claims) { claim in
                        VStack(alignment: .leading, spacing: Space.x1) {
                            Text(claim.text).font(JBType.headline)
                            if let url = claim.url, let destination = URL(string: url) {
                                Link(claim.source, destination: destination).font(JBType.caption)
                            } else {
                                Text(claim.source).font(JBType.caption)
                            }
                        }
                    }
                    Text("Each figure is dated and linked to its source. Recheck current figures before submission.")
                        .font(JBType.caption)
                }
                Section("Language review") {
                    Text("Hokkien, Indonesian and Filipino text remain unverified drafts. Burmese text is not included. English is the only verified UI language in this build.")
                }
            }
            .navigationTitle("About")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back") { state.route = .title }
                }
            }
        }
    }
}
