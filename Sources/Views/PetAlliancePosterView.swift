import SwiftUI
import UIKit

struct PetAlliancePosterView: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss

    @State private var mode: PetAllianceMode = .marriage
    @State private var partnerPetName: String = "招福大黄"
    @State private var partnerOwnerName: String = "好友"
    @State private var selectedCloudPet: PetProfile? = nil
    @State private var cachedImage: UIImage?
    @State private var savedToast = ""

    private var theme: AppThemeMode { store.themeMode }
    private let lunar = LunarAlmanacInfo.today()

    private var myPetDisplayName: String { store.myPet?.name ?? store.companion.character.shortName }
    private var myPetBreed: String { store.myPet?.breed ?? store.companion.character.roleTag }

    private var compatibilityScore: Int {
        let seed = abs((myPetDisplayName + partnerPetName).hashValue)
        return 92 + (seed % 8) // 92% - 99% 大吉合拍度
    }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        Picker("盟书类型", selection: $mode) {
                            ForEach(PetAllianceMode.allCases) { m in
                                Text(m.rawValue).tag(m)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 18)
                        .padding(.top, 6)

                        // 选择好友宠物（支持从云吸宠图鉴一键选，或直接填名）
                        VStack(alignment: .leading, spacing: 8) {
                            Text("选择结亲/拜把子的好友瑞兽")
                                .font(.caption2.bold())
                                .foregroundStyle(theme.secondaryText)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(store.cloudPets) { cp in
                                        let isSel = selectedCloudPet?.id == cp.id
                                        Button {
                                            selectedCloudPet = cp
                                            partnerPetName = cp.name
                                            partnerOwnerName = cp.ownerName
                                            Haptics.selection()
                                            renderPoster()
                                        } label: {
                                            HStack(spacing: 5) {
                                                Image(cp.fallbackAsset).resizable().scaledToFit().frame(width: 22, height: 22)
                                                Text(cp.name).font(.caption2.bold())
                                            }
                                            .padding(.horizontal, 10).padding(.vertical, 6)
                                            .background(isSel ? theme.cinnabar : theme.surfaceColor)
                                            .foregroundStyle(isSel ? .white : theme.primaryText)
                                            .clipShape(Capsule())
                                            .overlay(Capsule().stroke(theme.matteGold.opacity(0.5), lineWidth: 1))
                                        }
                                    }
                                }
                            }

                            HStack(spacing: 8) {
                                TextField("对方宠物名", text: $partnerPetName)
                                    .font(.caption)
                                    .padding(9)
                                    .background(theme.bgColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                TextField("对方铲屎官", text: $partnerOwnerName)
                                    .font(.caption)
                                    .padding(9)
                                    .background(theme.bgColor)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(14)
                        .ornateCard(theme: theme)
                        .padding(.horizontal, 18)

                        // 盟书海报本体
                        alliancePosterCard
                            .padding(.horizontal, 18)

                        // 一键存图 / 发微信 / 发抖音
                        HStack(spacing: 10) {
                            Button { saveToPhotos() } label: {
                                Label("存相册", systemImage: "square.and.arrow.down")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(theme.surfaceColor).foregroundStyle(theme.primaryText)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(theme.matteGold.opacity(0.6), lineWidth: 1))
                            }

                            Button {
                                saveToPhotos()
                                let msg = "【盲盒契约 · \(mode.rawValue)】\(lunar.lunarMonthDay)吉日！我家「\(myPetDisplayName)」与@\(partnerOwnerName) 家的「\(partnerPetName)」正式缔结\(mode.rawValue)，合拍度 \(compatibilityScore)%！快来看喜帖😂 #盲盒契约 #晒宠"
                                let ok = SocialBridge.openWeChat(copyText: msg)
                                savedToast = ok ? "盟书已存相册并复制文案，正在前往微信！" : "盟书与文案已备好，请打开微信发送！"
                            } label: {
                                Label("发微信晒盟书", systemImage: "message.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(Color(red: 0.14, green: 0.62, blue: 0.34)).foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 18)

                        if !savedToast.isEmpty {
                            Text(savedToast).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                        }
                    }
                    .padding(.bottom, 26)
                }
            }
            .navigationTitle("瑞兽结亲 / 拜把子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .onAppear {
                if selectedCloudPet == nil, let first = store.cloudPets.first {
                    selectedCloudPet = first
                    partnerPetName = first.name
                    partnerOwnerName = first.ownerName
                }
                renderPoster()
            }
            .onChange(of: mode) { _ in renderPoster() }
            .onChange(of: partnerPetName) { _ in renderPoster() }
        }
    }

    private var alliancePosterCard: some View {
        let imperialRed = Color(red: 0.65, green: 0.14, blue: 0.13)
        let gold = Color(red: 0.90, green: 0.77, blue: 0.45)
        let xuanBg = Color(red: 0.968, green: 0.946, blue: 0.902)
        let inkDark = Color(red: 0.15, green: 0.12, blue: 0.11)

        return VStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("奉天承运 · 盲盒契约御制")
                    .font(.system(size: 9.5, weight: .bold, design: .serif))
                    .foregroundStyle(gold.opacity(0.9))
                Text(mode.rawValue)
                    .font(.system(size: 26, weight: .black, design: .serif))
                    .foregroundStyle(Color(red: 0.99, green: 0.95, blue: 0.85))
                Text("\(lunar.lunarYearGanZhi) · \(lunar.lunarMonthDay) · 吉日良辰")
                    .font(.system(size: 10, weight: .semibold, design: .serif))
                    .foregroundStyle(gold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(imperialRed)

            VStack(spacing: 14) {
                // 双瑞兽头像合影区
                HStack(spacing: 14) {
                    VStack(spacing: 6) {
                        Group {
                            if let realImg = store.myPetPhotoImage {
                                Image(uiImage: realImg)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                Image(store.myPet?.fallbackAsset ?? store.companion.character.assetImageName)
                                    .resizable()
                                    .scaledToFit()
                                    .padding(6)
                            }
                        }
                        .frame(width: 88, height: 88)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(gold, lineWidth: 2.5))
                        .shadow(color: .black.opacity(0.15), radius: 6, y: 3)

                        Text(myPetDisplayName)
                            .font(.system(size: 15, weight: .black, design: .serif))
                            .foregroundStyle(inkDark)
                        Text("家长：\(store.userNickname)")
                            .font(.system(size: 9.5, design: .serif))
                            .foregroundStyle(inkDark.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 4) {
                        Text(mode == .marriage ? "囍" : "义")
                            .font(.system(size: 26, weight: .black, design: .serif))
                            .foregroundStyle(imperialRed)
                        Text("合拍 \(compatibilityScore)%")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 7).padding(.vertical, 2)
                            .background(imperialRed.opacity(0.12))
                            .foregroundStyle(imperialRed)
                            .clipShape(Capsule())
                    }

                    VStack(spacing: 6) {
                        Image(selectedCloudPet?.fallbackAsset ?? "art_wangcai")
                            .resizable()
                            .scaledToFit()
                            .padding(6)
                            .frame(width: 88, height: 88)
                            .background(Color.white)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(gold, lineWidth: 2.5))
                            .shadow(color: .black.opacity(0.15), radius: 6, y: 3)

                        Text(partnerPetName.isEmpty ? "好友瑞兽" : partnerPetName)
                            .font(.system(size: 15, weight: .black, design: .serif))
                            .foregroundStyle(inkDark)
                        Text("家长：\(partnerOwnerName.isEmpty ? "好友" : partnerOwnerName)")
                            .font(.system(size: 9.5, design: .serif))
                            .foregroundStyle(inkDark.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity)
                }

                // 盟书判词 + 篆刻印章
                HStack(spacing: 10) {
                    Text(mode.blessingLine)
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .foregroundStyle(inkDark)
                        .lineSpacing(4)
                    Spacer()
                    VStack(spacing: 1) {
                        Text(mode.stampTop)
                        Text(mode.stampBot)
                    }
                    .font(.system(size: 10, weight: .black, design: .serif))
                    .foregroundStyle(Color(red: 0.99, green: 0.96, blue: 0.90))
                    .padding(6)
                    .background(imperialRed)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                    .rotationEffect(.degrees(-6))
                }
                .padding(12)
                .background(Color.white.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.55), lineWidth: 1))
            }
            .padding(16)
            .background(xuanBg)

            Text("盲盒契约 · 瑞兽晒宠圈子 | 谨以此帖为证")
                .font(.system(size: 9.5, weight: .bold, design: .serif))
                .foregroundStyle(gold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(imperialRed)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(imperialRed, lineWidth: 5))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.78), lineWidth: 1.2).padding(3))
        .shadow(color: .black.opacity(0.22), radius: 14, y: 8)
    }

    @MainActor
    private func renderPoster() {
        let renderer = ImageRenderer(content: alliancePosterCard.frame(width: 360).padding(14).background(theme.bgColor))
        renderer.scale = 3.0
        cachedImage = renderer.uiImage
    }

    @MainActor
    private func saveToPhotos() {
        if cachedImage == nil { renderPoster() }
        guard let img = cachedImage else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        Haptics.success()
        savedToast = "《\(mode.rawValue)》已保存到相册！"
    }
}
