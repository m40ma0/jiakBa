import SwiftUI

struct JBStoryCard<Header: View, Middle: View, Pinned: View, Footer: View>: View {
    @ViewBuilder let header: Header
    @ViewBuilder let middle: Middle
    @ViewBuilder let pinned: Pinned
    @ViewBuilder let footer: Footer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(@ViewBuilder header: () -> Header, @ViewBuilder middle: () -> Middle, @ViewBuilder pinned: () -> Pinned, @ViewBuilder footer: () -> Footer) {
        self.header = header()
        self.middle = middle()
        self.pinned = pinned()
        self.footer = footer()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.x2) {
            header
            ScrollView(.vertical) { middle }
                .scrollIndicators(.hidden)
                .frame(maxHeight: .infinity)
            pinned
            footer
        }
        .jbCard(surface: JBColor.surface)
        .frame(maxWidth: JBLayout.storyCardMaxWidth)
        .frame(maxHeight: JBLayout.storyCardMaxHeight)
        .transition(Motion.overlayTransition(reduceMotion: reduceMotion))
        .accessibilityElement(children: .contain)
    }
}

struct JBTokenView: View {
    enum Kind: Equatable { case known, unknown, particle }

    let kind: Kind
    let roman: String
    var meaning: String?
    var detail: String?
    var badge: String?
    var blurRadius: CGFloat = 6
    var revealIndex = 0
    var action: () -> Void = {}
    var accessibilityLabel: String
    var accessibilityHint: String = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if kind == .particle {
                Text(roman).font(JBType.body)
            } else {
                Button(action: action) {
                    tokenContent
                }
                .buttonStyle(JBButtonStyle(variant: .ghost, size: .md))
                .accessibilityLabel(accessibilityLabel)
                .accessibilityHint(accessibilityHint)
            }
        }
    }

    private var tokenContent: some View {
        VStack(spacing: Space.x1) {
            if kind == .known, let meaning {
                Text(meaning).font(JBType.headline)
                Text(roman).font(JBType.caption)
            } else {
                Text(roman)
                    .font(JBType.hokkien)
                    .blur(radius: kind == .unknown ? blurRadius : 0)
                    .scaleEffect(kind == .unknown ? 0.9 : 1)
            }
            if let detail { Text(detail).font(JBType.micro) }
            if let badge {
                JBChip(title: badge, systemImage: "sparkles", selected: true)
            }
        }
        .padding(Space.x2)
        .foregroundStyle(JBColor.ink)
        .background(kind == .known ? JBColor.surfaceMint : JBColor.surfaceButter, in: RoundedRectangle(cornerRadius: Radius.sm))
        .animation(Motion.gentle(reduceMotion: reduceMotion).delay(Double(max(0, revealIndex)) * 0.08), value: kind)
    }
}

struct JBMeaningCard: View {
    enum State: Equatable { case neutral, selected, matched, wrong }

    let title: String
    let systemImage: String
    var state: State = .neutral
    var action: () -> Void = {}
    var accessibilityHint: String = ""
    var size: JBButtonSize = .md

    private var stateLabel: String {
        switch state {
        case .neutral: "Meaning card"
        case .selected: "Selected"
        case .matched: "Matched"
        case .wrong: "Try another card"
        }
    }

    private var stateIcon: String {
        switch state {
        case .neutral: "circle"
        case .selected: "checkmark.circle.fill"
        case .matched: "checkmark.seal.fill"
        case .wrong: "arrow.uturn.backward.circle.fill"
        }
    }

    private var cardColor: Color {
        switch state {
        case .neutral: JBColor.surfaceRaised
        case .selected: JBColor.surfaceButter
        case .matched: JBColor.surfaceMint
        case .wrong: JBColor.surfacePeach
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: Space.x2) {
                Image(systemName: systemImage).font(JBType.hanzi).accessibilityHidden(true)
                Text(title).font(JBType.bodyEmphasis).multilineTextAlignment(.center)
                Label(stateLabel, systemImage: stateIcon).font(JBType.micro)
            }
            .frame(maxWidth: .infinity, minHeight: size.minHeight)
            .padding(Space.x2)
            .background(cardColor, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.md, style: .continuous).stroke(JBColor.ink.opacity(0.35), lineWidth: state == .selected ? 2 : 1))
        }
        .buttonStyle(JBButtonStyle(variant: .ghost, size: size))
        .accessibilityLabel("\(stateLabel): \(title)")
        .accessibilityHint(accessibilityHint)
    }
}

