import SwiftUI

struct EarView: View {
    @ObservedObject var state: GameState
    @StateObject private var ear = EarService()
    @State private var explainMicrophone = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("The Ear").font(.largeTitle.bold())
            Text("On-device listening. Audio stays on this device.").font(.subheadline)
            HStack(spacing: 12) {
                Image(systemName: "waveform.path").font(.system(size: 36))
                    .accessibilityHidden(true)
                Text("Bundled clip: Ah Ma calling from the bedroom")
            }
            .frame(maxWidth: .infinity, minHeight: 70)
            .padding(12)
            .background(Palette.sky, in: RoundedRectangle(cornerRadius: 15))
            Button("Analyze bundled clip") { ear.analyzeBundledPrologue() }
                .buttonStyle(.borderedProminent)
                .accessibilityHint("Shows real model outputs or an honest model-missing state")
            Button("Listen live") { explainMicrophone = true }
                .buttonStyle(.bordered)
                .disabled(ear.isListening)
            if ear.isListening {
                Button("Stop listening") { ear.stopLiveListening() }.buttonStyle(.bordered)
            }
            statusView
            Text("The app recognizes only the family-trained classes in its installed model. It is not a Hokkien translator.")
                .font(.caption)
            Text(UIStrings.privateDevice.text(state.language)).font(.caption.weight(.semibold))
        }
        .padding(20)
        .foregroundStyle(Palette.ink)
        .background(Palette.paper.ignoresSafeArea())
        .onAppear { ear.checkAvailability() }
        .onDisappear { if ear.isListening { ear.stopLiveListening() } }
        .alert("Before using the microphone", isPresented: $explainMicrophone) {
            Button("Cancel", role: .cancel) { }
            Button("Continue") { ear.requestLiveListening() }
        } message: {
            Text("Jiak Ba? listens only while you press Listen or Record. Audio is analyzed on this device and is not uploaded.")
        }
    }

    @ViewBuilder private var statusView: some View {
        switch ear.status {
        case .idle:
            Text("Ready. The Prologue does not request microphone access.").font(.subheadline)
        case .analyzing:
            ProgressView("Analyzing audio on this device")
        case let .result(values):
            resultList(values, title: "Model output")
            if confirmableCount(values) > 0 {
                Button("Add confirmed word cards to Journal (\(confirmableCount(values)))") {
                    state.confirmEarPredictions(values)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityHint("Adds only family-model labels at 60 percent confidence or higher")
            }
        case let .unsure(values):
            VStack(alignment: .leading) {
                Text(UIStrings.notSure.text(state.language)).font(.headline)
                resultList(values, title: "Top labels")
                if confirmableCount(values) > 0 {
                    Button("Add a candidate word card to Journal") {
                        state.confirmEarPredictions(values)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityHint("Adds only family-model labels at 60 percent confidence or higher")
                }
            }
        case .modelMissing:
            Label(UIStrings.modelMissing.text(state.language), systemImage: "waveform.slash")
                .font(.headline)
                .foregroundStyle(Palette.rust)
            Text("No result was generated. Add AhMaEar.mlmodelbin and the bundled family clip to enable analysis.")
                .font(.subheadline)
        case .micDenied:
            Text("Microphone access was denied. Use a bundled recording or update access in Settings.")
                .font(.subheadline)
        case .micUnavailable:
            Text("No microphone available").font(.subheadline)
        case let .failure(message):
            Text("Analysis could not start: \(message)").font(.subheadline)
        case .listening:
            VStack(alignment: .leading) {
                Label("Listening live", systemImage: "waveform")
            }
        }
    }

    private func resultList(_ values: [EarPrediction], title: String) -> some View {
        let summary = summarized(values)
        return VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text("Highest confidence across analysis windows")
                .font(.caption)
                .foregroundStyle(Palette.ink.opacity(0.72))
            ForEach(summary) { value in
                HStack {
                    Text("\(value.source) · \(value.label)")
                    Spacer()
                    Text(value.confidence, format: .percent.precision(.fractionLength(0)))
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(12)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
    }

    private func summarized(_ values: [EarPrediction]) -> [EarPrediction] {
        Dictionary(grouping: values, by: { "\($0.source)|\($0.label)" }).values.compactMap { group in
            group.max(by: { $0.confidence < $1.confidence })
        }
        .sorted { $0.confidence > $1.confidence }
    }

    private func confirmableCount(_ values: [EarPrediction]) -> Int {
        Set(values.filter { $0.source == "Family model" && $0.confidence >= 0.6 }
            .compactMap { prediction in Words.all.first(where: { $0.earClass == prediction.label })?.id }).count
    }
}
