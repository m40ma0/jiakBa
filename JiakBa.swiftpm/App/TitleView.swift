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
                LinearGradient(colors: [Palette.night, Palette.teal.opacity(0.85), Palette.paper], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                EstateSilhouette()
                    .frame(height: proxy.size.height * 0.84)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .accessibilityHidden(true)
                VStack(spacing: 14) {
                    Spacer(minLength: 8)
                    Button {
                        logoTaps += 1
                        if logoTaps >= 5 && Tuning.debugEnabled { state.debugMenuVisible.toggle(); logoTaps = 0 }
                    } label: {
                        VStack(spacing: 4) {
                            Text("Jiak Ba?")
                                .font(.system(size: min(proxy.size.width * 0.075, 62), weight: .black, design: .rounded))
                            Text("食飽未？ · Have you eaten?")
                                .font(.title3.weight(.semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .background(Palette.ink.opacity(0.88), in: RoundedRectangle(cornerRadius: 22))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Jiak Ba? Have you eaten?")
                    Text("Best with sound  ◖))")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Palette.ink.opacity(0.82), in: Capsule())

                    LanguagePicker(state: state, showDraftLanguages: $showDraftLanguages)
                        .frame(maxWidth: 420)
                    HStack(spacing: 12) {
                        Button { state.begin() } label: {
                            Label(beginLabel.text(state.language), systemImage: "play.fill")
                                .frame(minWidth: 160, minHeight: 60)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.red)
                        .accessibilityHint(beginHint)
                        Button { state.route = .realLife } label: {
                            Label(UIStrings.realLife.text(state.language), systemImage: "rectangle.3.group")
                                .frame(minWidth: 180, minHeight: 60)
                                .foregroundStyle(Palette.ink)
                                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Palette.ink, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                    HStack {
                        Button("Settings") { state.route = .settings }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Palette.ink.opacity(0.82), in: Capsule())
                        Button("About") { state.route = .about }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Palette.ink.opacity(0.82), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    if state.debugMenuVisible && Tuning.debugEnabled {
                        DebugMenu(state: state)
                    }
                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear { ArtFactory.prewarm() }
    }
}

private struct EstateSilhouette: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(0..<10, id: \.self) { index in
                VStack(spacing: 3) {
                    ForEach(0..<6, id: \.self) { floor in
                        HStack(spacing: 3) {
                            ForEach(0..<2, id: \.self) { window in
                                RoundedRectangle(cornerRadius: 2)
                                    .fill((floor + index + window).isMultiple(of: 3) ? Palette.butter.opacity(0.85) : Palette.sky.opacity(0.30))
                                    .frame(width: 15, height: 10)
                            }
                        }
                    }
                }
                .padding(8)
                .frame(maxHeight: CGFloat(150 + (index % 4) * 25), alignment: .bottom)
                .background(Palette.mint.opacity(0.82), in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Palette.ink, lineWidth: 2))
            }
        }
        .padding(.horizontal, 6)
        .opacity(0.78)
    }
}
