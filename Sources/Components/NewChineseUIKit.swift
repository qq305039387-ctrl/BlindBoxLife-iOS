import SwiftUI

/// 全局背景：轻潮玩白采用极简奶油白 #F6F6F4，宣纸/玄墨保留国风肌理
struct NewChinesePaperBackground: View {
    let theme: AppThemeMode

    var body: some View {
        ZStack {
            theme.bgColor.ignoresSafeArea()
            if theme == .xuanPaper {
                Image("art_xuan_paper_bg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.92)
            } else if theme == .obsidianInk {
                RadialGradient(
                    colors: [Color(red: 0.16, green: 0.14, blue: 0.13), Color(red: 0.06, green: 0.06, blue: 0.07)],
                    center: .top,
                    startRadius: 20,
                    endRadius: 520
                )
                .ignoresSafeArea()
            }
        }
    }
}

/// 岁时黄历条：轻潮玩模式呈极简圆角白胶囊，国风模式呈朱砂鎏金卷轴
struct CinnabarScrollRibbon: View {
    @EnvironmentObject var store: BlindBoxStore
    let leftTag: String
    let mainText: String
    let action: () -> Void

    private let cinnabarLight = Color(red: 0.72, green: 0.19, blue: 0.15)
    private let cinnabarDark = Color(red: 0.52, green: 0.11, blue: 0.10)
    private let gold = Color(red: 0.89, green: 0.76, blue: 0.45)

    var body: some View {
        Button(action: action) {
            if store.themeMode.isBento {
                HStack(spacing: 8) {
                    Text(leftTag)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(store.themeMode.cinnabar)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(store.themeMode.cinnabar.opacity(0.10))
                        .clipShape(Capsule())
                    Text(mainText)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(store.themeMode.primaryText)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(store.themeMode.secondaryText)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
            } else {
                HStack(spacing: 8) {
                    Circle().fill(gold).frame(width: 6, height: 6)
                    Text(leftTag).font(.system(size: 11, weight: .black, design: .serif)).foregroundStyle(gold)
                    Rectangle().fill(gold.opacity(0.45)).frame(width: 1, height: 12)
                    Text(mainText).font(.system(size: 11.5, weight: .semibold, design: .serif)).foregroundStyle(Color(red: 0.99, green: 0.95, blue: 0.88)).lineLimit(1)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold)).foregroundStyle(gold.opacity(0.9))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(LinearGradient(colors: [cinnabarLight, cinnabarDark], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(gold.opacity(0.75), lineWidth: 1.2))
                .shadow(color: cinnabarDark.opacity(0.28), radius: 8, y: 4)
            }
        }
        .buttonStyle(.plain)
    }
}

/// 微信按钮：轻潮玩模式呈薄荷绿极简大圆角按钮，国风模式呈翡翠鎏金立体按钮
struct JadeWeChatButton: View {
    @EnvironmentObject var store: BlindBoxStore
    let title: String
    let action: () -> Void

