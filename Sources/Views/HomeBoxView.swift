import SwiftUI
import UIKit

struct HomeBoxView: View {
    @EnvironmentObject var store: BlindBoxStore
    @ObservedObject private var sound = SoundEngine.shared
    @Binding var selectedTab: Int

    @State private var selectedCategory: BoxCategory = .eat
    @State private var selectedBudget: BudgetFilter = .any
    @State private var tray: [TrayBoxSlot] = []
    @State private var selectedBoxIndex: Int = 0

    @State private var tearProgress: CGFloat = 0
    @State private var shakeAngle: Double = 0
    @State private var isLidOpen = false
    @State private var isBoxOpened = false
    @State private var openedItem: BlindBoxItem?
    @State private var confettiTrigger = false
    @State private var lastHapticStep = 0

    @State private var cardTiltX: Double = 0
    @State private var cardTiltY: Double = 0

    @State private var signProgress: CGFloat = 0
    @State private var isPressingSign = false
    @State private var signTimer: Timer?

    @State private var showCoopSheet = false
    @State private var showGiftSheet = false
    @State private var showAlmanacSheet = false
    @State private var coopInputCode = ""
    @State private var coopPartnerName = ""
    @State private var toastMessage: String?

    private let lunar = LunarAlmanacInfo.today()
    private let goldenSlot = GoldenSlotEvent.current()
    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.bgColor.ignoresSafeArea()

                VStack(spacing: 11) {
                    topHeaderBar
                    almanacRibbonBar
                    categoryPickerBar

                    Spacer(minLength: 2)

                    if let active = store.activeContract {
                        activeContractCard(active)
                    } else if isBoxOpened, let item = openedItem {
                        revealedCardStage(item)
                    } else {
                        unopenedTrayStage
                    }

                    Spacer(minLength: 6)
                }
                .padding(.top, 4)

                ConfettiBurstView(trigger: confettiTrigger)

                if let msg = toastMessage {
                    VStack {
                        Text(msg)
                            .font(.caption.bold())
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .background(theme.primaryText).foregroundStyle(theme.bgColor)
                            .clipShape(Capsule())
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
            .onShake {
                if store.activeContract == nil && !isBoxOpened { shakeCurrentBox() }
            }
            .sheet(isPresented: $showCoopSheet) { coopSheetView }
            .sheet(isPresented: $showGiftSheet) { CustomGiftSheet(selectedTab: $selectedTab) }
            .sheet(isPresented: $showAlmanacSheet) { AlmanacFortuneView() }
        }
    }

