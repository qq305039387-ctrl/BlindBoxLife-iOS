import SwiftUI
import UniformTypeIdentifiers

struct CompanionStudioView: View {
    @EnvironmentObject var store: BlindBoxStore
    @State private var animCommand: CompanionAnimCommand = .idle
    @State private var triggerSeq = 0
    @State private var speechBubble = "戳我祈福摸头，拖动欣赏光影，也可导入 .usdz 真 3D 模型！"
    @State private var editTab = 0
    @State private var toastMsg = ""
    @State private var showUSDZImporter = false
    @State private var showProSheet = false

    // 高精手办动效状态
    @State private var isBreathing = false
    @State private var bounceY: CGFloat = 0
    @State private var spinY: Double = 0
    @State private var dragTiltX: Double = 0
    @State private var dragTiltY: Double = 0
    @State private var showSparkles = false

    private var theme: AppThemeMode { store.themeMode }
    private var companion: CompanionProfile { store.companion }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                VStack(spacing: 10) {
                    // 顶栏
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(store.customUSDZURL != nil ? "自定义 3D 模型" : companion.character.shortName)
                                    .font(.system(size: 22, weight: .black, design: .serif))
                                    .foregroundStyle(theme.primaryText)
                                Text(companion.character.roleTag)
                                    .font(.system(size: 10, weight: .bold))
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(theme.cinnabar.opacity(0.14))
                                    .foregroundStyle(theme.cinnabar)
                                    .clipShape(Capsule())
                            }
                            Text("羁绊 Lv.\(companion.affectionLevel) · 经验 \(companion.affectionXP)/100")
                                .font(.caption2.bold().monospaced())
                                .foregroundStyle(theme.secondaryText)
                        }
                        Spacer()

                        Button { showUSDZImporter = true } label: {
                            Label("导入.usdz", systemImage: "cube.transparent.fill")
                                .font(.caption2.bold())
                                .padding(.horizontal, 11).padding(.vertical, 7)
                                .background(theme.primaryText)
                                .foregroundStyle(theme.bgColor)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal)

                    // 对话气泡
                    Text("“\(speechBubble)”")
                        .font(.caption.bold())
                        .foregroundStyle(theme.primaryText)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(theme.surfaceColor)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        .padding(.horizontal)

                    // 核心高精潮玩神龛舞台（若导入了 .usdz 则跑 SceneKit 真3D，否则展示内置高清透明底手办 + 影棚光晕 + 3D 视差动效）
                    ZStack(alignment: .bottom) {
                        if let usdzURL = store.customUSDZURL {
                            Companion3DStudioView(
                                profile: store.companion,
                                customUSDZURL: usdzURL,
                                themeMode: theme,
                                animCommand: animCommand,
                                onTapCharacter: { pokeCompanion() }
                            )
                            .frame(height: 292)
                        } else {
                            highResFigurineStage
                                .frame(height: 292)
                        }

                        // 快捷互动按钮条
                        HStack(spacing: 10) {
                            Button { pokeCompanion() } label: {
                                Label("祈福/摸头", systemImage: "hand.tap.fill")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(theme.surfaceColor.opacity(0.94)).foregroundStyle(theme.primaryText)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                            }

                            Button { feedCompanion() } label: {
                                Label("免费供奉/投喂", systemImage: "heart.fill")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(theme.cinnabar).foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }

                            Button { celebrateCompanion() } label: {
                                Label("转圈", systemImage: "sparkles")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(theme.surfaceColor.opacity(0.94)).foregroundStyle(theme.primaryText)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                            }
                        }
                        .padding(.bottom, 4)
                    }

                    Picker("定制", selection: $editTab) {
                        Text("8款国风手办").tag(0)
                        Text("3D 法宝配件").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    ScrollView(showsIndicators: false) {
                        if editTab == 0 {
                            characterRosterGrid
                        } else {
                            accessoryWardrobeGrid
                        }
                    }
                    .padding(.horizontal)

                    if !toastMsg.isEmpty {
                        Text(toastMsg).font(.caption2.bold()).foregroundStyle(theme.cinnabar)
                    }
                }
                .padding(.top, 4)
            }
            .navigationTitle("3D 潮玩神龛")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                    isBreathing = true
                }
            }
            .sheet(isPresented: $showProSheet) { ProUnlockSheet() }
            .fileImporter(isPresented: $showUSDZImporter, allowedContentTypes: [.usdz]) { result in
                if case .success(let url) = result {
                    if store.importUSDZModel(from: url) {
                        SoundEngine.shared.playBoxOpen(isSSR: true)
                        toastMsg = "已载入自定义 .usdz 真 3D 模型！"
                    } else {
                        toastMsg = "模型导入失败，请确认文件为有效 .usdz"
                    }
                }
            }
        }
    }

    // MARK: - 内置高清透明底手办舞台（1:1 匹配效果图质感）
    private var highResFigurineStage: some View {
        ZStack {
            // 新中式神龛柔光背光圈
            Circle()
                .fill(
                    RadialGradient(
                        colors: [theme.matteGold.opacity(theme == .obsidianInk ? 0.24 : 0.18), .clear],
                        center: .center,
                        startRadius: 15,
                        endRadius: 135
                    )
                )
                .frame(width: 260, height: 260)
                .offset(y: -14)

            // 细金圆框装饰
            Circle()
                .stroke(theme.matteGold.opacity(0.28), lineWidth: 1)
                .frame(width: 215, height: 215)
                .offset(y: -14)

            // 方案 B 双轨透明视频（若已放入 .mov 则自动播放电影级动态视频，否则平滑降级为新版电影级写实 PNG）
            ZStack(alignment: .topTrailing) {
                if AlphaCompanionPlayerView.hasIdleVideo(for: companion.character.videoPrefix) {
                    AlphaVideoCompanionView(
                        characterPrefix: companion.character.videoPrefix,
                        animCommand: animCommand
                    )
                    .frame(width: 248, height: 248)
                    .shadow(color: .black.opacity(0.28), radius: 14, y: 10)
                } else {
                    Image(companion.character.assetImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 242, height: 242)
                        .shadow(color: .black.opacity(0.28), radius: 14, y: 10)
                }

                if companion.accessory != .none {
                    HStack(spacing: 4) {
                        Image(systemName: companion.accessory.icon)
                        Text(companion.accessory.rawValue)
                    }
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(companion.accessory == .pigeonHat ? theme.cinnabar : Color.black.opacity(0.7))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                    .offset(x: -10, y: 16)
                }
            }
            .scaleEffect(isBreathing ? 1.02 : 0.99, anchor: .bottom)
            .offset(y: -16 + bounceY)
            .rotation3DEffect(.degrees(spinY + dragTiltY), axis: (x: 0, y: 1, z: 0))
            .rotation3DEffect(.degrees(dragTiltX), axis: (x: 1, y: 0, z: 0))
            .onTapGesture { pokeCompanion() }
            .gesture(
                DragGesture()
                    .onChanged { val in
                        dragTiltY = Double(max(-22, min(22, val.translation.width / 6)))
                        dragTiltX = Double(max(-14, min(14, -val.translation.height / 10)))
                    }
                    .onEnded { _ in
                        withAnimation(.spring()) { dragTiltX = 0; dragTiltY = 0 }
                    }
            )

            if showSparkles {
                HStack(spacing: 24) {
                    Image(systemName: "sparkles").foregroundStyle(theme.matteGold)
                    Image(systemName: "heart.fill").foregroundStyle(theme.cinnabar)
                    Image(systemName: "sparkles").foregroundStyle(theme.matteGold)
                }
                .font(.title3)
                .offset(y: -115)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    // 带真实高清手办缩略图的花名册网格
    private var characterRosterGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(CompanionCharacter.allCases) { char in
                let isUnlocked = store.isCharacterUnlocked(char)
                let isSelected = companion.character == char && store.customUSDZURL == nil
                Button {
                    guard isUnlocked else {
                        Haptics.warning()
                        toastMsg = "「\(char.shortName)」需完成任务或 PRO 解锁"
                        showProSheet = true
                        return
                    }
                    store.selectCharacter(char)
                    speechBubble = char.pokeLines.first ?? "大吉大利！"
                    if char.isDeity { SoundEngine.shared.playBlessingBell() }
                    else { SoundEngine.shared.playCompanionInteract(isCat: char.isCat, isDog: char.isDog) }
                    triggerFigurineBounce(excited: true)
                } label: {
                    VStack(spacing: 4) {
                        Image(char.assetImageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 46, height: 46)
                        Text(char.shortName)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(isSelected ? .white : theme.primaryText)
                            .lineLimit(1)
                        Text(isUnlocked ? char.roleTag : "🔒任务解锁")
                            .font(.system(size: 8))
                            .foregroundStyle(isSelected ? .white.opacity(0.85) : theme.secondaryText)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? theme.cinnabar : theme.surfaceColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? theme.matteGold : theme.hairlineBorder, lineWidth: isSelected ? 1.5 : 1))
                }
            }
        }
        .padding(.bottom, 16)
    }

    private var accessoryWardrobeGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(CompanionAccessory.allCases) { acc in
                let unlocked = store.isAccessoryUnlocked(acc)
                let equipped = companion.accessory == acc
                Button {
                    if store.equipOrUnlockAccessory(acc) {
                        SoundEngine.shared.playCompanionInteract(isCat: companion.character.isCat, isDog: companion.character.isDog)
                        triggerFigurineBounce(excited: true)
                        toastMsg = "已佩戴「\(acc.rawValue)」"
                    } else {
                        Haptics.warning()
                        toastMsg = "盲盒币不足，完成对应盲盒可免费掉落！"
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: unlocked ? acc.icon : "lock.fill").font(.headline).foregroundStyle(equipped ? .white : theme.primaryText).frame(width: 26)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(acc.rawValue).font(.caption.bold()).foregroundStyle(equipped ? .white : theme.primaryText)
                            Text(unlocked ? (equipped ? "佩戴中" : "已解锁") : acc.unlockHint)
                                .font(.system(size: 9)).foregroundStyle(equipped ? .white.opacity(0.85) : theme.secondaryText).lineLimit(1)
                        }
                        Spacer()
                    }
                    .padding(11)
                    .background(equipped ? theme.cinnabar : theme.surfaceColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(equipped ? theme.matteGold : theme.hairlineBorder, lineWidth: 1))
                }
            }
        }
        .padding(.bottom, 16)
    }

    private func triggerFigurineBounce(excited: Bool) {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.52)) {
            bounceY = excited ? -28 : -16
            if excited { spinY += 360 }
        }
        withAnimation(.spring()) { showSparkles = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { bounceY = 0 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            withAnimation { showSparkles = false }
        }
    }

    private func pokeCompanion() {
        let char = companion.character
        if char.isDeity { SoundEngine.shared.playBlessingBell() }
        else { SoundEngine.shared.playCompanionInteract(isCat: char.isCat, isDog: char.isDog) }
        speechBubble = char.pokeLines.randomElement() ?? "大吉大利！"
        store.addCompanionAffection(5)
        triggerSeq += 1
        animCommand = .poke(triggerSeq)
        triggerFigurineBounce(excited: false)
    }

    private func feedCompanion() {
        let char = companion.character
        SoundEngine.shared.playCompanionInteract(isCat: char.isCat, isDog: char.isDog)
        speechBubble = char.feedLines.randomElement() ?? "大吉！"
        store.addCompanionAffection(25)
        triggerSeq += 1
        animCommand = .feed(triggerSeq)
        triggerFigurineBounce(excited: true)
        toastMsg = "公测免费供奉成功 · 羁绊经验 +25"
    }

    private func celebrateCompanion() {
        SoundEngine.shared.playBoxOpen(isSSR: false)
        speechBubble = "吉星高照！祝你下一盒直接出 SSR！"
        triggerSeq += 1
        animCommand = .celebrate(triggerSeq)
        triggerFigurineBounce(excited: true)
    }
}
