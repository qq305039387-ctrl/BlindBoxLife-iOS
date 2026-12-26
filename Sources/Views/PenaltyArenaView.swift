import SwiftUI

struct PieSlice: Shape {
    let startAngle: Angle
    let endAngle: Angle
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

struct PenaltyArenaView: View {
    @EnvironmentObject var store: BlindBoxStore
    var onPenaltySelected: ((String) -> Void)? = nil

    @State private var gameMode = 0 // 0: 八卦转盘, 1: 竹筒求签, 2: 御前翻牌, 3: 掷圣杯
    @State private var selectedResultTitle = ""
    @State private var selectedResultDetail = ""
    @State private var selectedResultTag = ""

    // 转盘状态
    private let items = BlindBoxData.penaltyWheelItems
    @State private var rotationDegrees: Double = 0
    @State private var isSpinning = false
    @State private var tickTimer: Timer?

    // 竹筒求签状态
    @State private var bambooShake: Double = 0
    @State private var stickOffset: CGFloat = 0

    // 翻牌子状态
    @State private var flippedCardIndex: Int? = nil
    @State private var shuffledCards: [PenaltyWheelItem] = BlindBoxData.penaltyWheelItems.shuffled()

    // 掷圣杯状态
    @State private var cupLeftFaceUp = true
    @State private var cupRightFaceUp = false
    @State private var cupSpin = false

    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.bgColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        VStack(spacing: 4) {
                            Text(onPenaltySelected != nil ? "违约审判 · 四重玩法" : "中式惩罚游乐场")
                                .font(.title2.weight(.black))
                                .foregroundStyle(theme.primaryText)
                            Text("玩了必须执行 · 认怂请任选一种方式领罚")
                                .font(.caption)
                                .foregroundStyle(theme.secondaryText)
                        }
                        .padding(.top, 10)

                        Picker("惩罚模式", selection: $gameMode) {
                            Text("八卦转盘").tag(0)
                            Text("竹筒求签").tag(1)
                            Text("御前翻牌").tag(2)
                            Text("掷圣杯").tag(3)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        .onChange(of: gameMode) { _ in
                            selectedResultDetail = ""
                            flippedCardIndex = nil
                            Haptics.selection()
                        }

                        if gameMode == 0 {
                            baguaWheelView
                        } else if gameMode == 1 {
                            bambooDivinationView
                        } else if gameMode == 2 {
                            imperialCardFlipView
                        } else {
                            moonBlocksView
                        }

                        // 统一结果承接卡片
                        if !selectedResultDetail.isEmpty {
                            VStack(spacing: 10) {
                                HStack {
                                    Text(selectedResultTag)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(theme.cinnabar.opacity(0.16))
                                        .foregroundStyle(theme.cinnabar)
                                        .clipShape(Capsule())
                                    Spacer()
                                    Text("审判已落定").font(.caption2.monospaced()).foregroundStyle(theme.secondaryText)
                                }
                                Text(selectedResultTitle)
                                    .font(.title3.bold())
                                    .foregroundStyle(theme.primaryText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(selectedResultDetail)
                                    .font(.subheadline)
                                    .foregroundStyle(theme.secondaryText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .lineSpacing(4)

                                if let callback = onPenaltySelected {
                                    Button {
                                        SoundEngine.shared.playStampThud()
                                        callback(selectedResultDetail)
                                    } label: {
                                        Text("愿赌服输 · 生成中式鸽王通缉令")
                                            .font(.headline.bold())
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14)
                                            .background(theme.cinnabar)
                                            .foregroundStyle(.white)
                                            .clipShape(Capsule())
                                    }
                                    .padding(.top, 6)
                                }
                            }
                            .padding(20)
                            .background(theme.surfaceColor)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(theme.hairlineBorder, lineWidth: 1))
                            .padding(.horizontal, 20)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("惩罚审判")
            .navigationBarTitleDisplayMode(.inline)
            .onShake {
                if gameMode == 1 { shakeBambooTube() }
                else if gameMode == 3 { tossMoonBlocks() }
            }
            .onDisappear {
                tickTimer?.invalidate()
                tickTimer = nil
            }
        }
    }