struct JBSeal: View {
    let hanzi: String
    var visible = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dustExpanded = false
    @State private var wobbleAngle: Double = 0

    var body: some View {
        ZStack {
            ForEach(0..<10, id: \.self) { index in
                let angle = Double(index) * .pi * 2 / 10
                Circle()
                    .fill(JBColor.accentRust)
                    .frame(width: index.isMultiple(of: 3) ? Space.x1 : Space.x1 / 2)
                    .offset(x: dustExpanded ? cos(angle) * Space.x8 : 0, y: dustExpanded ? sin(angle) * Space.x8 : 0)
                    .opacity(dustExpanded ? 0 : 0.85)
                    .scaleEffect(dustExpanded ? 0.6 : 0.3)
                    .animation(Motion.bouncy(reduceMotion: reduceMotion).delay(Double(index % 3) * 0.02), value: dustExpanded)
                    .accessibilityHidden(true)
            }
            VStack(spacing: Space.x1) {
                Text(hanzi).font(JBType.hanzi)
                Text("SEALED").font(JBType.microEmphasis).tracking(Space.x1 / 2)
            }
            .foregroundStyle(JBColor.ink)
            .padding(Space.x3)
            .overlay(RoundedRectangle(cornerRadius: Radius.sm).stroke(JBColor.accent, lineWidth: 3))
            .rotationEffect(.degrees(reduceMotion ? 0 : wobbleAngle))
            .scaleEffect(visible ? 1 : 1.6)
            .opacity(visible ? 1 : 0)
        }
        .animation(Motion.bouncy(reduceMotion: reduceMotion), value: visible)
        .onAppear { if visible { animateImpact() } }
        .onChange(of: visible) { wasVisible, isVisible in if isVisible && !wasVisible { animateImpact() } }
        .accessibilityLabel("Journal page sealed")
    }

    private func animateImpact() {
        Haptics.medium()
        withAnimation(Motion.bouncy(reduceMotion: reduceMotion)) { dustExpanded = true }
        guard !reduceMotion else { return }
        Task { @MainActor in
            withAnimation(Motion.bouncy(reduceMotion: reduceMotion)) { wobbleAngle = -11 }
            try? await Task.sleep(for: .milliseconds(55))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.snappy(reduceMotion: reduceMotion)) { wobbleAngle = 6 }
            try? await Task.sleep(for: .milliseconds(55))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.snappy(reduceMotion: reduceMotion)) { wobbleAngle = -2 }
            try? await Task.sleep(for: .milliseconds(55))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.snappy(reduceMotion: reduceMotion)) { wobbleAngle = 0 }
            try? await Task.sleep(for: .milliseconds(480))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.fade(reduceMotion: reduceMotion)) { dustExpanded = false }
        }
    }
}

private struct JBStaggeredAppearance: ViewModifier {
    let index: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .offset(y: reduceMotion || appeared ? 0 : Space.x4)
            .opacity(appeared ? 1 : 0)
            .animation(Motion.stagger(index, reduceMotion: reduceMotion), value: appeared)
            .onAppear { appeared = true }
    }
}

extension View {
    func jbStaggered(index: Int) -> some View { modifier(JBStaggeredAppearance(index: index)) }
}

struct JBProgressDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: Space.x2) {
            ForEach(0..<max(0, count), id: \.self) { index in
                Circle()
                    .fill(index == current ? JBColor.accent : JBColor.surfaceSunken)
                    .frame(width: Space.x2, height: Space.x2)
                    .overlay(Circle().stroke(JBColor.ink.opacity(0.4), lineWidth: 1))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Story progress")
        .accessibilityValue("Step \(current + 1) of \(count)")
    }
}
