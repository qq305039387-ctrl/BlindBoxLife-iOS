import SwiftUI
import UIKit

struct AlmanacFortuneView: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss

    @State private var scratchProgress: CGFloat = 0
    @State private var isRevealed = false
    @State private var activeBlessing: FortuneBlessing = FortuneBlessing.allBlessings[0]
    @State private var recipientName: String = ""
    @State private var showGiftInput = false
    @State private var savedToast = ""
    @State private var cachedCardImage: UIImage?
    @State private var confettiTrigger = false

    private var theme: AppThemeMode { store.themeMode }
    private let lunar = LunarAlmanacInfo.today()

    var body: some View {
        NavigationStack {
            ZStack {
                theme.bgColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        // 上半区：新中式万年历黄历卡片
                        almanacCard

                        // 下半区：今日气运电子御守（刮金箔/摇签）
                        if isRevealed {
                            revealedBlessingStage
                        } else {
                            unopenedBlessingStage
                        }
                    }
                    .padding(.vertical, 14)
                }

                ConfettiBurstView(trigger: confettiTrigger)
            }
            .navigationTitle("万年历 · 今日气运")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .onAppear {
                if store.hasDrawnTodayBlessing, let saved = store.todayBlessing {
                    activeBlessing = saved
                    isRevealed = true
                    updateCachedBlessingImage()
                }
            }
            .onShake {
                if !isRevealed { revealRandomBlessing() }
            }
            .alert("送给谁这份气运御守？", isPresented: $showGiftInput) {
                TextField("输入称呼（如：爸妈 / 老陈 / 宝贝）", text: $recipientName)
                Button("取消", role: .cancel) {}
                Button("印上御守") { updateCachedBlessingImage() }
            }
        }
    }

    // MARK: - 中式万年历卡片
    private var almanacCard: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(lunar.gregorianDateText) · \(lunar.weekdayText)")
                        .font(.caption.bold())
                        .foregroundStyle(theme.secondaryText)
                    Text("\(lunar.lunarYearGanZhi) \(lunar.lunarMonthDay)")
                        .font(.system(size: 22, weight: .black, design: .serif))
                        .foregroundStyle(theme.primaryText)
                }
                Spacer()
                Text(lunar.solarTermHint)
                    .font(.caption2.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(theme.cinnabar)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }

            Divider().overlay(theme.hairlineBorder)

            HStack(spacing: 14) {
                HStack(spacing: 6) {
                    Text("宜")
                        .font(.caption.weight(.black))
                        .frame(width: 24, height: 24)
                        .background(theme.celadon)
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                    Text(lunar.yiList.joined(separator: " · "))
                        .font(.caption.bold())
                        .foregroundStyle(theme.primaryText)
                        .lineLimit(1)
                }
                Spacer()
            }

            HStack(spacing: 14) {
                HStack(spacing: 6) {
                    Text("忌")
                        .font(.caption.weight(.black))
                        .frame(width: 24, height: 24)
                        .background(theme.cinnabar)
                        .foregroundStyle(.white)
                        .clipShape(Circle())
                    Text(lunar.jiList.joined(separator: " · "))
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
            }

            // 吉神方位指南
            HStack {
                Label("财神\(lunar.wealthDirection)", systemImage: "yensign.circle.fill")
                Spacer()
                Label("喜神\(lunar.joyDirection)", systemImage: "heart.circle.fill")
                Spacer()
                Label("福神\(lunar.fortuneDirection)", systemImage: "sparkles")
            }
            .font(.caption2.bold())
            .foregroundStyle(theme.matteGold)
            .padding(.top, 4)
        }
        .padding(18)
        .background(theme.surfaceColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(theme.hairlineBorder, lineWidth: 1.2)
        )
        .padding(.horizontal, 20)
    }

    private var unopenedBlessingStage: some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(LinearGradient(colors: [theme.cinnabar, Color(red: 0.48, green: 0.11, blue: 0.12)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 256, height: 320)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(theme.matteGold.opacity(0.65), lineWidth: 1.5)
                            .padding(10)
                    )

                VStack(spacing: 16) {
                    Text("今日气运 · 八大守护")
                        .font(.caption.bold())
                        .foregroundStyle(theme.matteGold)
                    Image("art_omamori_daji")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 126, height: 126)
                        .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
                    Text("诚心求签")
                        .font(.system(size: 28, weight: .black, design: .serif))
                        .foregroundStyle(.white)
                    Text("财神 · 幸运女神 · 丘比特 · 月老\n挡煞 · 祛霉运 · 思亲 · 文昌")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)

                    GeometryReader { geo in
                        let maxW = geo.size.width - 44
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.black.opacity(0.32)).frame(height: 44)
                            Capsule().fill(theme.matteGold).frame(width: 44 + maxW * scratchProgress, height: 44)
                            Text("右滑刮开烫金封条").font(.caption.bold()).foregroundStyle(.white).frame(maxWidth: .infinity)
                            Circle().fill(Color.white).frame(width: 36, height: 36)
                                .overlay(Image(systemName: "hand.draw.fill").font(.caption).foregroundStyle(.black))
                                .padding(4)
                                .offset(x: maxW * scratchProgress)
                                .gesture(
                                    DragGesture()
                                        .onChanged { val in
                                            scratchProgress = min(max(val.translation.width / maxW, 0), 1)
                                            if Int(scratchProgress * 10) % 2 == 0 { SoundEngine.shared.playTearTick() }
                                        }
                                        .onEnded { _ in
                                            if scratchProgress > 0.72 { revealRandomBlessing() }
                                            else { withAnimation(.spring()) { scratchProgress = 0 } }
                                        }
                                )
                        }
                    }
                    .frame(height: 44)
                    .padding(.horizontal, 22)
                }
                .frame(width: 256, height: 320)
            }

            Button { revealRandomBlessing() } label: {
                Label("一键求取今日气运", systemImage: "wand.and.stars")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(theme.primaryText)
                    .foregroundStyle(theme.bgColor)
                    .clipShape(Capsule())
            }
        }
    }

    private var revealedBlessingStage: some View {
        VStack(spacing: 16) {
            blessingCardPoster.padding(.horizontal, 24)

            HStack(spacing: 10) {
                Image(systemName: "bolt.circle.fill").font(.title3).foregroundStyle(activeBlessing.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日开盒气运加成已生效").font(.caption2.bold()).foregroundStyle(theme.secondaryText)
                    Text(activeBlessing.buffTitle).font(.caption.bold()).foregroundStyle(theme.primaryText)
                }
                Spacer()
            }
            .padding(14)
            .background(theme.surfaceColor)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(theme.hairlineBorder, lineWidth: 1))
            .padding(.horizontal, 20)

            // 微信/抖音/壁纸一键直发
            HStack(spacing: 8) {
                Button { showGiftInput = true } label: {
                    Label("署名赠友", systemImage: "heart.text.square")
                        .font(.caption2.bold())
                        .padding(.horizontal, 12).padding(.vertical, 11)
                        .background(theme.surfaceColor).foregroundStyle(theme.primaryText)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                }

                Button { saveBlessingWallpaper() } label: {
                    Label("存壁纸", systemImage: "square.and.arrow.down")
                        .font(.caption2.bold())
                        .frame(maxWidth: .infinity).padding(.vertical, 11)
                        .background(theme.primaryText).foregroundStyle(theme.bgColor)
                        .clipShape(Capsule())
                }

                Button {
                    saveBlessingWallpaper()
                    let opened = SocialBridge.openWeChat(copyText: "【\(lunar.lunarMonthDay) · 赠你一份\(activeBlessing.deityName)御守】\(activeBlessing.mantra)")
                    savedToast = opened ? "祝福已复制并保存壁纸，正在前往微信！" : "祝福文案与壁纸已保存，请打开微信发送！"
                } label: {
                    Label("发微信", systemImage: "message.fill")
                        .font(.caption2.bold())
                        .padding(.horizontal, 14).padding(.vertical, 11)
                        .background(Color(red: 0.14, green: 0.62, blue: 0.34)).foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(FortuneBlessing.allBlessings) { b in
                        Button {
                            activeBlessing = b
                            SoundEngine.shared.playBlessingBell()
                            updateCachedBlessingImage()
                        } label: {
                            Text(b.deityName)
                                .font(.caption2.bold())
                                .padding(.horizontal, 11).padding(.vertical, 7)
                                .background(activeBlessing.id == b.id ? b.accentColor : theme.surfaceColor)
                                .foregroundStyle(activeBlessing.id == b.id ? .white : theme.primaryText)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            if !savedToast.isEmpty {
                Text(savedToast).font(.caption.bold()).foregroundStyle(theme.cinnabar)
            }
        }
    }

    private var blessingCardPoster: some View {
        let imperialRed = Color(red: 0.61, green: 0.14, blue: 0.13)
        let gold = Color(red: 0.89, green: 0.76, blue: 0.44)
        let xuanPaper = Color(red: 0.96, green: 0.93, blue: 0.87)
        let inkDark = Color(red: 0.15, green: 0.12, blue: 0.11)
        let lunarDayShort = String(lunar.lunarMonthDay.suffix(2))

        return VStack(spacing: 0) {
            // 顶部朱砂鎏金匾额
            VStack(spacing: 6) {
                HStack {
                    Text(recipientName.isEmpty ? "盲盒契约 · 岁时万年历" : "赠\(recipientName) · 岁时万年历")
                        .font(.system(size: 18, weight: .black, design: .serif))
                        .foregroundStyle(gold)
                    Spacer()
                    VStack(spacing: 0) {
                        HStack(spacing: 1) { Text("迎"); Text("祥") }
                        HStack(spacing: 1) { Text("纳"); Text("福") }
                    }
                    .font(.system(size: 8.5, weight: .bold, design: .serif))
                    .foregroundStyle(gold)
                    .padding(3)
                    .overlay(Rectangle().stroke(gold.opacity(0.8), lineWidth: 1))
                }

                HStack {
                    Text("\(lunar.lunarYearGanZhi) · \(lunar.lunarMonthDay) | \(lunar.solarTermHint)")
                        .font(.system(size: 10, weight: .medium, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.94, blue: 0.84))
                    Spacer()
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(imperialRed)

            // 中央宣纸黄历主画幅
            VStack(spacing: 12) {
                // 日期大字 + 宜忌栏
                HStack(alignment: .center, spacing: 14) {
                    Text(lunarDayShort)
                        .font(.system(size: 40, weight: .black, design: .serif))
                        .foregroundStyle(imperialRed)
                        .frame(width: 88)

                    Rectangle().fill(gold.opacity(0.6)).frame(width: 1, height: 48)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("宜：\(lunar.yiList.joined(separator: " · "))")
                            .font(.system(size: 10.5, weight: .bold, design: .serif))
                            .foregroundStyle(inkDark)
                            .lineLimit(1)
                        Text("忌：\(lunar.jiList.joined(separator: " · "))")
                            .font(.system(size: 10, design: .serif))
                            .foregroundStyle(inkDark.opacity(0.65))
                            .lineLimit(1)
                        Text("吉神：财神\(lunar.wealthDirection) · 喜神\(lunar.joyDirection)")
                            .font(.system(size: 9.5, weight: .semibold, design: .serif))
                            .foregroundStyle(imperialRed)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 10)
                .overlay(Rectangle().stroke(gold.opacity(0.45), lineWidth: 0.8))

                // 居中写实国风神明/瑞兽主视觉
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [gold.opacity(0.28), .clear], center: .center, startRadius: 10, endRadius: 85))
                        .frame(width: 168, height: 168)

                    Image(store.companion.character.assetImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 158, height: 158)
                        .shadow(color: .black.opacity(0.18), radius: 8, y: 5)
                }

                // 朱砂金边神签横幅
                VStack(spacing: 4) {
                    Text("今日神签：\(activeBlessing.deityName) · \(activeBlessing.shortTag)")
                        .font(.system(size: 13, weight: .black, design: .serif))
                        .foregroundStyle(gold)
                    Text(activeBlessing.mantra)
                        .font(.system(size: 10, design: .serif))
                        .foregroundStyle(Color(red: 0.98, green: 0.95, blue: 0.90))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(imperialRed)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(gold.opacity(0.75), lineWidth: 1))

                // 底部时辰吉凶 + 左右双印章
                HStack(alignment: .center, spacing: 10) {
                    VStack(spacing: 0) {
                        HStack(spacing: 1) { Text("福"); Text("禄") }
                        HStack(spacing: 1) { Text("寿"); Text("喜") }
                    }
                    .font(.system(size: 8.5, weight: .bold, design: .serif))
                    .foregroundStyle(imperialRed)
                    .padding(3)
                    .overlay(Rectangle().stroke(imperialRed.opacity(0.8), lineWidth: 1))

                    VStack(spacing: 2) {
                        Text("吉星照临 · \(activeBlessing.title)")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .foregroundStyle(inkDark)
                        Text("子吉 · 卯吉 · 午吉 · 酉吉 · 戌吉")
                            .font(.system(size: 9, design: .serif))
                            .foregroundStyle(inkDark.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 0) {
                        HStack(spacing: 1) { Text("盲"); Text("盒") }
                        HStack(spacing: 1) { Text("生"); Text("活") }
                    }
                    .font(.system(size: 8.5, weight: .bold, design: .serif))
                    .foregroundStyle(imperialRed)
                    .padding(3)
                    .overlay(Rectangle().stroke(imperialRed.opacity(0.8), lineWidth: 1))
                }
                .padding(.top, 2)
            }
            .padding(14)
            .background(xuanPaper)

            // 底部朱砂落款条
            Text("盲盒契约 · 每日一签 | 岁岁常安宁")
                .font(.system(size: 10, weight: .bold, design: .serif))
                .foregroundStyle(gold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(imperialRed)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(imperialRed, lineWidth: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(gold.opacity(0.75), lineWidth: 1.2)
                .padding(3)
        )
        .shadow(color: .black.opacity(0.24), radius: 16, y: 8)
    }

    private func revealRandomBlessing() {
        let picked = FortuneBlessing.allBlessings.randomElement()!
        activeBlessing = picked
        store.claimTodayBlessing(picked)
        SoundEngine.shared.playBlessingBell()
        confettiTrigger = true
        withAnimation(.spring()) {
            isRevealed = true
            scratchProgress = 0
        }
        updateCachedBlessingImage()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { confettiTrigger = false }
    }

    @MainActor
    private func updateCachedBlessingImage() {
        let renderer = ImageRenderer(content: blessingCardPoster.frame(width: 340).padding(20).background(Color(red: 0.06, green: 0.06, blue: 0.07)))
        renderer.scale = 3.0
        cachedCardImage = renderer.uiImage
    }

    @MainActor
    private func saveBlessingWallpaper() {
        if cachedCardImage == nil { updateCachedBlessingImage() }
        guard let image = cachedCardImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        Haptics.success()
        savedToast = "电子御守壁纸已保存到相册！"
    }
}