    private let jadeTop = Color(red: 0.24, green: 0.64, blue: 0.44)
    private let jadeBot = Color(red: 0.14, green: 0.47, blue: 0.31)
    private let gold = Color(red: 0.88, green: 0.76, blue: 0.48)

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "message.fill").font(.subheadline)
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: store.themeMode.isBento ? .rounded : .serif))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                store.themeMode.isBento
                ? LinearGradient(colors: [Color(red: 0.133, green: 0.773, blue: 0.369), Color(red: 0.086, green: 0.639, blue: 0.290)], startPoint: .top, endPoint: .bottom)
                : LinearGradient(colors: [jadeTop, jadeBot], startPoint: .top, endPoint: .bottom)
            )
            .clipShape(RoundedRectangle(cornerRadius: store.themeMode.isBento ? 16 : 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: store.themeMode.isBento ? 16 : 12, style: .continuous)
                    .stroke(store.themeMode.isBento ? Color.clear : gold.opacity(0.7), lineWidth: 1.2)
                    .padding(2)
            )
            .shadow(color: Color(red: 0.133, green: 0.773, blue: 0.369).opacity(0.28), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

/// 滑动启封条：轻潮玩模式呈炭黑胶囊 + 柿子橘圆形滑块；国风模式呈朱砂鎏金滑动条
struct GoldenLacquerSlider: View {
    @EnvironmentObject var store: BlindBoxStore
    @Binding var progress: CGFloat
    let promptText: String
    let draggingText: String
    let onStepTick: (Int) -> Void
    let onComplete: () -> Void

    @State private var lastStep = 0
    private let goldLight = Color(red: 0.94, green: 0.84, blue: 0.56)
    private let goldMid = Color(red: 0.80, green: 0.64, blue: 0.32)
    private let cinnabarLight = Color(red: 0.78, green: 0.24, blue: 0.18)
    private let cinnabarDark = Color(red: 0.56, green: 0.13, blue: 0.11)

    var body: some View {
        let isBento = store.themeMode.isBento
        let orangeAccent = Color(red: 1.0, green: 0.353, blue: 0.212)
        let charcoal = Color(red: 0.094, green: 0.094, blue: 0.106)

        return GeometryReader { geo in
            let knobSize: CGFloat = 48
            let maxWidth = max(1, geo.size.width - knobSize - 8)

            ZStack(alignment: .leading) {
                if isBento {
                    Capsule()
                        .fill(charcoal)
                        .shadow(color: .black.opacity(0.16), radius: 12, y: 6)

                    Capsule()
                        .fill(orangeAccent.opacity(0.92))
                        .frame(width: knobSize + 8 + maxWidth * progress, height: 56)

                    Text(progress > 0.15 ? draggingText : promptText)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.leading, 24)

                    Circle()
                        .fill(orangeAccent)
                        .frame(width: knobSize, height: knobSize)
                        .overlay(
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .black))
                                .foregroundStyle(.white)
                        )
                        .shadow(color: orangeAccent.opacity(0.4), radius: 6, y: 2)
                        .padding(4)
                        .offset(x: maxWidth * progress)
                        .gesture(dragGesture(maxWidth: maxWidth))
                } else {
                    Capsule()
                        .fill(LinearGradient(colors: [cinnabarLight, cinnabarDark], startPoint: .top, endPoint: .bottom))
                        .overlay(Capsule().stroke(LinearGradient(colors: [goldLight, goldMid], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2))
                        .shadow(color: cinnabarDark.opacity(0.32), radius: 10, y: 5)

                    Capsule()
                        .fill(LinearGradient(colors: [goldLight.opacity(0.88), goldMid.opacity(0.85)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: knobSize + 8 + maxWidth * progress, height: 56)

                    Text(progress > 0.15 ? draggingText : promptText)
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(progress > 0.45 ? Color(red: 0.28, green: 0.08, blue: 0.06) : Color(red: 0.99, green: 0.95, blue: 0.86))
                        .frame(maxWidth: .infinity)
                        .padding(.leading, 22)

                    Circle()
                        .fill(LinearGradient(colors: [Color(red: 0.99, green: 0.94, blue: 0.78), goldMid], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: knobSize, height: knobSize)
                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                        .overlay(Image(systemName: "chevron.right.2").font(.system(size: 14, weight: .black)).foregroundStyle(cinnabarDark))
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                        .padding(4)
                        .offset(x: maxWidth * progress)
                        .gesture(dragGesture(maxWidth: maxWidth))
                }
            }
        }
        .frame(height: 56)
    }

    private func dragGesture(maxWidth: CGFloat) -> some Gesture {
        DragGesture()
            .onChanged { value in
                let p = min(max(value.translation.width / maxWidth, 0), 1)
                progress = p
                let step = Int(p * 12)
                if step != lastStep {
                    lastStep = step
                    onStepTick(step)
                }
            }
            .onEnded { _ in
                if progress > 0.75 {
                    onComplete()
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                        progress = 0
                    }
                }
            }
    }
}

/// 便当盒卡片 / 新中式卡片自适应修饰器
struct OrnateCardModifier: ViewModifier {
    let theme: AppThemeMode

    func body(content: Content) -> some View {
        if theme.isBento {
            content
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.black.opacity(0.045), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.055), radius: 14, y: 6)
        } else {
            content
                .background(theme.surfaceColor.opacity(theme == .xuanPaper ? 0.94 : 0.92))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(theme.matteGold.opacity(theme == .xuanPaper ? 0.45 : 0.35), lineWidth: 1.2)
                )
                .shadow(color: Color.black.opacity(theme == .xuanPaper ? 0.08 : 0.28), radius: 12, y: 6)
        }
    }
}

extension View {
    func ornateCard(theme: AppThemeMode) -> some View {
        modifier(OrnateCardModifier(theme: theme))
    }
}

/// 动态声波条指示器（声色同频配音播报时跳动）
struct VoiceWaveBadge: View {
    let isSpeaking: Bool
    let tint: Color
    @State private var pulse = false

    var body: some View {
        HStack(spacing: 2.5) {
            ForEach(0..<3, id: \.self) { idx in
                Capsule()
                    .fill(tint)
                    .frame(width: 2.5, height: isSpeaking ? (pulse ? CGFloat(7 + idx * 4) : CGFloat(14 - idx * 3)) : 6)
                    .animation(
                        isSpeaking ? .easeInOut(duration: 0.35).repeatForever(autoreverses: true).delay(Double(idx) * 0.1) : .default,
                        value: pulse
                    )
            }
        }
        .frame(height: 15)
        .onAppear { pulse = true }
    }
}
