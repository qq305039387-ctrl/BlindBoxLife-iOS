import SwiftUI

struct CollectionHubView: View {
    @EnvironmentObject var store: BlindBoxStore
    @ObservedObject private var voice = VoiceCompanionEngine.shared
    @State private var segment = 0 // 0: 典藏展台, 1: 8款手办, 2: 图鉴皮肤
    @State private var selectedRecord: ContractRecord?
    @State private var showProSheet = false
    @State private var animCommand: CompanionAnimCommand = .idle
    @State private var triggerSeq = 0
    @State private var bounceY: CGFloat = 0
    @State private var isBreathing = false
    @State private var speechLine = "点击「声优语音条」或轻戳手办，听听今日专属台词！"

    private var theme: AppThemeMode { store.themeMode }
    private var companion: CompanionProfile { store.companion }

    private let stampLabels = ["已收录", "特赏", "限定", "本宫甚悦", "大吉", "绝不反悔"]

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                VStack(spacing: 10) {
                    // 右屏顶栏：大号「典藏」+ 收藏进度 + 右侧「超级收藏家」胶囊
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("典藏")
                                .font(.system(size: 32, weight: .black, design: theme.isBento ? .rounded : .serif))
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
                                Image(systemName: store.isProMember ? "crown.fill" : "medal.fill").font(.caption2).foregroundStyle(theme.cinnabar)
                                Text(store.isProMember ? "PRO 藏家" : "解锁 / PRO")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(theme.primaryText)
                            }
                            .padding(.horizontal, 11).padding(.vertical, 6)
                            .background(theme.surfaceColor)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)

                    Picker("典藏板块", selection: $segment) {
                        Text("典藏展台").tag(0)
                        Text("8款手办").tag(1)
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
            .onAppear {
                withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                    isBreathing = true
                }
            }
            .sheet(isPresented: $showProSheet) { ProUnlockSheet() }
            .sheet(item: $selectedRecord) { record in
                PosterShareView(record: record)
            }
        }
    }

    private var studioAndPolaroidShowcase: some View {
        let completed = store.records.filter { $0.status == .completed }
        let persona = VoicePersona.forCharacter(companion.character)

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // 1. 极简影棚展示台卡片（轻潮玩白展台 vs 国风雕花神龛自适应）
                VStack(spacing: 12) {
                    ZStack {
                        // 1:1 复刻轻潮玩极简哑光白影棚展示台（彻底告别厚重红木框）
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.965, green: 0.965, blue: 0.960), Color(red: 0.925, green: 0.925, blue: 0.920)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 244)

                        // 极简哑光白圆柱展示底座 + 柔和影棚投影
                        ZStack {
                            Ellipse()
                                .fill(Color.black.opacity(0.10))
                                .frame(width: 176, height: 26)
                                .blur(radius: 8)
                                .offset(y: 12)
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(LinearGradient(colors: [Color.white, Color(red: 0.92, green: 0.92, blue: 0.91)], startPoint: .top, endPoint: .bottom))
                                .frame(width: 158, height: 22)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white, lineWidth: 1))
                        }
                        .offset(y: 88)

                        // 居中写实 3D 手办 / 本命真宠 / 方案 B 动态视频
                        Group {
                            if store.useRealPetAsAvatar, let realPetImg = store.myPetPhotoImage {
                                Image(uiImage: realPetImg)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 170, height: 170)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.white, lineWidth: 4))
                                    .shadow(color: .black.opacity(0.14), radius: 10, y: 6)
                            } else if AlphaCompanionPlayerView.hasIdleVideo(for: companion.character.videoPrefix) {
                                AlphaVideoCompanionView(
                                    characterPrefix: companion.character.videoPrefix,
                                    animCommand: animCommand
                                )
                                .frame(width: 204, height: 204)
                            } else {
                                Image(companion.character.assetImageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 204, height: 204)
                                    .shadow(color: .black.opacity(0.18), radius: 12, y: 8)
                            }
                        }
                        .scaleEffect(isBreathing ? 1.02 : 0.99, anchor: .bottom)
                        .offset(y: -6 + bounceY)
                        .onTapGesture {
                            playCompanionVoice()
                        }
                    }

                    // 展台底部信息条：特赏名 + LIMITED 编号
                    HStack {
                        Text(store.useRealPetAsAvatar && store.myPet != nil
                             ? "本命瑞兽 · \(store.myPet!.name)"
                             : "特赏 · \(companion.character.shortName)")
                            .font(.system(size: 16, weight: .black, design: theme.isBento ? .rounded : .serif))
                            .foregroundStyle(theme.primaryText)
                        Spacer()
                        Text("LIMITED #00\(max(1, store.completedCount + 1))")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(theme.secondaryText)
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(theme.bgColor)
                            .clipShape(Capsule())
                    }

                    // 声优典藏语音条按钮
                    Button {
                        playCompanionVoice()
                    } label: {
                        HStack(spacing: 10) {
                            VoiceWaveBadge(isSpeaking: voice.isSpeaking, tint: theme.cinnabar)
                            Text(voice.isSpeaking ? voice.currentSubtitle : speechLine)
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(theme.primaryText)
                                .lineLimit(1)
                            Spacer()
                            Text(persona.badgeName)
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(theme.cinnabar.opacity(0.12))
                                .foregroundStyle(theme.cinnabar)
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 12).padding(.vertical, 9)
                        .background(theme.bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                .padding(14)
                .ornateCard(theme: theme)
                .padding(.horizontal, 20)

                // 2. 三列拍立得照片墙 + 趣味斜红印章贴纸
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("拍立得典藏墙")
                            .font(.system(size: 16, weight: .black, design: theme.isBento ? .rounded : .serif))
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
                            ForEach(Array(CompanionCharacter.allCases.prefix(6).enumerated()), id: \.offset) { idx, sample in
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
                        Image(assetName).resizable().scaledToFit().padding(6)
                    }
                }
                .frame(height: 92)
                .frame(maxWidth: .infinity)
                .background(Color(red: 0.95, green: 0.94, blue: 0.92))
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Spacer(minLength: 14)
            }
            .padding(6)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.06), radius: 6, y: 3)

            // 趣味斜小红印章贴纸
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

    private func playCompanionVoice() {
        let char = companion.character
        SoundEngine.shared.playWoodenStampCoins()
        VoiceCompanionEngine.shared.speakCollectionLine(for: char)
        speechLine = char.pokeLines.randomElement() ?? "大吉大利！"
        store.addCompanionAffection(10)
        triggerSeq += 1
        animCommand = .poke(triggerSeq)
        withAnimation(.spring(response: 0.22, dampingFraction: 0.52)) { bounceY = -18 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { bounceY = 0 }
        }
    }
}
