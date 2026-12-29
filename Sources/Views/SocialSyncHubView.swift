import SwiftUI

struct SocialSyncHubView: View {
    @EnvironmentObject var store: BlindBoxStore
    @ObservedObject private var voice = VoiceCompanionEngine.shared
    @Binding var selectedTab: Int

    @State private var selectedTheme: CoopChallengeTheme = .antiBurnout
    @State private var coopPartnerName = ""
    @State private var coopInputCode = ""
    @State private var showCoopSetupSheet = false
    @State private var showSocialCardSheet = false
    @State private var showPetCircleSheet = false
    @State private var showPetAllianceSheet = false
    @State private var showBlameReportSheet = false
    @State private var showGiftSheet = false
    @State private var showPenaltySheet = false
    @State private var toastMsg = ""

    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // 顶部大标题 + 快捷圆图标
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("同频")
                                    .font(.system(size: 32, weight: .black, design: theme.isBento ? .rounded : .serif))
                                    .foregroundStyle(theme.primaryText)
                                Text("找寻宇宙同频萌友 · 晒宠互坑")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(theme.secondaryText)
                            }
                            Spacer()
                            HStack(spacing: 8) {
                                Button {
                                    Haptics.light()
                                    showPetCircleSheet = true
                                } label: {
                                    Image(systemName: "pawprint.fill")
                                        .font(.caption.bold())
                                        .frame(width: 34, height: 34)
                                        .background(theme.surfaceColor)
                                        .foregroundStyle(theme.primaryText)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                                }

                                Button {
                                    Haptics.light()
                                    showPenaltySheet = true
                                } label: {
                                    Image(systemName: "dial.high.fill")
                                        .font(.caption.bold())
                                        .frame(width: 34, height: 34)
                                        .background(theme.surfaceColor)
                                        .foregroundStyle(theme.cinnabar)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 6)

                        // 1. 顶部好友萌宠在线头像条（点击直接云撸+播报配音）
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                // 我的宠物入口
                                Button {
                                    Haptics.light()
                                    showPetCircleSheet = true
                                } label: {
                                    VStack(spacing: 5) {
                                        ZStack(alignment: .bottomTrailing) {
                                            Group {
                                                if let realImg = store.myPetPhotoImage {
                                                    Image(uiImage: realImg).resizable().scaledToFill()
                                                } else {
                                                    Image("art_mibao").resizable().scaledToFit().padding(4)
                                                }
                                            }
                                            .frame(width: 54, height: 54)
                                            .background(theme.surfaceColor)
                                            .clipShape(Circle())
                                            .overlay(Circle().stroke(theme.cinnabar, lineWidth: 2))

                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 15))
                                                .foregroundStyle(theme.cinnabar)
                                                .background(Circle().fill(Color.white).padding(1))
                                        }
                                        Text(store.myPet?.name ?? "建档")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(theme.primaryText)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 58)
                                }

                                // 好友/官方在线瑞兽头像
                                ForEach(store.cloudPets) { cp in
                                    Button {
                                        store.petCloudAnimal(id: cp.id)
                                        SoundEngine.shared.playPawHighFive()
                                        VoiceCompanionEngine.shared.speakPetGreeting(pet: cp)
                                        toastMsg = "云撸了「\(cp.name)」并投喂了\(cp.species.treatName)！"
                                    } label: {
                                        VStack(spacing: 5) {
                                            ZStack(alignment: .bottomTrailing) {
                                                Image(cp.fallbackAsset)
                                                    .resizable()
                                                    .scaledToFit()
                                                    .padding(3)
                                                    .frame(width: 54, height: 54)
                                                    .background(theme.surfaceColor)
                                                    .clipShape(Circle())
                                                    .overlay(Circle().stroke(theme.hairlineBorder, lineWidth: 1))

                                                Circle()
                                                    .fill(Color(red: 0.133, green: 0.773, blue: 0.369))
                                                    .frame(width: 13, height: 13)
                                                    .overlay(Circle().stroke(theme.bgColor, lineWidth: 2))
                                            }
                                            Text(cp.name)
                                                .font(.system(size: 11, weight: .medium))
                                                .foregroundStyle(theme.primaryText)
                                                .lineLimit(1)
                                        }
                                        .frame(width: 58)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        // 2. Bento 双拼撞色核心方块卡（左：活力橘 晒宠突袭/暗算卡，右：炭黑 双人7关连坐）
                        HStack(spacing: 12) {
                            // 左卡：柿子活力橘
                            Button {
                                Haptics.light()
                                showSocialCardSheet = true
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("晒宠突袭 /\n暗算卡")
                                        .font(.system(size: 18, weight: .black, design: .rounded))
                                        .foregroundStyle(.white)
                                        .multilineTextAlignment(.leading)

                                    Spacer()

                                    HStack {
                                        Text("护驾金牌 ×\(store.shieldCardsCount)")
                                            .font(.system(size: 10, weight: .bold))
                                            .padding(.horizontal, 8).padding(.vertical, 4)
                                            .background(Color.white.opacity(0.22))
                                            .foregroundStyle(.white)
                                            .clipShape(Capsule())
                                        Spacer()
                                        Image(systemName: "pawprint.fill")
                                            .font(.title2)
                                            .foregroundStyle(.white.opacity(0.92))
                                    }
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, minHeight: 162, alignment: .leading)
                                .background(
                                    LinearGradient(
                                        colors: [Color(red: 1.0, green: 0.38, blue: 0.22), Color(red: 0.94, green: 0.28, blue: 0.16)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .shadow(color: Color(red: 1.0, green: 0.35, blue: 0.21).opacity(0.26), radius: 12, y: 6)
                            }
                            .buttonStyle(.plain)

                            // 右卡：极简炭黑 + 薄荷绿 7 关连坐折线
                            Button {
                                Haptics.light()
                                if store.coopSession != nil {
                                    showBlameReportSheet = true
                                } else {
                                    showCoopSetupSheet = true
                                }
                            } label: {
                                let stage = store.coopSession?.currentStage ?? 0
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("双人7关连坐")
                                        .font(.system(size: 18, weight: .black, design: .rounded))
                                        .foregroundStyle(.white)
                                    Text(store.coopSession != nil ? "搭子：\(store.coopSession!.partnerName)" : "连续打卡解密限定盒")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(.white.opacity(0.62))
                                        .lineLimit(1)

                                    Spacer()

                                    // 7 关薄荷绿发光连坐节点条
                                    HStack(spacing: 4) {
                                        ForEach(1...7, id: \.self) { idx in
                                            Circle()
                                                .fill(idx <= max(2, stage) && store.coopSession != nil ? Color(red: 0.133, green: 0.773, blue: 0.369) : (idx <= 2 && store.coopSession == nil ? Color(red: 0.133, green: 0.773, blue: 0.369) : Color.white.opacity(0.22)))
                                                .frame(width: 11, height: 11)
                                                .offset(y: idx % 2 == 0 ? -6 : 5)
                                            if idx < 7 {
                                                Rectangle()
                                                    .fill(Color.white.opacity(0.18))
                                                    .frame(height: 1.5)
                                            }
                                        }
                                    }
                                    .padding(.vertical, 6)

                                    Spacer()

                                    Text(store.coopSession != nil ? "\(stage)/7 已同频 · 看战报" : "0/7 点击开启连坐 →")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(Color(red: 0.133, green: 0.773, blue: 0.369))
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, minHeight: 162, alignment: .leading)
                                .background(Color(red: 0.094, green: 0.094, blue: 0.106))
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .shadow(color: .black.opacity(0.16), radius: 12, y: 6)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)

                        // 进行中的双人连坐快捷操作条（若已开启双人7关）
                        if let session = store.coopSession {
                            HStack(spacing: 8) {
                                Button {
                                    store.recordCoopProgress(isPartner: true, isFlake: false)
                                    SoundEngine.shared.playPawHighFive()
                                    toastMsg = "已记录 \(session.partnerName) 通关 +1！"
                                } label: {
                                    Label("搭子过关 +1", systemImage: "checkmark.circle.fill")
                                        .font(.caption2.bold())
                                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                                        .background(theme.celadon.opacity(0.14))
                                        .foregroundStyle(theme.celadon)
                                        .clipShape(Capsule())
                                }

                                Button {
                                    store.recordCoopProgress(isPartner: true, isFlake: true)
                                    SoundEngine.shared.playWoodenStampCoins()
                                    toastMsg = "已记 \(session.partnerName) 放鸽一次！触发连坐退关！"
                                } label: {
                                    Label("举报TA放鸽", systemImage: "bird.fill")
                                        .font(.caption2.bold())
                                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                                        .background(theme.cinnabar.opacity(0.14))
                                        .foregroundStyle(theme.cinnabar)
                                        .clipShape(Capsule())
                                }

                                Button {
                                    store.resetCoopChallenge()
                                    Haptics.light()
                                } label: {
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.caption.bold())
                                        .padding(10)
                                        .background(theme.surfaceColor)
                                        .foregroundStyle(theme.secondaryText)
                                        .clipShape(Circle())
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        // 3. 萌宠结盟 · 肉垫誓约大卡片（对标中屏底部纯白大卡）
                        Button {
                            Haptics.light()
                            showPetAllianceSheet = true
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("萌宠结盟")
                                        .font(.system(size: 18, weight: .black, design: theme.isBento ? .rounded : .serif))
                                        .foregroundStyle(theme.primaryText)
                                    Spacer()
                                    Text("结亲 / 拜把子帖")
                                        .font(.caption2.bold())
                                        .foregroundStyle(theme.secondaryText)
                                }

                                HStack(spacing: 12) {
                                    Group {
                                        if let realImg = store.myPetPhotoImage {
                                            Image(uiImage: realImg).resizable().scaledToFill()
                                        } else {
                                            Image("art_mibao").resizable().scaledToFit().padding(6)
                                        }
                                    }
                                    .frame(maxWidth: .infinity).frame(height: 118)
                                    .background(Color(red: 0.96, green: 0.95, blue: 0.93))
                                    .clipShape(RoundedRectangle(cornerRadius: 16))

                                    Image("art_wangcai")
                                        .resizable()
                                        .scaledToFit()
                                        .padding(6)
                                        .frame(maxWidth: .infinity).frame(height: 118)
                                        .background(Color(red: 0.96, green: 0.95, blue: 0.93))
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                }

                                HStack {
                                    Text("肉垫誓约 · 宇宙同频")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(theme.primaryText)
                                    Spacer()
                                    Text("100% 同频")
                                        .font(.system(size: 11, weight: .bold))
                                        .padding(.horizontal, 10).padding(.vertical, 4)
                                        .background(Color(red: 0.133, green: 0.773, blue: 0.369).opacity(0.14))
                                        .foregroundStyle(Color(red: 0.086, green: 0.639, blue: 0.290))
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(16)
                            .ornateCard(theme: theme)
                            .padding(.horizontal, 20)
                        }
                        .buttonStyle(.plain)

                        // 4. 底部轻量便当双卡：好友塞盲盒 + 四重惩罚游乐场
                        HStack(spacing: 12) {
                            Button {
                                Haptics.light()
                                showGiftSheet = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "gift.fill")
                                        .font(.title3)
                                        .foregroundStyle(theme.cinnabar)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("塞盲盒").font(.subheadline.bold()).foregroundStyle(theme.primaryText)
                                        Text("微信发口令").font(.caption2).foregroundStyle(theme.secondaryText)
                                    }
                                    Spacer()
                                }
                                .padding(14)
                                .ornateCard(theme: theme)
                            }
                            .buttonStyle(.plain)

                            Button {
                                Haptics.light()
                                showPenaltySheet = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "dial.high.fill")
                                        .font(.title3)
                                        .foregroundStyle(theme.matteGold)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("惩罚审判").font(.subheadline.bold()).foregroundStyle(theme.primaryText)
                                        Text("转盘/圣杯").font(.caption2).foregroundStyle(theme.secondaryText)
                                    }
                                    Spacer()
                                }
                                .padding(14)
                                .ornateCard(theme: theme)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)

                        if !toastMsg.isEmpty {
                            Text(toastMsg).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                        }
                    }
                    .padding(.bottom, 26)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showCoopSetupSheet) { coopSetupSheetView }
            .sheet(isPresented: $showSocialCardSheet) { SocialCardSheet(selectedTab: $selectedTab) }
            .sheet(isPresented: $showPetCircleSheet) { PetCircleHubView() }
            .sheet(isPresented: $showPetAllianceSheet) { PetAlliancePosterView() }
            .sheet(isPresented: $showBlameReportSheet) {
                if let s = store.coopSession { CoopBlameReportView(session: s) }
            }
            .sheet(isPresented: $showGiftSheet) { CustomGiftSheet(selectedTab: $selectedTab) }
            .sheet(isPresented: $showPenaltySheet) { PenaltyArenaView() }
        }
    }

    private var coopSetupSheetView: some View {
        NavigationStack {
            Form {
                Section("选择 7 关连坐剧本") {
                    Picker("剧本", selection: $selectedTheme) {
                        ForEach(CoopChallengeTheme.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    Text(selectedTheme.subtitle).font(.caption).foregroundStyle(.secondary)
                }
                Section("绑定同频搭子") {
                    TextField("搭子昵称（如：老陈 / 对象）", text: $coopPartnerName)
                    TextField("4位同频口令（留空自动生成）", text: $coopInputCode).keyboardType(.numberPad)
                }
                Section {
                    Button("绑定搭子 · 拉微信开启 7 关连坐") {
                        let code = coopInputCode.isEmpty ? String(Int.random(in: 1000...9999)) : coopInputCode
                        let partner = coopPartnerName.isEmpty ? "神秘搭子" : coopPartnerName
                        store.startCoopChallenge(partnerName: partner, code: code, theme: selectedTheme)
                        let seed = Int(code) ?? code.hashValue
                        let item = BlindBoxData.drawItem(category: .eat, budget: .any, seed: seed)
                        _ = store.createContract(item: item, isCoop: true, partnerName: partner, coopCode: code)
                        VoiceCompanionEngine.shared.speakCoopMatch(partnerName: partner)
                        let inviteText = "【盲盒契约 · 双人7关连坐闯关】我拉你进了《\(selectedTheme.rawValue)》！输入同频口令【\(code)】，谁放鸽子谁背锅，通关出甩锅战报！"
                        _ = SocialBridge.openWeChat(copyText: inviteText)
                        toastMsg = "已开启 7 关连坐，口令【\(code)】已复制！"
                        showCoopSetupSheet = false
                    }
                    .font(.headline)
                }
            }
            .navigationTitle("开启双人 7 关连坐")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("取消") { showCoopSetupSheet = false } } }
        }
    }
}