    // MARK: - 玩法 1：玄墨朱砂鎏金八卦转盘（切线居中对齐，精准落位每格正中）
    private var baguaWheelView: some View {
        ZStack {
            ZStack {
                Image("art_bagua_wheel")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300, height: 300)
                    .shadow(color: .black.opacity(0.34), radius: 14, y: 8)

                let sliceAngle = 360.0 / Double(items.count)
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    let sectorCenter = Double(index) * sliceAngle + sliceAngle / 2
                    Text(item.shortTitle)
                        .font(.system(size: 11, weight: .black, design: .serif))
                        .foregroundStyle(Color(red: 0.99, green: 0.95, blue: 0.84))
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(width: 58)
                        .shadow(color: .black.opacity(0.9), radius: 2, y: 1)
                        .offset(y: -78)
                        .rotationEffect(.degrees(sectorCenter))
                }
            }
            .rotationEffect(.degrees(rotationDegrees))

            // 顶部鎏金指针
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 26))
                .foregroundStyle(theme.matteGold)
                .shadow(color: .black.opacity(0.7), radius: 3, y: 1)
                .offset(y: -148)

            // 中心玄墨鎏金启动按钮
            Button { spinWheel() } label: {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.09, green: 0.09, blue: 0.10))
                        .frame(width: 66, height: 66)
                        .overlay(Circle().stroke(theme.matteGold, lineWidth: 2.5))
                    Text(isSpinning ? "..." : "开转")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(theme.matteGold)
                }
            }
            .disabled(isSpinning)
        }
        .padding(.vertical, 8)
    }

    // MARK: - 玩法 2：竹筒求罚签（支持摇一摇手机）
    private var bambooDivinationView: some View {
        VStack(spacing: 16) {
            ZStack {
                Image("art_fortune_tube")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 230, height: 230)
                    .shadow(color: .black.opacity(0.28), radius: 14, y: 10)
                    .offset(y: stickOffset * 0.4)
            }
            .rotationEffect(.degrees(bambooShake))
            .padding(.top, 12)
            .onTapGesture { shakeBambooTube() }

            Button { shakeBambooTube() } label: {
                Label("摇一摇手机 / 点击求罚签", systemImage: "iphone.radiowaves.left.and.right")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(theme.primaryText)
                    .foregroundStyle(theme.bgColor)
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - 玩法 3：御前翻牌子（6 选 1 盲翻）
    private var imperialCardFlipView: some View {
        VStack(spacing: 12) {
            Text("凭直觉翻开一块玄墨鎏金令牌")
                .font(.caption)
                .foregroundStyle(theme.secondaryText)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(0..<6, id: \.self) { idx in
                    let isFlipped = flippedCardIndex == idx
                    let item = shuffledCards[idx % shuffledCards.count]
                    Button {
                        guard flippedCardIndex == nil else { return }
                        SoundEngine.shared.playStampThud()
                        withAnimation(.spring()) {
                            flippedCardIndex = idx
                            selectedResultTitle = item.shortTitle
                            selectedResultDetail = item.fullDetail
                            selectedResultTag = item.tag
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(isFlipped ? theme.cinnabar : Color(red: 0.12, green: 0.12, blue: 0.14))
                                .frame(height: 118)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(theme.matteGold.opacity(0.65), lineWidth: 1.2)
                                        .padding(6)
                                )
                            if isFlipped {
                                VStack(spacing: 4) {
                                    Text(item.tag).font(.caption2).foregroundStyle(.white.opacity(0.8))
                                    Text(item.shortTitle).font(.caption.bold()).foregroundStyle(.white).multilineTextAlignment(.center)
                                }
                                .padding(8)
                            } else {
                                VStack(spacing: 4) {
                                    Text("令")
                                        .font(.title2.weight(.black))
                                        .foregroundStyle(theme.matteGold)
                                    Text("第\(idx + 1)牌").font(.caption2).foregroundStyle(.white.opacity(0.6))
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)

            if flippedCardIndex != nil {
                Button("重新洗牌") {
                    withAnimation {
                        flippedCardIndex = nil
                        selectedResultDetail = ""
                        shuffledCards = BlindBoxData.penaltyWheelItems.shuffled()
                    }
                }
                .font(.caption.bold())
                .foregroundStyle(theme.cinnabar)
            }
        }
    }

    // MARK: - 玩法 4：传统掷圣杯决胜
    private var moonBlocksView: some View {
        VStack(spacing: 18) {
            HStack(spacing: 28) {
                moonBlockGraphic(isFaceUp: cupLeftFaceUp)
                moonBlockGraphic(isFaceUp: cupRightFaceUp)
            }
            .scaleEffect(cupSpin ? 1.15 : 1.0)
            .rotationEffect(.degrees(cupSpin ? 24 : 0))
            .padding(.vertical, 20)

            Text("一正一反为「圣杯」免罚 · 两正「笑杯」重掷 · 两反「哭杯」双倍领罚")
                .font(.caption2)
                .foregroundStyle(theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 26)

            Button { tossMoonBlocks() } label: {
                Label("摇手机 / 点击掷圣杯", systemImage: "moon.fill")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 26)
                    .padding(.vertical, 12)
                    .background(theme.cinnabar)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
        }
    }

    private func moonBlockGraphic(isFaceUp: Bool) -> some View {
        VStack(spacing: 6) {
            Capsule()
                .fill(isFaceUp ? theme.cinnabar : Color(red: 0.45, green: 0.14, blue: 0.12))
                .frame(width: 56, height: 108)
                .overlay(
                    Capsule().stroke(theme.matteGold.opacity(0.75), lineWidth: 2)
                )
                .overlay(
                    Text(isFaceUp ? "阳" : "阴")
                        .font(.title3.weight(.black))
                        .foregroundStyle(theme.matteGold)
                )
                .shadow(color: .black.opacity(0.25), radius: 8, y: 6)
            Text(isFaceUp ? "平面向上" : "凸面向上")
                .font(.caption2)
                .foregroundStyle(theme.secondaryText)
        }
    }

    // MARK: - 各玩法逻辑
    private func spinWheel() {
        guard !isSpinning else { return }
        isSpinning = true
        selectedResultDetail = ""

        let targetIndex = Int.random(in: 0..<items.count)
        let sliceAngle = 360.0 / Double(items.count)
        let targetCenterAngle = Double(targetIndex) * sliceAngle + sliceAngle / 2
        let extraSpins = Double(Int.random(in: 5...7)) * 360.0
        let currentMod = ((rotationDegrees.truncatingRemainder(dividingBy: 360.0)) + 360.0).truncatingRemainder(dividingBy: 360.0)
        let delta = extraSpins + (360.0 - targetCenterAngle) - currentMod

        var ticks = 0
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.09, repeats: true) { t in
            ticks += 1
            SoundEngine.shared.playWheelTick()
            if ticks >= 24 { t.invalidate() }
        }

        withAnimation(.timingCurve(0.12, 0.85, 0.2, 1.0, duration: 3.0)) {
            rotationDegrees += delta
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.05) {
            isSpinning = false
            SoundEngine.shared.playStampThud()
            let picked = items[targetIndex]
            withAnimation(.spring()) {
                selectedResultTitle = picked.shortTitle
                selectedResultDetail = picked.fullDetail
                selectedResultTag = picked.tag
            }
        }
    }

    private func shakeBambooTube() {
        SoundEngine.shared.playShakeRattle()
        stickOffset = 0
        withAnimation(.easeInOut(duration: 0.08).repeatCount(6, autoreverses: true)) { bambooShake = 14 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            bambooShake = 0
            SoundEngine.shared.playStampThud()
            let picked = items.randomElement()!
            withAnimation(.spring()) {
                stickOffset = -32
                selectedResultTitle = "求得签文：\(picked.shortTitle)"
                selectedResultDetail = picked.fullDetail
                selectedResultTag = picked.tag
            }
        }
    }

    private func tossMoonBlocks() {
        SoundEngine.shared.playWoodClack()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) { cupSpin = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            let l = Bool.random()
            let r = Bool.random()
            withAnimation(.spring()) {
                cupSpin = false
                cupLeftFaceUp = l
                cupRightFaceUp = r
                if l != r {
                    selectedResultTag = "圣杯 · 大吉"
                    selectedResultTitle = "一阳一阴 · 天官赦免！"
                    selectedResultDetail = "恭喜掷出【圣杯】！本次违约特赦免罚，但下次拆盒必须乖乖执行！"
                } else if l && r {
                    selectedResultTag = "笑杯 · 重掷"
                    selectedResultTitle = "双阳笑杯 · 神明笑了"
                    selectedResultDetail = "天意让你再掷一次，或主动给好友发一句暖心彩虹屁即可过关！"
                } else {
                    let p = items.filter { $0.tag != "幸运SSR" }.randomElement()!
                    selectedResultTag = "哭杯 · 严惩"
                    selectedResultTitle = "双阴哭杯 · 必须领罚！"
                    selectedResultDetail = "掷出【哭杯】逃不掉了！立刻执行：\(p.fullDetail)"
                }
            }
        }
    }
}
