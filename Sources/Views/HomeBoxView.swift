import SwiftUI
import UIKit

struct HomeBoxView: View {
    @EnvironmentObject var store: BlindBoxStore
    @ObservedObject private var sound = SoundEngine.shared
    @ObservedObject private var voice = VoiceCompanionEngine.shared
    @StateObject private var lbsManager = NearbyLBSManager()
    @Binding var selectedTab: Int

    @State private var selectedCategory: BoxCategory = .eat
    @State private var selectedBudget: BudgetFilter = .any
    @State private var tray: [TrayBoxSlot] = []
    @State private var selectedBoxIndex: Int = 0
    @State private var isLBSMode = false
    @State private var cachedLBSItems: [BlindBoxItem] = []

    @State private var tearProgress: CGFloat = 0
    @State private var shakeAngle: Double = 0
    @State private var isLidOpen = false
    @State private var isBoxOpened = false
    @State private var openedItem: BlindBoxItem?
    @State private var confettiTrigger = false

    @State private var cardTiltX: Double = 0
    @State private var cardTiltY: Double = 0

    @State private var signProgress: CGFloat = 0
    @State private var isPressingSign = false
    @State private var signTimer: Timer?

    @State private var showAlmanacSheet = false
    @State private var showCustomPoolSheet = false
    @State private var showPolaroidCamera = false
    @State private var showPenaltyArenaSheet = false
    @State private var finishedRecordForPoster: ContractRecord?
    @State private var now = Date()
    @State private var toastMessage: String?

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let lunar = LunarAlmanacInfo.today()
    private let goldenSlot = GoldenSlotEvent.current()
    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                VStack(spacing: 12) {
                    bentoTopHeader
                    categoryPickerBar

                    Spacer(minLength: 2)

                    if let active = store.activeContract {
                        inlineActiveContractStage(active)
                    } else if isBoxOpened, let item = openedItem {
                        revealedCardStage(item)
                    } else {
                        unopenedTrayStage
                    }

                    Spacer(minLength: 6)
                }
                .padding(.top, 6)

                ConfettiBurstView(trigger: confettiTrigger)

