import SwiftUI

struct JBCard<Content: View>: View {
    var surface: Color = JBColor.surfaceRaised
    var elevation: JBShadow = Elevation.md
    @ViewBuilder var content: Content

    init(surface: Color = JBColor.surfaceRaised, elevation: JBShadow = Elevation.md, @ViewBuilder content: () -> Content) {
        self.surface = surface
        self.elevation = elevation
        self.content = content()
    }

    var body: some View {
        content
            .padding(Space.x4)
            .foregroundStyle(JBColor.ink)
            .background(surface, in: RoundedRectangle(cornerRadius: Radius.xl, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.xl, style: .continuous).stroke(JBColor.outline, lineWidth: 1))
            .shadow(color: JBColor.ink.opacity(elevation.colorOpacity), radius: elevation.blur, x: 0, y: elevation.verticalOffset)
    }
}

private struct JBCardSurface: ViewModifier {
    var surface: Color
    var cornerRadius: CGFloat
    var elevation: JBShadow

    func body(content: Content) -> some View {
        content
            .foregroundStyle(JBColor.ink)
            .padding(Space.x4)
            .background(surface, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).stroke(JBColor.outline, lineWidth: 1))
            .shadow(color: JBColor.ink.opacity(elevation.colorOpacity), radius: elevation.blur, x: 0, y: elevation.verticalOffset)
    }
}

extension View {
    func jbCard(surface: Color = JBColor.surfaceRaised, radius: CGFloat = Radius.xl, elevation: JBShadow = Elevation.md) -> some View {
        modifier(JBCardSurface(surface: surface, cornerRadius: radius, elevation: elevation))
    }
}

enum JBButtonVariant: Equatable {
    case primary, secondary, ghost, danger

    var foreground: Color {
        switch self {
        case .primary, .danger: JBColor.accentInk
        case .secondary, .ghost: JBColor.ink
        }
    }

    var background: Color {
        switch self {
        case .primary, .danger: JBColor.accent
        case .secondary: JBColor.surfaceRaised
        case .ghost: .clear
        }
    }

    var pressedBackground: Color {
        switch self {
        case .primary, .danger: JBColor.accentPressed
        case .secondary: JBColor.surfaceSunken
        case .ghost: JBColor.ink.opacity(0.08)
        }
    }
}

enum JBButtonSize {
    case md, lg, talkBoard

    var minHeight: CGFloat {
        switch self {
        case .md: JBLayout.minimumTapTarget
        case .lg: JBLayout.largeTapTarget
        case .talkBoard: JBLayout.talkBoardTapTarget
        }
    }

    var padding: CGFloat {
        switch self {
        case .md: Space.x3
        case .lg: Space.x4
        case .talkBoard: Space.x6
        }
    }
}

struct JBButtonStyle: ButtonStyle {
    var variant: JBButtonVariant = .secondary
    var size: JBButtonSize = .md
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(JBType.bodyEmphasis)
            .foregroundStyle(variant.foreground)
            .padding(.horizontal, size.padding)
            .frame(minHeight: size.minHeight)
            .background(
                configuration.isPressed ? variant.pressedBackground : variant.background,
                in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
            )
            .overlay(RoundedRectangle(cornerRadius: Radius.md, style: .continuous).stroke(JBColor.outline, lineWidth: variant == .ghost ? 0 : 1))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .opacity(configuration.isPressed && reduceMotion ? 0.82 : 1)
            .animation(reduceMotion ? .easeOut(duration: 0.15) : .easeOut(duration: 0.05), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { wasPressed, isPressed in
                if isPressed && !wasPressed { Haptics.light() }
            }
    }
}

struct JBButton<Label: View>: View {
    let action: () -> Void
    var variant: JBButtonVariant = .secondary
    var size: JBButtonSize = .md
    @ViewBuilder let label: Label

    init(variant: JBButtonVariant = .secondary, size: JBButtonSize = .md, action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action
        self.variant = variant
        self.size = size
        self.label = label()
    }

    var body: some View {
        Button(action: action) { label }
            .buttonStyle(JBButtonStyle(variant: variant, size: size))
    }
}

struct JBChip: View {
    let title: String
    var systemImage: String?
    var selected = false
    var isEnabled = true
    var action: (() -> Void)?

