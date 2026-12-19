import SwiftUI

struct LanguagePicker: View {
    @ObservedObject var state: GameState
    @Binding var showDraftLanguages: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x2) {
            HStack(spacing: Space.x2) {
                languageButton(.en)
                Button(showDraftLanguages ? "Hide drafts" : UIStrings.moreLanguagesDraft.text(state.language)) {
                    showDraftLanguages.toggle()
                }
                .font(JBType.captionEmphasis)
                .foregroundStyle(JBColor.accentInk)
            }
            if showDraftLanguages {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Space.x2) {
                        languageButton(.id, draft: true)
                        languageButton(.fil, draft: true)
                        languageButton(.my, draft: true, enabled: false)
                    }
                    VStack(alignment: .leading, spacing: Space.x2) {
                        languageButton(.id, draft: true)
                        languageButton(.fil, draft: true)
                        languageButton(.my, draft: true, enabled: false)
                    }
                }
                Text("Draft translations are unverified. English is the only language offered as verified.")
                    .font(JBType.caption)
                    .foregroundStyle(JBColor.accentInk)
                Text("Burmese text is not supplied yet, so Myanmar cannot be selected in this copy.")
                    .font(JBType.caption)
                    .foregroundStyle(JBColor.accentInk)
            }
        }
        .padding(Space.x3)
        .background(JBColor.ink.opacity(0.94), in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    private func languageButton(_ lang: Lang, draft: Bool = false, enabled: Bool = true) -> some View {
        Button {
            state.save.settings.lang = lang
        } label: {
            Text(draft ? "\(lang.displayName) · draft" : lang.displayName)
                .font(JBType.subheadlineEmphasis)
                .padding(.horizontal, Space.x3)
                .padding(.vertical, Space.x2)
                .foregroundStyle(JBColor.accentInk)
                .background(state.language == lang ? JBColor.accent : JBColor.teal, in: Capsule())
        }
        .buttonStyle(JBButtonStyle(variant: .ghost))
        .disabled(!enabled)
        .accessibilityLabel(enabled
            ? (draft ? "\(lang.displayName), draft translation, unverified" : lang.displayName)
            : "\(lang.displayName), unavailable because no translation text is supplied")
    }
}
