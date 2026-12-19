import SwiftUI

struct TitleView: View {
    @ObservedObject var state: GameState
    @State private var logoTaps = 0
    @State private var showDraftLanguages = false
    private var beginLabel: LText { state.save.checkpoint == nil ? UIStrings.begin : UIStrings.continueText }
    private var beginHint: String { state.save.checkpoint == nil ? "Starts Siti's first evening with Ah Ma" : "Resumes your saved story" }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [JBColor.nightSky, JBColor.teal.opacity(0.85), JBColor.surface], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                EstateSilhouette()
                    .frame(height: proxy.size.height * 0.84)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .accessibilityHidden(true)
                VStack(spacing: Space.x4) {
                    Spacer(minLength: 8)
                    Button {
                        logoTaps += 1
                        if logoTaps >= 5 && Tuning.debugEnabled { state.debugMenuVisible.toggle(); logoTaps = 0 }
                    } label: {
                        VStack(spacing: Space.x1) {
                            Text("Jiak Ba?")
                                .font(JBType.display)
                            Text("食飽未？ · Have you eaten?")
                                .font(JBType.headline)
                        }
                        .foregroundStyle(JBColor.accentInk)
                        .padding(.horizontal, Space.x6)
                        .padding(.vertical, Space.x4)
                        .background(JBColor.ink.opacity(0.88), in: RoundedRectangle(cornerRadius: Radius.xl))
                    }
                    .buttonStyle(JBButtonStyle(variant: .ghost))
                    .accessibilityLabel("Jiak Ba? Have you eaten?")
                    Text("Best with sound  ◖))")
                        .font(JBType.subheadline)
                        .foregroundStyle(JBColor.accentInk)
                        .padding(.horizontal, Space.x3)
                        .padding(.vertical, Space.x2)
                        .background(JBColor.ink.opacity(0.82), in: Capsule())

                    LanguagePicker(state: state, showDraftLanguages: $showDraftLanguages)
                        .frame(maxWidth: 420)
                    HStack(spacing: Space.x3) {
                        Button { state.begin() } label: {
                            Label(beginLabel.text(state.language), systemImage: "play.fill")
                                .frame(minWidth: 160, minHeight: 60)
                        }
                        .buttonStyle(JBButtonStyle(variant: .primary))
                        .tint(JBColor.accent)
                        .accessibilityHint(beginHint)
                        Button { state.route = .realLife } label: {
                            Label(UIStrings.realLife.text(state.language), systemImage: "rectangle.3.group")
                                .frame(minWidth: 180, minHeight: 60)
                                .foregroundStyle(JBColor.ink)
                                .background(JBColor.surface, in: RoundedRectangle(cornerRadius: Radius.md))
                                .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(JBColor.ink, lineWidth: 2))
                        }
                        .buttonStyle(JBButtonStyle(variant: .ghost))
                    }
                    HStack {
                        Button("Settings") { state.route = .settings }
                            .padding(.horizontal, Space.x4)
                            .padding(.vertical, Space.x2)
                            .background(JBColor.ink.opacity(0.82), in: Capsule())
                        Button("About") { state.route = .about }
                            .padding(.horizontal, Space.x4)
                            .padding(.vertical, Space.x2)
                            .background(JBColor.ink.opacity(0.82), in: Capsule())
                    }
                    .buttonStyle(JBButtonStyle(variant: .ghost))
                    .foregroundStyle(JBColor.accentInk)
                    if state.debugMenuVisible && Tuning.debugEnabled {
                        DebugMenu(state: state)
                    }
                    Spacer(minLength: 8)
                }
                .padding(.horizontal, Space.x6)
                .padding(.vertical, Space.x3)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear { ArtFactory.prewarm() }
    }
}

private struct EstateSilhouette: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: Space.x2) {
            ForEach(0..<10, id: \.self) { index in
                VStack(spacing: Space.x1) {
                    ForEach(0..<6, id: \.self) { floor in
                        HStack(spacing: Space.x1) {
                            ForEach(0..<2, id: \.self) { window in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill((floor + index + window).isMultiple(of: 3) ? JBColor.surfaceButter.opacity(0.85) : JBColor.surfaceSky.opacity(0.30))
                                    .frame(width: 15, height: 10)
                            }
                        }
                    }
                }
                .padding(Space.x2)
                .frame(maxHeight: CGFloat(150 + (index % 4) * 25), alignment: .bottom)
                .background(JBColor.surfaceMint.opacity(0.82), in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(JBColor.ink, lineWidth: 2))
            }
        }
        .padding(.horizontal, Space.x2)
        .opacity(0.78)
    }
}