    @ViewBuilder private var chipLabel: some View {
        HStack(spacing: Space.x1) {
            if let systemImage { Image(systemName: systemImage).accessibilityHidden(true) }
            Text(title).font(JBType.captionEmphasis)
        }
        .padding(.horizontal, Space.x3)
        .padding(.vertical, Space.x2)
        .foregroundStyle(selected ? JBColor.accentInk : JBColor.ink)
        .background(selected ? JBColor.teal : JBColor.surfaceSunken.opacity(0.55), in: Capsule())
        .overlay(Capsule().stroke(JBColor.outline, lineWidth: 1))
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    var body: some View {
        if let action {
            Button(action: action) { chipLabel }
                .buttonStyle(JBButtonStyle(variant: .ghost, size: .md))
                .disabled(!isEnabled)
        } else {
            chipLabel
        }
    }
}

struct JBSheet<Content: View>: View {
    @Binding var isPresented: Bool
    var onDismiss: () -> Void
    @ViewBuilder let content: Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dragOffset: CGFloat = 0

    init(isPresented: Binding<Bool>, onDismiss: @escaping () -> Void = {}, @ViewBuilder content: () -> Content) {
        _isPresented = isPresented
        self.onDismiss = onDismiss
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                JBColor.scrim
                    .ignoresSafeArea()
                    .onTapGesture(perform: dismiss)
                    .accessibilityHidden(true)
                VStack(spacing: Space.x2) {
                    Button(action: dismiss) {
                        VStack(spacing: Space.x2) {
                            Capsule().fill(JBColor.inkMuted.opacity(0.5)).frame(width: Space.x8, height: Space.x1)
                            Text("Dismiss panel").font(JBType.micro).foregroundStyle(JBColor.inkMuted)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, Space.x2)
                    }
                    .buttonStyle(JBButtonStyle(variant: .ghost))
                    .accessibilityLabel("Dismiss panel")
                    .gesture(
                        DragGesture(minimumDistance: Space.x2)
                            .onChanged { value in dragOffset = max(0, value.translation.height) }
                            .onEnded { value in
                                if value.translation.height > Space.x8 { dismiss() }
                                else { withAnimation(Motion.snappy(reduceMotion: reduceMotion)) { dragOffset = 0 } }
                            }
                    )
                    content
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(.horizontal, Space.x4)
                .padding(.bottom, Space.x4)
                .frame(maxWidth: .infinity)
                .frame(maxHeight: proxy.size.height * 0.92)
                .background(JBColor.surface, in: UnevenRoundedRectangle(topLeadingRadius: Radius.xl, topTrailingRadius: Radius.xl))
                .shadow(color: JBColor.ink.opacity(Elevation.lg.colorOpacity), radius: Elevation.lg.blur, x: 0, y: -Elevation.lg.verticalOffset)
                .offset(y: max(0, dragOffset))
            }
        }
        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
        .accessibilityElement(children: .contain)
    }

    private func dismiss() {
        guard isPresented else { return }
        isPresented = false
        onDismiss()
    }
}

struct JBToast: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        Label(message, systemImage: "info.circle.fill")
            .font(JBType.headline)
            .padding(.horizontal, Space.x6)
            .padding(.vertical, Space.x3)
            .foregroundStyle(JBColor.accentInk)
            .background(JBColor.ink, in: Capsule())
            .accessibilityAddTraits(.updatesFrequently)
            .transition(.move(edge: .top).combined(with: .opacity))
            .task(id: message) {
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                onDismiss()
            }
    }
}

struct JBHUD<Expanded: View, Compact: View>: View {
    @ViewBuilder let expanded: Expanded
    @ViewBuilder let compact: Compact

    init(@ViewBuilder expanded: () -> Expanded, @ViewBuilder compact: () -> Compact) {
        self.expanded = expanded()
        self.compact = compact()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            makeBar { expanded }
            makeBar { compact }
        }
    }

    private func makeBar<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .font(JBType.captionEmphasis)
            .padding(Space.x2)
            .foregroundStyle(JBColor.ink)
            .tint(JBColor.ink)
            .background(JBColor.surfaceRaised, in: Capsule())
            .overlay(Capsule().stroke(JBColor.outline, lineWidth: 1))
            .shadow(color: JBColor.ink.opacity(Elevation.sm.colorOpacity), radius: Elevation.sm.blur, x: 0, y: Elevation.sm.verticalOffset)
            .fixedSize(horizontal: true, vertical: true)
    }
}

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
        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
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

    var body: some View {
        VStack(spacing: Space.x1) {
            Text(hanzi).font(JBType.hanzi)
            Text("SEALED").font(JBType.micro).tracking(Space.x1 / 2)
        }
        .foregroundStyle(JBColor.ink)
        .padding(Space.x3)
        .overlay(RoundedRectangle(cornerRadius: Radius.sm).stroke(JBColor.accent, lineWidth: 3))
        .rotationEffect(.degrees(-11))
        .scaleEffect(visible ? 1 : 1.6)
        .opacity(visible ? 1 : 0)
        .animation(.spring(response: 0.45, dampingFraction: 0.65), value: visible)
        .accessibilityLabel("Journal page sealed")
    }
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
