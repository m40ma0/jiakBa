import SwiftUI

struct LanguagePicker: View {
    @ObservedObject var state: GameState
    @Binding var showDraftLanguages: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                languageButton(.en)
                Button(showDraftLanguages ? "Hide drafts" : UIStrings.moreLanguagesDraft.text(state.language)) {
                    showDraftLanguages.toggle()
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
            }
            if showDraftLanguages {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        languageButton(.id, draft: true)
                        languageButton(.fil, draft: true)
                        languageButton(.my, draft: true, enabled: false)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        languageButton(.id, draft: true)
                        languageButton(.fil, draft: true)
                        languageButton(.my, draft: true, enabled: false)
                    }
                }
                Text("Draft translations are unverified. English is the only language offered as verified.")
                    .font(.caption)
                    .foregroundStyle(.white)
                Text("Burmese text is not supplied yet, so Myanmar cannot be selected in this copy.")
                    .font(.caption)
                    .foregroundStyle(.white)
            }
        }
        .padding(12)
        .background(Palette.ink.opacity(0.42), in: RoundedRectangle(cornerRadius: 16))
    }

    private func languageButton(_ lang: Lang, draft: Bool = false, enabled: Bool = true) -> some View {
        Button {
            state.save.settings.lang = lang
        } label: {
            Text(draft ? "\(lang.displayName) · draft" : lang.displayName)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .foregroundStyle(.white)
                .background(state.language == lang ? Palette.red : Palette.teal, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(enabled
            ? (draft ? "\(lang.displayName), draft translation, unverified" : lang.displayName)
            : "\(lang.displayName), unavailable because no translation text is supplied")
    }
}
