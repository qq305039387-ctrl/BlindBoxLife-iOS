import SwiftUI

struct CollectionHubView: View {
    @EnvironmentObject var store: BlindBoxStore
    @ObservedObject private var voice = VoiceCompanionEngine.shared
    @State private var segment = 0 // 0: 典藏展台, 1: 全部手办, 2: 图鉴皮肤
    @State private var selectedRecord: ContractRecord?
    @State private var showProSheet = false
    @State private var animCommand: CompanionAnimCommand = .idle
    @State private var triggerSeq = 0
    @State private var isSquished = false
    @State private var dragTiltX: Double = 0
    @State private var dragTiltY: Double = 0
    @State private var showHighFiveBurst = false
    @State private var speechLine = "轻戳狸花猫或橘猫击掌互动，晃动手机体验 2.5D 立体景深！"

    private var theme: AppThemeMode { store.themeMode }
    private var companion: CompanionProfile { store.companion }

    private let stampLabels = ["已收录", "特赏", "限定", "本宫甚悦", "大吉", "绝不反悔"]

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                VStack(spacing: 10) {
                    // 顶栏：大号「典藏」+ 收录进度 + 右侧「超级收藏家 / 解锁」胶囊
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("典藏")
                                .font(.system(size: 32, weight: .black, design: .rounded))
                                .foregroundStyle(theme.primaryText)
                            Text("已收录 \(store.unlockedItemIDs.count) / \(BlindBoxData.allItems.count) · 契约达成 \(store.completedCount)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(theme.secondaryText)
                        }
                        Spacer()
                        Button {
                            Haptics.light()
                            showProSheet = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: store.isProMember ? "crown.fill" : "medal.fill")
                                    .font(.caption2)
                                    .foregroundStyle(theme.cinnabar)
                                Text(store.isProMember ? "PRO 藏家" : "解锁 / PRO")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(theme.primaryText)
                            }
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(theme.surfaceColor)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)

                    Picker("典藏板块", selection: $segment) {
                        Text("2.5D 展台").tag(0)
                        Text("全部手办").tag(1)
                        Text("图鉴皮肤").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 20)

                    if segment == 0 {
                        studioAndPolaroidShowcase
                    } else if segment == 1 {
                        CompanionStudioView()
                    } else {
                        CabinetView()
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showProSheet) { ProUnlockSheet() }
            .sheet(item: $selectedRecord) { record in
                PosterShareView(record: record)
            }
        }
    }

    private var studioAndPolaroidShowcase: some View {
        let completed = store.records.filter { $0.status == .completed }

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // 1. 极简白 2.5D 互动手办展示台（1:1 复刻设计图右屏）
                VStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.968, green: 0.968, blue: 0.962), Color(red: 0.935, green: 0.935, blue: 0.930)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 256)

                        // 若展示非自带白底座的角色或真宠，衬托柔和影棚圆投影
                        Ellipse()
                            .fill(Color.black.opacity(0.08))
                            .frame(width: 170, height: 22)
                            .blur(radius: 8)
                            .offset(y: 98)
                            .parallax25D(depth: -4, maxDegrees: 0)

                        // 居中 2.5D 写实狸花猫/橘猫手办（陀螺仪裸眼视差 + 拖拽 3D 旋转 + Q 弹捏捏乐）
                        Group {
                            if store.useRealPetAsAvatar, let realPetImg = store.myPetPhotoImage {
                                Image(uiImage: realPetImg)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 176, height: 176)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.white, lineWidth: 4))
                                    .shadow(color: .black.opacity(0.14), radius: 12, y: 6)
                            } else if AlphaCompanionPlayerView.hasIdleVideo(for: companion.character.videoPrefix) {
                                AlphaVideoCompanionView(
                                    characterPrefix: companion.character.videoPrefix,
                                    animCommand: animCommand
                                )
                                .frame(width: 236, height: 236)
                            } else {
                                Image(companion.character.assetImageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 236, height: 236)
                                    .shadow(color: .black.opacity(0.14), radius: 12, y: 8)
                            }
                        }
                        .scaleEffect(x: isSquished ? 1.08 : 1.0, y: isSquished ? 0.92 : 1.0, anchor: .bottom)
                        .rotation3DEffect(.degrees(dragTiltY), axis: (x: 0, y: 1, z: 0))
                        .rotation3DEffect(.degrees(dragTiltX), axis: (x: 1, y: 0, z: 0))
                        .parallax25D(depth: 10, maxDegrees: 8)
                        .onTapGesture {
                            triggerHighFiveInteraction()
                        }
                        .gesture(
                            DragGesture()
                                .onChanged { val in
                                    dragTiltY = Double(max(-24, min(24, val.translation.width / 5)))
                                    dragTiltX = Double(max(-14, min(14, -val.translation.height / 9)))
                                }
                                .onEnded { _ in
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) {
                                        dragTiltX = 0
                                        dragTiltY = 0
                                    }
                                }
                        )

                        // 击掌交互弹出漂浮爱心与猫爪特效
                        if showHighFiveBurst {
                            HStack(spacing: 22) {
                                Image(systemName: "pawprint.fill").foregroundStyle(theme.cinnabar)
                                Image(systemName: "heart.fill").foregroundStyle(Color(red: 1.0, green: 0.35, blue: 0.45))
                                Image(systemName: "sparkles").foregroundStyle(theme.matteGold)
                            }
                            .font(.title3)
                            .offset(y: -102)
                            .transition(.scale.combined(with: .opacity))
                        }
                    }

                    // 展台底部：特赏名称 + LIMITED 编号
                    HStack {
                        Text(store.useRealPetAsAvatar && store.myPet != nil
                             ? "本命瑞兽 · \(store.myPet!.name)"
                             : "特赏 · \(companion.character.shortName) 01")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(theme.primaryText)
                        Spacer()
                        Text("LIMITED #00\(max(1, store.completedCount + 1))")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.secondaryText)
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(theme.bgColor)
                            .clipShape(Capsule())
                    }

                    // 双主角（狸花猫 / 橘猫）+ 热门手办快捷切换条
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach([CompanionCharacter.mibao, .orangeCat, .wangcai, .caishen, .fortuna]) { ch in
                                let unlocked = store.isCharacterUnlocked(ch)
                                let isSel = companion.character == ch && (!store.useRealPetAsAvatar || store.myPet == nil)
                                Button {
                                    if !unlocked {
                                        Haptics.warning()
                                        showProSheet = true
                                        return
                                    }
                                    if store.useRealPetAsAvatar { store.toggleUseRealPetAvatar(false) }
                                    store.selectCharacter(ch)
                                    triggerHighFiveInteraction()
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(ch.assetImageName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 24, height: 24)
                                        Text(unlocked ? ch.shortName : "🔒\(ch.shortName)")
                                            .font(.system(size: 11.5, weight: .bold))
                                    }
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(isSel ? theme.primaryText : theme.bgColor)
                                    .foregroundStyle(isSel ? theme.surfaceColor : theme.primaryText)
                                    .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    // 互动台词条
                    Button {
                        triggerHighFiveInteraction()
                    } label: {
                        HStack(spacing: 8) {
                            VoiceWaveBadge(isSpeaking: voice.isSpeaking || showHighFiveBurst, tint: theme.cinnabar)
                            Text(speechLine)
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(theme.primaryText)
                                .lineLimit(1)
                            Spacer()
                            Text("拍爪互动")
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(theme.cinnabar.opacity(0.12))
                                .foregroundStyle(theme.cinnabar)
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(theme.bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
                .ornateCard(theme: theme)
                .padding(.horizontal, 20)

                // 2. 三列拍立得典藏墙 + 趣味斜红印章贴纸
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("拍立得典藏墙")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(theme.primaryText)
                        Spacer()
                        Text(completed.isEmpty ? "打卡自动装裱" : "共 \(completed.count) 张实拍")
                            .font(.caption2)
                            .foregroundStyle(theme.secondaryText)
                    }
                    .padding(.horizontal, 20)

                    let cols = [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ]

                    if completed.isEmpty {
                        LazyVGrid(columns: cols, spacing: 10) {
                            ForEach(Array([CompanionCharacter.mibao, .orangeCat, .wangcai, .caishen, .fortuna, .xiaoju].enumerated()), id: \.offset) { idx, sample in
                                polaroidMiniTile(
                                    image: nil,
                                    assetName: sample.assetImageName,
                                    stamp: stampLabels[idx % stampLabels.count]
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    } else {
                        LazyVGrid(columns: cols, spacing: 10) {
                            ForEach(Array(completed.enumerated()), id: \.element.id) { idx, record in
                                polaroidMiniTile(
                                    image: store.loadImage(filename: record.photoFilename),
                                    assetName: store.companion.character.assetImageName,
                                    stamp: record.item.isHiddenSSR ? "特赏" : stampLabels[idx % stampLabels.count]
                                )
                                .onTapGesture { selectedRecord = record }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 26)
            }
        }
    }

    private func polaroidMiniTile(image: UIImage?, assetName: String, stamp: String) -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                Group {
                    if let uiImg = image {
                        Image(uiImage: uiImg).resizable().scaledToFill()
                    } else {
                        Image(assetName).resizable().scaledToFit().padding(4)
                    }
                }
                .frame(height: 92)
                .frame(maxWidth: .infinity)
                .background(Color(red: 0.955, green: 0.950, blue: 0.940))
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Spacer(minLength: 14)
            }
            .padding(6)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.06), radius: 6, y: 3)

            Text(stamp)
                .font(.system(size: 8.5, weight: .black))
                .foregroundStyle(Color(red: 0.92, green: 0.28, blue: 0.20))
                .padding(.horizontal, 5).padding(.vertical, 2)
                .background(Color.white.opacity(0.95))
                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color(red: 0.92, green: 0.28, blue: 0.20), lineWidth: 1))
                .rotationEffect(.degrees(-8))
                .padding(6)
        }
    }

    private func triggerHighFiveInteraction() {
        let char = companion.character
        SoundEngine.shared.playCompanionInteract(isCat: char.isCat, isDog: char.isDog)
        VoiceCompanionEngine.shared.speakCollectionLine(for: char)
        speechLine = char.pokeLines.randomElement() ?? "喵呜！击掌成功！"
        store.addCompanionAffection(10)
        triggerSeq += 1
        animCommand = .poke(triggerSeq)

        withAnimation(.spring(response: 0.18, dampingFraction: 0.45)) {
            isSquished = true
            showHighFiveBurst = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.50)) {
                isSquished = false
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            withAnimation { showHighFiveBurst = false }
        }
    }
}