                if let msg = toastMessage {
                    VStack {
                        Text(msg)
                            .font(.caption.bold())
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .background(theme.primaryText)
                            .foregroundStyle(theme.surfaceColor)
                            .clipShape(Capsule())
                            .shadow(color: .black.opacity(0.16), radius: 8, y: 4)
                            .padding(.top, 56)
                        Spacer()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .onAppear {
                if tray.isEmpty { refreshTray() }
            }
            .onDisappear { cancelSigning() }
            .onReceive(timer) { input in now = input }
            .onShake {
                if store.activeContract == nil && !isBoxOpened { shakeCurrentBox() }
            }
            .sheet(isPresented: $showAlmanacSheet) { AlmanacFortuneView() }
            .sheet(isPresented: $showCustomPoolSheet, onDismiss: { refreshTray() }) { CustomPoolSheet() }
            .fullScreenCover(isPresented: $showPolaroidCamera) {
                if let record = store.activeContract {
                    PolaroidCameraView(taskTitle: record.item.title) { img in
                        SoundEngine.shared.playWoodenStampCoins()
                        finishedRecordForPoster = store.completeActiveContract(with: img)
                    }
                }
            }
            .sheet(isPresented: $showPenaltyArenaSheet) {
                PenaltyArenaView { selectedPenalty in
                    showPenaltyArenaSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        finishedRecordForPoster = store.abandonActiveContract(wheelPenalty: selectedPenalty)
                    }
                }
            }
            .sheet(item: $finishedRecordForPoster) { record in
                PosterShareView(record: record)
            }
        }
    }

    // 轻潮玩极简顶栏：头像+品牌名 | 右上极简黄历胶囊 + 主题/音乐/配音/自建池
    private var bentoTopHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button {
                    Haptics.light()
                    selectedTab = 2
                } label: {
                    HStack(spacing: 8) {
                        Group {
                            if store.useRealPetAsAvatar, let realPetImg = store.myPetPhotoImage {
                                Image(uiImage: realPetImg).resizable().scaledToFill()
                            } else {
                                Image(store.companion.character.assetImageName).resizable().scaledToFit().padding(2)
                            }
                        }
                        .frame(width: 32, height: 32)
                        .background(theme.surfaceColor)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))

                        Text("盲盒契约")
                            .font(.system(size: 15, weight: .bold, design: theme.isBento ? .rounded : .serif))
                            .foregroundStyle(theme.primaryText)
                    }
                }

                Spacer()

                // 极简黄历胶囊（点开万年历）
                Button {
                    Haptics.light()
                    showAlmanacSheet = true
                } label: {
                    Text("\(lunar.lunarMonthDay) · 宜启封")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(theme.primaryText)
                        .padding(.horizontal, 11).padding(.vertical, 6)
                        .background(theme.surfaceColor)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
                }
            }

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("启封")
                        .font(.system(size: 32, weight: .black, design: theme.isBento ? .rounded : .serif))
                        .foregroundStyle(theme.primaryText)
                    Text("今日限定盲盒已就位 · 连胜 \(store.streakCount)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(theme.secondaryText)
                }

                Spacer()

                HStack(spacing: 6) {
                    // Lo-Fi 氛围 BGM 开关
                    Button {
                        sound.toggleLoFiBgm()
                        Haptics.light()
                        showToast(sound.isLoFiBgmEnabled ? "国风 Lo-Fi 氛围音已开启" : "背景氛围音已关闭")
                    } label: {
                        Image(systemName: sound.isLoFiBgmEnabled ? "music.note" : "music.note.list")
                            .font(.caption.bold())
                            .frame(width: 32, height: 32)
                            .background(sound.isLoFiBgmEnabled ? theme.cinnabar : theme.surfaceColor)
                            .foregroundStyle(sound.isLoFiBgmEnabled ? .white : theme.primaryText)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                    }

                    // 角色配音开关
                    Button {
                        voice.isVoiceEnabled.toggle()
                        Haptics.light()
                        showToast(voice.isVoiceEnabled ? "特色角色配音已开启" : "角色配音已静音")
                    } label: {
                        Image(systemName: voice.isVoiceEnabled ? "waveform.circle.fill" : "speaker.slash.fill")
                            .font(.caption.bold())
                            .frame(width: 32, height: 32)
                            .background(voice.isVoiceEnabled ? theme.primaryText : theme.surfaceColor)
                            .foregroundStyle(voice.isVoiceEnabled ? theme.surfaceColor : theme.secondaryText)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                    }

                    // 皮肤切换（轻潮玩白 / 宣纸国风 / 玄墨暗黑）
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            store.themeMode = store.themeMode.nextTheme
                        }
                        Haptics.light()
                        showToast("已切换主题：\(store.themeMode.rawValue)")
                    } label: {
                        Image(systemName: "paintpalette.fill")
                            .font(.caption.bold())
                            .frame(width: 32, height: 32)
                            .background(theme.surfaceColor)
                            .foregroundStyle(theme.primaryText)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                    }

                    // 自建池
                    Button {
                        Haptics.light()
                        showCustomPoolSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.caption.bold())
                            .frame(width: 32, height: 32)
                            .background(theme.cinnabar)
                            .foregroundStyle(.white)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var categoryPickerBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BoxCategory.allCases) { cat in
                    let isSel = selectedCategory == cat && !isLBSMode
                    Button {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                            selectedCategory = cat
                            isLBSMode = false
                            cachedLBSItems = []
                            refreshTray()
                        }
                        Haptics.selection()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: cat.icon)
                                .font(.caption2)
                                .foregroundStyle(isSel ? .white : theme.cinnabar)
                            Text(cat.shortTitle)
                        }
                        .font(.system(size: 13, weight: .bold, design: theme.isBento ? .rounded : .serif))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(isSel ? theme.primaryText : theme.surfaceColor)
                        .foregroundStyle(isSel ? theme.surfaceColor : theme.primaryText)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isSel ? Color.clear : theme.hairlineBorder, lineWidth: 1))
                        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
                    }
                }

                // 周边 3km 真店胶囊
                if selectedCategory == .eat || selectedCategory == .play {
                    Button {
                        toggleLBSNearbyMode()
                    } label: {
                        HStack(spacing: 4) {
                            if lbsManager.isSearching {
                                ProgressView().scaleEffect(0.65)
                            } else {
                                Image(systemName: "mappin.and.ellipse")
                                    .foregroundStyle(isLBSMode ? .white : theme.cinnabar)
                            }
                            Text(isLBSMode ? "周边3km·已开" : "周边3km")
                        }
                        .font(.system(size: 13, weight: .bold, design: theme.isBento ? .rounded : .serif))
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(isLBSMode ? theme.cinnabar : theme.surfaceColor)
                        .foregroundStyle(isLBSMode ? .white : theme.primaryText)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isLBSMode ? Color.clear : theme.hairlineBorder, lineWidth: 1))
                        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var unopenedTrayStage: some View {
        VStack(spacing: 14) {
            if !tray.isEmpty {
                // 纯白影棚便当盒主卡片（内置 6 联端盒 + 听音猜盒配音入口）
                VStack(spacing: 8) {
                    TabView(selection: $selectedBoxIndex) {
                        ForEach(Array(tray.enumerated()), id: \.offset) { idx, slot in
                            ToyBlindBoxView(
                                category: selectedCategory,
                                boxNumber: slot.id,
                                weightHint: slot.weightHint,
                                tearProgress: selectedBoxIndex == idx ? tearProgress : 0,
                                shakeAngle: selectedBoxIndex == idx ? shakeAngle : 0,
                                isLidOpen: selectedBoxIndex == idx ? isLidOpen : false,
                                clueText: slot.isPeeked ? slot.item.clue : nil,
                                pullsUntilSSR: store.pullsUntilGuaranteedSSR,
                                isGoldenBonus: goldenSlot.isBonusActive
                            )
                            .onTapGesture { shakeCurrentBox() }
                            .tag(idx)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(height: 296)
                    .onChange(of: selectedBoxIndex) { _ in
                        Haptics.selection()
                        tearProgress = 0
                    }

                    // 卡片底部：听音猜盒 + 免费透视 + 换一端
                    HStack(spacing: 8) {
                        Button {
                            playVoiceClue()
                        } label: {
                            HStack(spacing: 5) {
                                VoiceWaveBadge(isSpeaking: voice.isSpeaking, tint: theme.cinnabar)
                                Text("听音猜盒")
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(theme.cinnabar.opacity(0.12))
                            .foregroundStyle(theme.cinnabar)
                            .clipShape(Capsule())
                        }

                        Spacer()

                        Button { usePeekCard() } label: {
                            Label("透视", systemImage: "eye.fill")
                                .font(.system(size: 11.5, weight: .bold))
                                .padding(.horizontal, 11).padding(.vertical, 7)
                                .background(theme.bgColor)
                                .foregroundStyle(theme.primaryText)
                                .clipShape(Capsule())
                        }

                        Button {
                            withAnimation(.spring()) { refreshTray() }
                            SoundEngine.shared.playShakeRattle()
                            showToast(isLBSMode ? "已重新洗牌周边 3km 真店" : "已免费换上一整套全新 6 联端盒")
                        } label: {
                            Label("换一端", systemImage: "arrow.triangle.2.circlepath")
                                .font(.system(size: 11.5, weight: .bold))
                                .padding(.horizontal, 11).padding(.vertical, 7)
                                .background(theme.bgColor)
                                .foregroundStyle(theme.primaryText)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                }
                .padding(.top, 8)
                .ornateCard(theme: theme)
                .padding(.horizontal, 20)

                // 炭黑胶囊 + 柿子橘圆滑块（极简高质感滑动启封条）
                GoldenLacquerSlider(
                    progress: $tearProgress,
                    promptText: "滑动启封今日契约",
                    draggingText: "松手启封卷\(selectedBoxIndex + 1)...",
                    onStepTick: { _ in SoundEngine.shared.playPurrZipTick() },
                    onComplete: { triggerOpenBox() }
                )
                .padding(.horizontal, 20)
            }
        }
    }

    private func revealedCardStage(_ item: BlindBoxItem) -> some View {
        VStack(spacing: 14) {
            VStack(spacing: 12) {
                HStack {
                    Text(item.isLBSPlace ? "周边 3km 真店" : item.rarity.label)
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(theme.cinnabar.opacity(0.14)).foregroundStyle(theme.cinnabar)
                        .clipShape(Capsule())
                    Spacer()
                    Text("福气 +\(item.rarity.coinReward)")
                        .font(.caption.bold().monospaced())
                        .foregroundStyle(theme.secondaryText)
                }

                Image(systemName: item.badgeSymbol).font(.system(size: 40)).foregroundStyle(theme.cinnabar)
                Text(item.title).font(.system(size: 22, weight: .black, design: theme.isBento ? .rounded : .serif)).foregroundStyle(theme.primaryText).multilineTextAlignment(.center)
                Text(item.detail).font(.subheadline).foregroundStyle(theme.secondaryText).multilineTextAlignment(.center).lineSpacing(4)

                if item.isLBSPlace {
                    Button {
                        NearbyLBSManager.openInAppleMaps(item: item)
                    } label: {
                        Label("苹果地图一键导航", systemImage: "map.fill")
                            .font(.caption.bold())
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(theme.celadon)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                }

                Divider().overlay(theme.hairlineBorder)
                Text("“\(item.quote)”").font(.caption.italic()).foregroundStyle(theme.secondaryText)
            }
            .padding(20)
            .ornateCard(theme: theme)
            .rotation3DEffect(.degrees(cardTiltX), axis: (x: 1, y: 0, z: 0))
            .rotation3DEffect(.degrees(cardTiltY), axis: (x: 0, y: 1, z: 0))
            .gesture(
                DragGesture()
                    .onChanged { val in
                        cardTiltY = Double(max(-16, min(16, val.translation.width / 8)))
                        cardTiltX = Double(max(-16, min(16, -val.translation.height / 8)))
                    }
                    .onEnded { _ in withAnimation(.spring()) { cardTiltX = 0; cardTiltY = 0 } }
            )
            .padding(.horizontal, 20)

            VStack(spacing: 8) {
                ZStack {
                    Circle().stroke(theme.hairlineBorder, lineWidth: 5).frame(width: 68, height: 68)
                    Circle()
                        .trim(from: 0, to: signProgress)
                        .stroke(theme.cinnabar, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 68, height: 68)
                        .rotationEffect(.degrees(-90))
                    Image(systemName: "touchid")
                        .font(.system(size: 28))
                        .foregroundStyle(isPressingSign ? theme.cinnabar : theme.primaryText)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !isPressingSign { startSigning(item: item) } }
                        .onEnded { _ in cancelSigning() }
                )

                Text(isPressingSign ? "正在按爪签契..." : "长按指纹 1 秒 · 签下盲盒契约")
                    .font(.caption.bold()).foregroundStyle(theme.primaryText)

                Button("不满意？免费重抽（保证不重复）") {
                    let trayIDs = Set(tray.map { $0.item.id })
                    let newItem = store.rejectItemAndDrawReplacement(item, category: selectedCategory, budget: selectedBudget, currentTrayIDs: trayIDs)
                    if selectedBoxIndex < tray.count {
                        tray[selectedBoxIndex] = TrayBoxSlot(id: tray[selectedBoxIndex].id, item: newItem, weightHint: tray[selectedBoxIndex].weightHint, isPeeked: false)
                    }
                    SoundEngine.shared.playPopMeowOpen(isSSR: newItem.isHiddenSSR)
                    withAnimation(.spring()) { openedItem = newItem }
                    showToast("已免费为你换上全新盲盒，绝不重复！")
                }
                .font(.caption.bold())
                .foregroundStyle(theme.cinnabar)
            }
        }
    }

    private func inlineActiveContractStage(_ record: ContractRecord) -> some View {
        let isOverdue = now >= record.deadline
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text(isOverdue ? "契约已超时 · 违约警告" : (record.isCoop ? "双人同频契约 · 口令 \(record.coopCode ?? "")" : "契约执行倒计时"))
                        .font(.caption.bold())
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(theme.cinnabar.opacity(0.14))
                        .foregroundStyle(theme.cinnabar)
                        .clipShape(Capsule())

                    Text(remainingTimeString(until: record.deadline))
                        .font(.system(size: 38, weight: .black, design: .monospaced))
                        .foregroundStyle(isOverdue ? theme.cinnabar : theme.primaryText)
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(record.item.isLBSPlace ? "周边 3km 真店" : record.item.rarity.label)
                            .font(.caption.bold())
                            .foregroundStyle(theme.cinnabar)
                        Spacer()
                        Text(record.lunarDateStamp ?? record.serialNumber)
                            .font(.caption2.monospaced())
                            .foregroundStyle(theme.secondaryText)
                    }

                    Text(record.item.title).font(.system(size: 20, weight: .black, design: theme.isBento ? .rounded : .serif)).foregroundStyle(theme.primaryText)
                    Text(record.item.detail).font(.caption).foregroundStyle(theme.secondaryText).lineSpacing(4)

                    if record.item.isLBSPlace {
                        Button {
                            NearbyLBSManager.openInAppleMaps(item: record.item)
                        } label: {
                            Label("打开苹果地图一键导航", systemImage: "location.north.fill")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(theme.celadon)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }

                    Divider().overlay(theme.hairlineBorder)
                    Label("违约惩罚：\(record.item.penaltySuggestion)", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption2)
                        .foregroundStyle(theme.cinnabar)
                }
                .padding(18)
                .ornateCard(theme: theme)
                .padding(.horizontal, 20)

                VStack(spacing: 10) {
                    if !isOverdue {
                        Button {
                            Haptics.medium()
                            showPolaroidCamera = true
                        } label: {
                            Label("打开后置拍立得 · 实拍显影核销", systemImage: "camera.aperture")
                                .font(.system(size: 15, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 15)
                                .background(theme.primaryText)
                                .foregroundStyle(theme.surfaceColor)
                                .clipShape(Capsule())
                                .shadow(color: .black.opacity(0.14), radius: 8, y: 4)
                        }
                    }

                    if store.shieldCardsCount > 0 {
                        Button {
                            SoundEngine.shared.playBlessingBell()
                            finishedRecordForPoster = store.useShieldToClearActiveContract()
                            showToast("已发动好友护驾免死金牌！无伤过关！")
                        } label: {
                            Label("发动护驾免死金牌 · 无伤过关（剩\(store.shieldCardsCount)张）", systemImage: "shield.lefthalf.filled")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(theme.celadon)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }

                    Button {
                        Haptics.warning()
                        showPenaltyArenaSheet = true
                    } label: {
                        Label(isOverdue ? "超时认罚 · 启动惩罚审判" : "我认怂了 · 进入四重惩罚审判", systemImage: "dial.high.fill")
                            .font(isOverdue ? .headline.bold() : .caption.bold())
                            .frame(maxWidth: isOverdue ? .infinity : nil)
                            .padding(.vertical, isOverdue ? 15 : 8)
                            .background(isOverdue ? theme.cinnabar : Color.clear)
                            .foregroundStyle(isOverdue ? .white : theme.cinnabar)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 20)
        }
    }

    private func playVoiceClue() {
        guard selectedBoxIndex < tray.count else { return }
        let slot = tray[selectedBoxIndex]
        SoundEngine.shared.playShakeRattle()
        VoiceCompanionEngine.shared.speakClue(for: store.companion.character, clue: slot.item.clue)
        withAnimation { tray[selectedBoxIndex].isPeeked = true }
    }

    private func toggleLBSNearbyMode() {
        if isLBSMode {
            isLBSMode = false
            cachedLBSItems = []
            refreshTray()
            showToast("已切回内置盲盒池")
            return
        }
        Task {
            let places = await lbsManager.searchNearbyBlindBoxes(for: selectedCategory)
            await MainActor.run {
                if !places.isEmpty {
                    isLBSMode = true
                    cachedLBSItems = places
                    refreshTray()
                }
                if !lbsManager.statusMessage.isEmpty {
                    showToast(lbsManager.statusMessage)
                }
            }
        }
    }

    private func refreshTray() {
        tray = store.generateTray(
            category: selectedCategory,
            budget: selectedBudget,
            lbsItems: isLBSMode ? cachedLBSItems : []
        )
        selectedBoxIndex = 0
        resetToTray()
    }

    private func shakeCurrentBox() {
        SoundEngine.shared.playShakeRattle()
        withAnimation(.easeInOut(duration: 0.07).repeatCount(4, autoreverses: true)) { shakeAngle = 9 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { shakeAngle = 0 }
    }

    private func usePeekCard() {
        guard selectedBoxIndex < tray.count else { return }
        if tray[selectedBoxIndex].isPeeked { showToast("这个盒子已经透视过啦！"); return }
        Haptics.success()
        withAnimation { tray[selectedBoxIndex].isPeeked = true }
    }

    private func triggerOpenBox() {
        guard selectedBoxIndex < tray.count else { return }
        let item = tray[selectedBoxIndex].item
        openedItem = item
        store.recordPullRarity(item)
        SoundEngine.shared.playPopMeowOpen(isSSR: item.isHiddenSSR)
        VoiceCompanionEngine.shared.speakBoxOpen(for: store.companion.character, itemTitle: item.title, isSSR: item.isHiddenSSR)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { isLidOpen = true }
        confettiTrigger = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                isBoxOpened = true
                tearProgress = 0
                isLidOpen = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { confettiTrigger = false }
        }
    }

    private func startSigning(item: BlindBoxItem) {
        isPressingSign = true
        signProgress = 0
        signTimer?.invalidate()
        signTimer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { _ in
            signProgress += 0.035
            if Int(signProgress * 10) % 2 == 0 { Haptics.light() }
            if signProgress >= 1.0 {
                signTimer?.invalidate()
                isPressingSign = false
                SoundEngine.shared.playWoodenStampCoins()
                _ = store.createContract(item: item)
                refreshTray()
            }
        }
    }

    private func cancelSigning() {
        signTimer?.invalidate()
        signTimer = nil
        isPressingSign = false
        withAnimation { signProgress = 0 }
    }

    private func resetToTray() {
        isBoxOpened = false
        isLidOpen = false
        openedItem = nil
        tearProgress = 0
        signProgress = 0
    }

    private func remainingTimeString(until deadline: Date) -> String {
        let diff = max(0, Int(deadline.timeIntervalSince(now)))
        return String(format: "%02d:%02d:%02d", diff / 3600, (diff % 3600) / 60, diff % 60)
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { withAnimation { toastMessage = nil } }
    }
}
