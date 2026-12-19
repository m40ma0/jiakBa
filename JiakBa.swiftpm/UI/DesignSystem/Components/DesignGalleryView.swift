import SwiftUI

struct DesignGalleryView: View {
    @ObservedObject var state: GameState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sheetVisible = false
    @State private var toastVisible = false
    @State private var toastID = 0
    @State private var selectedChip = true
    @State private var sealVisible = false
    @State private var progress = 2
    @State private var hudExpanded = true

    var body: some View {
        ZStack {
            JBColor.surface.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Space.x4) {
                    HStack {
                        Text("Design Gallery").font(JBType.display)
                        Spacer()
                        JBButton(variant: .secondary, action: { state.route = .title }) { Label("Back", systemImage: "chevron.left") }
                    }
                    JBCard { VStack(alignment: .leading, spacing: Space.x3) {
                        Text("Buttons and chips").font(JBType.title)
                        HStack { JBButton(variant: .primary, action: {}) { Text("Primary") }; JBButton(variant: .secondary, action: {}) { Text("Secondary") } }
                        HStack { JBButton(variant: .ghost, action: {}) { Text("Ghost") }; JBButton(variant: .danger, action: {}) { Text("Danger") } }
                        HStack { JBButton(size: .md, action: {}) { Text("Medium") }; JBButton(size: .lg, action: {}) { Text("Large") }; JBButton(size: .talkBoard, action: {}) { Text("Talk") } }
                        HStack { JBChip(title: "Token", selected: false) { selectedChip = false }; JBChip(title: "Selected", systemImage: "checkmark", selected: selectedChip) { selectedChip.toggle() }; JBChip(title: "Disabled", isEnabled: false) {} }
                    } }.jbStaggered(index: 0)
                    JBCard { VStack(alignment: .leading, spacing: Space.x3) {
                        Text("HUD and progress").font(JBType.title)
                        Toggle("Expanded", isOn: $hudExpanded).tint(JBColor.teal)
                        JBHUD(expanded: { HStack { Label("Warmth 4", systemImage: "lantern.fill"); Label("Journal", systemImage: "book.closed"); Label("Explore", systemImage: "figure.walk") } }, compact: { HStack { Image(systemName: "lantern.fill").accessibilityLabel("Warmth"); Image(systemName: "book.closed").accessibilityLabel("Journal"); Image(systemName: "figure.walk").accessibilityLabel("Explore") } })
                            .frame(maxWidth: hudExpanded ? .infinity : 270)
                        HStack { JBProgressDots(count: 5, current: progress); Button("Next") { progress = (progress + 1) % 5 }.buttonStyle(JBButtonStyle(variant: .secondary)) }
                    } }.jbStaggered(index: 1)
                    JBCard { VStack(alignment: .leading, spacing: Space.x3) {
                        Text("Story and tokens").font(JBType.title)
                        JBStoryCard(header: { Text("A story card").font(JBType.headline) }, middle: { Text("Only this middle area scrolls when the card runs short. The controls remain pinned at the bottom.") }, pinned: { HStack { JBChip(title: "Reply one") {}; JBChip(title: "Reply two") {} } }, footer: { JBButton(variant: .primary, action: {}) { Text("Continue") } })
                            .frame(height: JBLayout.storyCardMaxHeight)
                        HStack { JBTokenView(kind: .known, roman: "makan", meaning: "eat", detail: "漢字", badge: "Shared word!", accessibilityLabel: "Eat, makan"); JBTokenView(kind: .unknown, roman: "ken", blurRadius: 1.2, action: {}, accessibilityLabel: "Unknown word ken", accessibilityHint: "Tap to hear"); JBTokenView(kind: .particle, roman: "lah", accessibilityLabel: "Particle lah") }
                    } }.jbStaggered(index: 2)
                    JBCard { VStack(alignment: .leading, spacing: Space.x3) {
                        Text("Meaning cards and seal").font(JBType.title)
                        HStack { JBMeaningCard(title: "Eat", systemImage: "fork.knife"); JBMeaningCard(title: "Selected", systemImage: "hand.tap", state: .selected); JBMeaningCard(title: "Matched", systemImage: "checkmark", state: .matched); JBMeaningCard(title: "Wrong", systemImage: "arrow.uturn.backward", state: .wrong) }
                        HStack { JBSeal(hanzi: "食", visible: sealVisible); JBButton(variant: .primary, action: { withAnimation(Motion.bouncy(reduceMotion: reduceMotion)) { sealVisible.toggle() } }) { Text("Animate seal") } }
                    } }.jbStaggered(index: 3)
                    JBCard { VStack(alignment: .leading, spacing: Space.x3) {
                        Text("Sheet and toast").font(JBType.title)
                        HStack {
                            JBButton(variant: .secondary, action: { sheetVisible = true }) { Text("Show sheet") }
                            JBButton(variant: .secondary, action: { toastID += 1; toastVisible = true }) { Text("Show toast") }
                        }
                    } }.jbStaggered(index: 4)
                    Text("Semantic colours · Dynamic Type · VoiceOver labels · Reduce Motion").font(JBType.caption).foregroundStyle(JBColor.inkMuted)
                }
                .padding(Space.x4)
                .foregroundStyle(JBColor.ink)
                .frame(maxWidth: 1000)
                .frame(maxWidth: .infinity)
            }
        }
        .overlay(alignment: .top) {
            if toastVisible {
                JBToast(message: "Component toast sample \(toastID)") { toastVisible = false }
                    .padding(.top, Space.x3)
            }
        }
        .overlay {
            if sheetVisible {
                JBSheet(isPresented: $sheetVisible) {
                    VStack(alignment: .leading, spacing: Space.x3) {
                        Text("Custom bottom sheet").font(JBType.title)
                        Text("Scrim, grabber, dismiss button and drag-to-dismiss.").font(JBType.body)
                        JBButton(variant: .primary, action: { sheetVisible = false }) { Text("Done") }
                    }
                    .foregroundStyle(JBColor.ink)
                }
                .zIndex(1)
            }
        }
        .animation(Motion.gentle(reduceMotion: reduceMotion), value: toastVisible)
    }
}
