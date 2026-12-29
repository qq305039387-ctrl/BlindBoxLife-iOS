import SwiftUI
import PhotosUI
import UIKit

struct PetCircleHubView: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss

    @State private var subTab = 0 // 0: 我的本命瑞兽, 1: 好友云吸宠图鉴
    @State private var petName = ""
    @State private var petSpecies: PetSpecies = .cat
    @State private var petBreed = ""
    @State private var personalityTag = "招财进宝"
    @State private var petBio = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var pickedUIImage: UIImage?

    @State private var importCode = ""
    @State private var showAllianceSheet = false
    @State private var toastMsg = ""

    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                VStack(spacing: 12) {
                    Picker("晒宠圈子", selection: $subTab) {
                        Text("我的本命瑞兽").tag(0)
                        Text("云吸宠图鉴 (\(store.cloudPets.count))").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 18)
                    .padding(.top, 6)

                    if subTab == 0 {
                        myPetEditorView
                    } else {
                        cloudPetDexView
                    }
                }
            }
            .navigationTitle("瑞兽晒宠圈子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .onAppear { loadExistingPet() }
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run {
                            pickedUIImage = img
                        }
                    }
                }
            }
            .sheet(isPresented: $showAllianceSheet) { PetAlliancePosterView() }
        }
    }

    private var myPetEditorView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                // 宠物头像选择区
                VStack(spacing: 10) {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        ZStack(alignment: .bottomTrailing) {
                            Group {
                                if let img = pickedUIImage ?? store.myPetPhotoImage {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Image(petSpecies.defaultAsset)
                                        .resizable()
                                        .scaledToFit()
                                        .padding(10)
                                }
                            }
                            .frame(width: 112, height: 112)
                            .background(theme.surfaceColor)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(theme.matteGold, lineWidth: 2.5))
                            .shadow(color: .black.opacity(0.15), radius: 8, y: 4)

                            Image(systemName: "camera.fill")
                                .font(.caption.bold())
                                .padding(7)
                                .background(theme.cinnabar)
                                .foregroundStyle(.white)
                                .clipShape(Circle())
                        }
                    }

                    Text("点击上传自家真猫/真狗照片，请进神龛与首页")
                        .font(.caption2)
                        .foregroundStyle(theme.secondaryText)
                }
                .padding(.top, 4)

                // 档案表单
                VStack(spacing: 10) {
                    Picker("物种", selection: $petSpecies) {
                        ForEach(PetSpecies.allCases) { sp in
                            Text(sp.rawValue).tag(sp)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack(spacing: 8) {
                        TextField("主子大名（如：咪宝）", text: $petName)
                            .font(.subheadline)
                            .padding(11)
                            .background(theme.bgColor)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        TextField("品种（如：狸花猫）", text: $petBreed)
                            .font(.subheadline)
                            .padding(11)
                            .background(theme.bgColor)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // 性格梗标签
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(PetProfile.personalityPresets, id: \.self) { tag in
                                Button {
                                    personalityTag = tag
                                    Haptics.selection()
                                } label: {
                                    Text(tag)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(personalityTag == tag ? theme.cinnabar : theme.bgColor)
                                        .foregroundStyle(personalityTag == tag ? .white : theme.primaryText)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    TextField("一句晒宠宣言（可选）", text: $petBio)
                        .font(.subheadline)
                        .padding(11)
                        .background(theme.bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Toggle("用自家真宠坐镇首页与神龛", isOn: Binding(
                        get: { store.useRealPetAsAvatar },
                        set: { store.toggleUseRealPetAvatar($0) }
                    ))
                    .font(.caption.bold())
                    .tint(theme.cinnabar)

                    Button {
                        store.saveMyPet(
                            name: petName,
                            species: petSpecies,
                            breed: petBreed,
                            personalityTag: personalityTag,
                            bio: petBio,
                            photo: pickedUIImage
                        )
                        SoundEngine.shared.playBlessingBell()
                        toastMsg = "本命瑞兽档案已保存！已请进首页与神龛！"
                    } label: {
                        Text("保存《本命瑞兽档案》")
                            .font(.system(size: 15, weight: .bold, design: .serif))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(theme.cinnabar)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.matteGold, lineWidth: 1.2))
                    }
                }
                .padding(16)
                .ornateCard(theme: theme)
                .padding(.horizontal, 18)

                // 快捷互动：发微信晒名帖 & 生成结亲/拜把子盟书
                HStack(spacing: 10) {
                    Button {
                        guard let pet = store.myPet, let code = PetCardCodec.encode(pet) else {
                            toastMsg = "请先点击上方保存你的本命瑞兽档案！"
                            return
                        }
                        let msg = "【盲盒契约 · 本命瑞兽名帖🐾】来云吸我家「\(pet.name)」（\(pet.breed) · \(pet.personalityTag)）！复制口令打开 App →「同频」→「瑞兽晒宠圈子」收入你的云吸宠图鉴：\(code)"
                        _ = SocialBridge.openWeChat(copyText: msg)
                        toastMsg = "瑞兽名帖口令已复制并拉起微信！"
                    } label: {
                        Label("发微信晒名帖", systemImage: "message.fill")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(Color(red: 0.14, green: 0.62, blue: 0.34))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }

                    Button {
                        showAllianceSheet = true
                    } label: {
                        Label("结亲 / 拜把子帖", systemImage: "heart.circle.fill")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(theme.surfaceColor)
                            .foregroundStyle(theme.cinnabar)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.cinnabar.opacity(0.6), lineWidth: 1.2))
                    }
                }
                .padding(.horizontal, 18)

                if !toastMsg.isEmpty {
                    Text(toastMsg).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                }
            }
            .padding(.bottom, 26)
        }
    }

    private var cloudPetDexView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                // 收录好友瑞兽口令
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("收录好友的《瑞兽名帖》口令（BBX-PET:）")
                            .font(.caption.bold())
                            .foregroundStyle(theme.primaryText)
                        Spacer()
                        Button("读取剪贴板") {
                            if let clip = UIPasteboard.general.string {
                                importCode = clip
                                Haptics.light()
                            }
                        }
                        .font(.caption2.bold())
                        .foregroundStyle(theme.cinnabar)
                    }

                    HStack(spacing: 8) {
                        TextField("粘贴好友微信发来的口令", text: $importCode)
                            .font(.caption)
                            .padding(10)
                            .background(theme.bgColor)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Button("收入图鉴") {
                            if let decoded = PetCardCodec.decode(from: importCode) {
                                store.addCloudPet(decoded)
                                SoundEngine.shared.playBlessingBell()
                                toastMsg = "已将「\(decoded.name)」收入云吸宠图鉴！"
                                importCode = ""
                            } else {
                                toastMsg = "未识别到有效的 BBX-PET: 口令"
                                Haptics.warning()
                            }
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .background(theme.cinnabar)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(14)
                .ornateCard(theme: theme)
                .padding(.horizontal, 18)

                if !toastMsg.isEmpty {
                    Text(toastMsg).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                }

                // 云吸宠图鉴列表
                ForEach(store.cloudPets) { cp in
                    HStack(spacing: 12) {
                        Image(cp.fallbackAsset)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 58, height: 58)
                            .background(theme.bgColor)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(theme.matteGold, lineWidth: 1.5))

                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(cp.name)
                                    .font(.system(size: 16, weight: .black, design: .serif))
                                    .foregroundStyle(theme.primaryText)
                                Text(cp.personalityTag)
                                    .font(.system(size: 9.5, weight: .bold))
                                    .padding(.horizontal, 7).padding(.vertical, 2)
                                    .background(theme.cinnabar.opacity(0.14))
                                    .foregroundStyle(theme.cinnabar)
                                    .clipShape(Capsule())
                            }
                            Text("\(cp.breed) · 铲屎官：\(cp.ownerName)")
                                .font(.caption2)
                                .foregroundStyle(theme.secondaryText)
                            Text("“\(cp.bio)”")
                                .font(.caption2.italic())
                                .foregroundStyle(theme.secondaryText)
                                .lineLimit(1)
                        }

                        Spacer()

                        Button {
                            store.petCloudAnimal(id: cp.id)
                            SoundEngine.shared.playCompanionInteract(isCat: cp.species == .cat, isDog: cp.species == .dog)
                            toastMsg = "云撸了「\(cp.name)」并投喂了\(cp.species.treatName)！"
                        } label: {
                            VStack(spacing: 2) {
                                Image(systemName: "heart.fill").font(.caption)
                                Text("云撸 \(cp.petCount)")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            }
                            .padding(.horizontal, 10).padding(.vertical, 8)
                            .background(theme.cinnabar)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding(14)
                    .ornateCard(theme: theme)
                    .padding(.horizontal, 18)
                }
            }
            .padding(.bottom, 26)
        }
    }

    private func loadExistingPet() {
        if let pet = store.myPet {
            petName = pet.name
            petSpecies = pet.species
            petBreed = pet.breed
            personalityTag = pet.personalityTag
            petBio = pet.bio
        }
    }
}