    private var topHeaderBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("盲盒契约")
                        .font(.system(size: 24, weight: .black, design: .serif))
                        .foregroundStyle(theme.primaryText)
                    Text("国风玖版")
                        .font(.system(size: 9, weight: .bold))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        .foregroundStyle(theme.cinnabar)
                }
                HStack(spacing: 10) {
                    Label("\(store.coins) 币", systemImage: "circle.hexagongrid.fill")
                    Label("连胜 \(store.streakCount)", systemImage: "flame.fill")
                }
                .font(.caption2.bold().monospaced())
                .foregroundStyle(theme.secondaryText)
            }

            Spacer()

            HStack(spacing: 7) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        store.themeMode = (store.themeMode == .obsidianInk) ? .xuanPaper : .obsidianInk
                    }
                    Haptics.light()
                } label: {
                    Image(systemName: theme == .obsidianInk ? "sun.max.fill" : "moon.fill")
                        .font(.caption.bold())
                        .padding(9)
                        .background(theme.surfaceColor)
                        .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                        .foregroundStyle(theme.primaryText)
                        .clipShape(Circle())
                }

                Button {
                    sound.isMuted.toggle()
                    Haptics.light()
                    showToast(sound.isMuted ? "已静音" : "音效已开启")
                } label: {
                    Image(systemName: sound.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.caption.bold())
                        .padding(9)
                        .background(theme.surfaceColor)
                        .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                        .foregroundStyle(theme.primaryText)
                        .clipShape(Circle())
                }

                Button {
                    Haptics.light()
                    showGiftSheet = true
                } label: {
                    Image(systemName: "gift.fill")
                        .font(.caption.bold())
                        .padding(9)
                        .background(theme.surfaceColor)
                        .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                        .foregroundStyle(theme.cinnabar)
                        .clipShape(Circle())
                }

                Button {
                    Haptics.light()
                    showCoopSheet = true
                } label: {
                    Label("同频撕", systemImage: "person.2.fill")
                        .font(.caption2.bold())
                        .padding(.horizontal, 11).padding(.vertical, 8)
                        .background(theme.primaryText).foregroundStyle(theme.bgColor)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal)
    }

    // 万年历 + 今日气运入口胶囊
    private var almanacRibbonBar: some View {
        Button {
            Haptics.light()
            showAlmanacSheet = true
        } label: {
            HStack(spacing: 8) {
                Text(lunar.lunarMonthDay)
                    .font(.system(size: 10, weight: .black, design: .serif))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(theme.cinnabar).foregroundStyle(.white)
                    .clipShape(Capsule())

                Text(store.hasDrawnTodayBlessing
                     ? "\(store.todayBlessing?.deityName ?? "")加持 · 财神\(lunar.wealthDirection)"
                     : "黄历宜\(lunar.yiList.first ?? "觅食") · 点此求今日气运")
                    .font(.caption2.bold())
                    .foregroundStyle(theme.primaryText)
                    .lineLimit(1)

                Spacer()
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(theme.secondaryText)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(theme.surfaceColor)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
            .padding(.horizontal)
        }
    }

    private var categoryPickerBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BoxCategory.allCases) { cat in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                            selectedCategory = cat
                            refreshTray()
                        }
                        Haptics.selection()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: cat.icon)
                            Text(cat.shortTitle)
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 15).padding(.vertical, 8)
                        .background(selectedCategory == cat ? cat.accentColor : theme.surfaceColor)
                        .foregroundStyle(selectedCategory == cat ? .white : theme.primaryText)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(selectedCategory == cat ? Color.clear : theme.hairlineBorder, lineWidth: 1))
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var unopenedTrayStage: some View {
        VStack(spacing: 14) {
            if !tray.isEmpty {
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
                .frame(height: 306)
                .onChange(of: selectedBoxIndex) { _ in
                    Haptics.selection()
                    tearProgress = 0
                }

                HStack(spacing: 10) {
                    HStack(spacing: 6) {
                        ForEach(0..<tray.count, id: \.self) { idx in
                            Circle()
                                .fill(selectedBoxIndex == idx ? selectedCategory.accentColor : theme.secondaryText.opacity(0.35))
                                .frame(width: selectedBoxIndex == idx ? 8 : 5, height: selectedBoxIndex == idx ? 8 : 5)
                        }
                    }
                    Spacer()

                    Button { usePeekCard() } label: {
                        Label("透视 -15币", systemImage: "eye.fill")
                            .font(.caption2.bold())
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(theme.surfaceColor).foregroundStyle(theme.primaryText)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                    }

                    Button {
                        withAnimation(.spring()) { refreshTray() }
                        SoundEngine.shared.playShakeRattle()
                        showToast("已为你换上一整套全新 6 联端盒（绝不重复）")
                    } label: {
                        Label("换一端", systemImage: "arrow.triangle.2.circlepath")
                            .font(.caption2.bold())
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(theme.surfaceColor).foregroundStyle(theme.primaryText)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                    }
                }
                .padding(.horizontal, 28)

                GeometryReader { geo in
                    let maxWidth = geo.size.width - 54
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(theme.surfaceColor)
                            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                            .frame(height: 54)

                        Capsule()
                            .fill(selectedCategory.accentColor.opacity(0.85))
                            .frame(width: 54 + maxWidth * tearProgress, height: 54)

                        Text(tearProgress > 0.15 ? "继续撕开卷\(selectedBoxIndex + 1)封条..." : "左右挑盒 · 右滑启封卷\(selectedBoxIndex + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(tearProgress > 0.4 ? .white : theme.primaryText)
                            .frame(maxWidth: .infinity)

                        Circle()
                            .fill(theme.primaryText)
                            .frame(width: 46, height: 46)
                            .overlay(Image(systemName: "chevron.right.2").foregroundStyle(theme.bgColor).font(.subheadline.bold()))
                            .padding(4)
                            .offset(x: maxWidth * tearProgress)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        let progress = min(max(value.translation.width / maxWidth, 0), 1)
                                        tearProgress = progress
                                        let step = Int(progress * 12)
                                        if step != lastHapticStep {
                                            lastHapticStep = step
                                            SoundEngine.shared.playTearTick()
                                        }
                                    }
                                    .onEnded { _ in
                                        if tearProgress > 0.78 { triggerOpenBox() }
                                        else { withAnimation(.spring()) { tearProgress = 0 } }
                                    }
                            )
                    }
                }
                .frame(height: 54)
                .padding(.horizontal, 28)
            }
        }
    }

    private func revealedCardStage(_ item: BlindBoxItem) -> some View {
        VStack(spacing: 16) {
            VStack(spacing: 13) {
                HStack {
                    Text(item.rarity.label)
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(item.rarity.color.opacity(0.16)).foregroundStyle(item.rarity.color)
                        .clipShape(Capsule())
                    Spacer()
                    Text("+\(item.rarity.coinReward * (goldenSlot.isBonusActive ? 2 : 1)) 币")
                        .font(.caption.bold().monospaced())
                        .foregroundStyle(selectedCategory.accentColor)
                }

                Image(systemName: item.badgeSymbol).font(.system(size: 42)).foregroundStyle(item.rarity.color)
                Text(item.title).font(.title2.bold()).foregroundStyle(theme.primaryText).multilineTextAlignment(.center)
                Text(item.detail).font(.subheadline).foregroundStyle(theme.secondaryText).multilineTextAlignment(.center).lineSpacing(4)
                Divider().overlay(theme.hairlineBorder)
                Text("“\(item.quote)”").font(.caption.italic()).foregroundStyle(theme.secondaryText)
            }
            .padding(22)
            .background(theme.surfaceColor)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(item.isHiddenSSR ? theme.matteGold : theme.hairlineBorder, lineWidth: item.isHiddenSSR ? 2 : 1))
            .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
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
            .padding(.horizontal, 22)

            VStack(spacing: 8) {
                ZStack {
                    Circle().stroke(theme.hairlineBorder, lineWidth: 5).frame(width: 70, height: 70)
                    Circle()
                        .trim(from: 0, to: signProgress)
                        .stroke(theme.cinnabar, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(-90))
                    Image(systemName: "touchid")
                        .font(.system(size: 30))
                        .foregroundStyle(isPressingSign ? theme.cinnabar : theme.primaryText)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in if !isPressingSign { startSigning(item: item) } }
                        .onEnded { _ in cancelSigning() }
                )

                Text(isPressingSign ? "正在落印签契..." : "长按指纹 1 秒 · 签下盲盒契约")
                    .font(.caption.bold()).foregroundStyle(theme.primaryText)

                Button(store.freeRerollTickets > 0 ? "用免费反悔卡重抽（不重复 · 剩\(store.freeRerollTickets)张）" : "花 20 币反悔重抽（保证不重复）") {
                    if store.consumeFreeRerollTicket() || store.spendCoins(20) {
                        let trayIDs = Set(tray.map { $0.item.id })
                        let newItem = store.rejectItemAndDrawReplacement(item, category: selectedCategory, budget: selectedBudget, currentTrayIDs: trayIDs)
                        if selectedBoxIndex < tray.count {
                            tray[selectedBoxIndex] = TrayBoxSlot(id: tray[selectedBoxIndex].id, item: newItem, weightHint: tray[selectedBoxIndex].weightHint, isPeeked: false)
                        }
                        SoundEngine.shared.playBoxOpen(isSSR: newItem.isHiddenSSR)
                        withAnimation(.spring()) { openedItem = newItem }
                        showToast("已为你换上全新盲盒，绝不重复！")
                    } else {
                        showToast("盲盒币不足，必须乖乖执行哦！")
                    }
                }
                .font(.caption2).foregroundStyle(theme.secondaryText)
            }
        }
    }

    private func activeContractCard(_ record: ContractRecord) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "flame.fill").font(.system(size: 42)).foregroundStyle(theme.cinnabar)
            Text("你有一个正在执行的契约").font(.headline).foregroundStyle(theme.primaryText)
            Text(record.item.title).font(.title3.bold()).foregroundStyle(theme.cinnabar).multilineTextAlignment(.center)
            Text("拍立得核销或领罚后，才能继续拆下一个盲盒").font(.caption).foregroundStyle(theme.secondaryText)
            Button { selectedTab = 2 } label: {
                Text("立刻前往拍立得核销")
                    .font(.headline.bold())
                    .padding(.horizontal, 28).padding(.vertical, 14)
                    .background(theme.primaryText).foregroundStyle(theme.bgColor)
                    .clipShape(Capsule())
            }
        }
        .padding(28)
        .background(theme.surfaceColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(theme.hairlineBorder, lineWidth: 1))
        .padding(.horizontal, 24)
    }

    private var coopSheetView: some View {
        NavigationStack {
            Form {
                Section("微信好友双人同频撕盒") {
                    TextField("搭子昵称（如：老陈 / 对象）", text: $coopPartnerName)
                    TextField("输入 4 位同频口令（留空自动生成）", text: $coopInputCode).keyboardType(.numberPad)
                }
                Section {
                    Button("生成口令并立刻同频撕盒") {
                        let code = coopInputCode.isEmpty ? String(Int.random(in: 1000...9999)) : coopInputCode
                        let seed = Int(code) ?? code.hashValue
                        let item = BlindBoxData.drawItem(category: selectedCategory, budget: selectedBudget, seed: seed)
                        let partner = coopPartnerName.isEmpty ? "神秘搭子" : coopPartnerName
                        _ = store.createContract(item: item, isCoop: true, partnerName: partner, coopCode: code)
                        SoundEngine.shared.playBoxOpen(isSSR: item.isHiddenSSR)
                        let inviteText = "【盲盒契约 · 同频撕盒】别说“随便”了！打开 App 点右上角「同频撕」，输入口令【\(code)】，跟我一起拆出今天的盲盒！"
                        _ = SocialBridge.openWeChat(copyText: inviteText)
                        showCoopSheet = false
                        selectedTab = 2
                    }
                    .font(.headline)
                } footer: {
                    Text("点击后会自动复制微信邀请话术并尝试拉起微信，双方输入同一口令即可拆出完全一致的盲盒！")
                }
            }
            .navigationTitle("双人同频撕盒")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("关闭") { showCoopSheet = false } } }
        }
    }

    private func refreshTray() {
        tray = store.generateTray(category: selectedCategory, budget: selectedBudget)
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
        if store.spendCoins(15) {
            Haptics.success()
            withAnimation { tray[selectedBoxIndex].isPeeked = true }
        } else {
            showToast("盲盒币不足，去完成契约赚币吧！")
        }
    }

    private func triggerOpenBox() {
        guard selectedBoxIndex < tray.count else { return }
        let item = tray[selectedBoxIndex].item
        openedItem = item
        store.recordPullRarity(item)
        SoundEngine.shared.playBoxOpen(isSSR: item.isHiddenSSR)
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
                SoundEngine.shared.playStampThud()
                _ = store.createContract(item: item)
                refreshTray()
                selectedTab = 2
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

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { withAnimation { toastMessage = nil } }
    }
}
