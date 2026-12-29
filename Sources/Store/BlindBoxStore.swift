import SwiftUI
import UIKit

final class BlindBoxStore: ObservableObject {
    @Published var records: [ContractRecord] = []
    @Published var activeContract: ContractRecord?
    @Published var userNickname: String = "盲盒玩家"
    @Published var coins: Int = 120
    @Published var streakCount: Int = 0
    @Published var pityCounter: Int = 0
    @Published var themeMode: AppThemeMode = .bentoTrendy {
        didSet { UserDefaults.standard.set(themeMode.rawValue, forKey: themeKey) }
    }
    @Published var selectedSkin: ReceiptSkin = .xuanPaper {
        didSet { UserDefaults.standard.set(selectedSkin.rawValue, forKey: selectedSkinKey) }
    }
    @Published var purchasedSkins: Set<String> = [ReceiptSkin.xuanPaper.rawValue]

    // Route A: 3D 角色与 .usdz 高精模型外挂
    @Published var companion: CompanionProfile = CompanionProfile()
    @Published var unlockedAccessories: Set<String> = [CompanionAccessory.none.rawValue, CompanionAccessory.pigeonHat.rawValue]

    // 三层防重复引擎
    @Published var recentDrawnIDs: [String] = []
    @Published var sessionRejectedIDs: Set<String> = []

    // 今日气运祝福与 Buff
    @Published var todayBlessing: FortuneBlessing? = nil
    @Published var todayBlessingDateStr: String = ""
    @Published var freeRerollTickets: Int = 0

    private let recordsKey = "blindbox_records_v8"
    private let nicknameKey = "blindbox_nickname_v8"
    private let coinsKey = "blindbox_coins_v8"
    private let streakKey = "blindbox_streak_v8"
    private let pityKey = "blindbox_pity_v8"
    private let themeKey = "blindbox_theme_v14"
    private let selectedSkinKey = "blindbox_selected_skin_v8"
    private let purchasedSkinsKey = "blindbox_purchased_skins_v8"
    private let companionKey = "blindbox_companion_v14"
    private let accessoriesKey = "blindbox_accessories_v8"
    private let recentDrawnKey = "blindbox_recent_drawn_v8"
    private let blessingKey = "blindbox_blessing_v8"
    private let blessingDateKey = "blindbox_blessing_date_v8"
    private let freeRerollKey = "blindbox_free_reroll_v8"


    // v10.0 自定义盲盒池 & 每日开屏黄历状态
    @Published var customItems: [BlindBoxItem] = []
    @Published var useCustomPoolOnly: Bool = false
    private let customItemsKey = "blindbox_custom_items_v10"
    private let splashDateKey = "blindbox_splash_date_v10"

    var shouldShowDailyAlmanacSplash: Bool {
        UserDefaults.standard.string(forKey: splashDateKey) != todayString
    }

    func markDailyAlmanacSplashShown() {
        UserDefaults.standard.set(todayString, forKey: splashDateKey)
    }

    func addCustomItem(category: BoxCategory, title: String, detail: String, penalty: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = BlindBoxItem(
            id: "custom_\(UUID().uuidString.prefix(8))",
            category: category,
            title: trimmed,
            detail: detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "来自你的专属自建盲盒池，拆开即刻出发！" : detail,
            clue: "这是你亲手放进自建盲盒池的心愿款。",
            quote: "自己埋下的彩蛋，拆开最不烧心。",
            rarity: .rare,
            budget: .any,
            durationMinutes: 120,
            penaltySuggestion: penalty.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "请好友喝一杯奶茶" : penalty,
            badgeSymbol: "star.fill",
            isCustomUserItem: true
        )
        customItems.insert(item, at: 0)
        saveCustomItems()
    }

    func deleteCustomItem(id: String) {
        customItems.removeAll { $0.id == id }
        saveCustomItems()
    }

    private func saveCustomItems() {
        if let encoded = try? JSONEncoder().encode(customItems) {
            UserDefaults.standard.set(encoded, forKey: customItemsKey)
        }
    }


    // v11.1 社交互坑：护驾免死金牌 & 双人 7 关连坐闯关会话
    @Published var shieldCardsCount: Int = 1
    @Published var lastShieldSender: String = "公测首发福利"
    @Published var coopSession: CoopChallengeSession? = nil
    private let shieldCountKey = "blindbox_shield_count_v11"
    private let shieldSenderKey = "blindbox_shield_sender_v11"
    private let coopSessionKey = "blindbox_coop_session_v11"

    func redeemShieldCard(_ payload: SocialCardPayload) {
        shieldCardsCount += 1
        lastShieldSender = payload.from
        UserDefaults.standard.set(shieldCardsCount, forKey: shieldCountKey)
        UserDefaults.standard.set(lastShieldSender, forKey: shieldSenderKey)
    }

    func applySabotageCard(_ payload: SocialCardPayload) -> ContractRecord {
        let sabotagedItem = BlindBoxItem(
            id: "atk_\(UUID().uuidString.prefix(8))",
            category: .doTask,
            title: payload.title,
            detail: "【微信暗算卡 · 来自 \(payload.from)】\(payload.detail)",
            clue: "好友 \(payload.from) 发动了暗算卡，强行篡改了你的盲盒！",
            quote: "防火防盗防损友，接招吧！",
            rarity: .superRare,
            budget: .any,
            durationMinutes: 90,
            penaltySuggestion: payload.penalty,
            badgeSymbol: "bolt.shield.fill"
        )
        if var session = coopSession {
            session.sabotageCount += 1
            coopSession = session
            saveCoopSession()
        }
        return createContract(
            item: sabotagedItem,
            isCoop: true,
            partnerName: payload.from,
            coopCode: "ATK",
            isCustomGift: true,
            giftFrom: "暗算 · \(payload.from)"
        )
    }

    func useShieldToClearActiveContract() -> ContractRecord? {
        guard shieldCardsCount > 0, var current = activeContract else { return nil }
        shieldCardsCount -= 1
        UserDefaults.standard.set(shieldCardsCount, forKey: shieldCountKey)

        current.status = .completed
        current.completedAt = Date()
        current.dailyFortuneTag = "护驾免死金牌通关（赠：\(lastShieldSender)）"
        updateRecord(current)
        activeContract = nil

        streakCount += 1
        UserDefaults.standard.set(streakCount, forKey: streakKey)
        addCompanionAffection(30)

        if var session = coopSession {
            session.shieldUsedCount += 1
            session.myClears += 1
            session.currentStage = min(7, session.currentStage + 1)
            coopSession = session
            saveCoopSession()
        }
        return current
    }

    func startCoopChallenge(partnerName: String, code: String, theme: CoopChallengeTheme) {
        let name = partnerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "神秘搭子" : partnerName
        let session = CoopChallengeSession(
            id: UUID().uuidString,
            code: code,
            partnerName: name,
            theme: theme,
            currentStage: 0,
            myClears: 0,
            partnerClears: 0,
            myFlakes: 0,
            partnerFlakes: 0,
            sabotageCount: 0,
            shieldUsedCount: 0,
            jointPenaltyCount: 0,
            createdAt: Date()
        )
        coopSession = session
        saveCoopSession()
    }

    func recordCoopProgress(isPartner: Bool, isFlake: Bool) {
        guard var session = coopSession else { return }
        if isFlake {
            if isPartner { session.partnerFlakes += 1 } else { session.myFlakes += 1 }
            session.jointPenaltyCount += 1
            // 连坐机制：放鸽子有惩罚退回一关（最低 0）
            session.currentStage = max(0, session.currentStage - 1)
        } else {
            if isPartner { session.partnerClears += 1 } else { session.myClears += 1 }
            session.currentStage = min(7, max(session.currentStage, min(session.myClears, session.partnerClears) + (session.myClears == session.partnerClears ? 0 : 1)))
        }
        coopSession = session
        saveCoopSession()
    }

    func resetCoopChallenge() {
        coopSession = nil
        UserDefaults.standard.removeObject(forKey: coopSessionKey)
    }

    private func saveCoopSession() {
        if let s = coopSession, let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: coopSessionKey)
        }
    }


    // v12.0 本命瑞兽档案 & 云吸宠图鉴圈子
    @Published var myPet: PetProfile? = nil
    @Published var useRealPetAsAvatar: Bool = true
    @Published var cloudPets: [PetProfile] = PetProfile.starterCloudPets
    private let myPetKey = "blindbox_my_pet_v12"
    private let useRealPetKey = "blindbox_use_real_pet_v12"
    private let cloudPetsKey = "blindbox_cloud_pets_v12"

    var myPetPhotoImage: UIImage? {
        guard let fn = myPet?.photoFilename else { return nil }
        return loadImage(filename: fn)
    }

    func saveMyPet(name: String, species: PetSpecies, breed: String, personalityTag: String, bio: String, photo: UIImage?) {
        var fn = myPet?.photoFilename
        if let img = photo {
            fn = saveImage(img, id: "my_pet_avatar")
        }
        let pet = PetProfile(
            id: myPet?.id ?? "my_pet_main",
            name: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "我家主子" : name,
            species: species,
            breed: breed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? species.rawValue : breed,
            ownerName: userNickname,
            personalityTag: personalityTag,
            bio: bio.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "今日份招财瑞兽，摸一下好运翻倍！" : bio,
            photoFilename: fn,
            fallbackAsset: species.defaultAsset,
            petCount: myPet?.petCount ?? 1
        )
        myPet = pet
        useRealPetAsAvatar = true
        UserDefaults.standard.set(true, forKey: useRealPetKey)
        if let data = try? JSONEncoder().encode(pet) {
            UserDefaults.standard.set(data, forKey: myPetKey)
        }
    }

    func toggleUseRealPetAvatar(_ enabled: Bool) {
        useRealPetAsAvatar = enabled
        UserDefaults.standard.set(enabled, forKey: useRealPetKey)
    }

    func addCloudPet(_ pet: PetProfile) {
        cloudPets.removeAll { $0.name == pet.name && $0.ownerName == pet.ownerName }
        cloudPets.insert(pet, at: 0)
        saveCloudPets()
    }

    func petCloudAnimal(id: String) {
        if let idx = cloudPets.firstIndex(where: { $0.id == id }) {
            cloudPets[idx].petCount += 1
            saveCloudPets()
        }
    }

    private func saveCloudPets() {
        if let data = try? JSONEncoder().encode(cloudPets) {
            UserDefaults.standard.set(data, forKey: cloudPetsKey)
        }
    }


    // v13.1 任务解锁 + PRO 会员商业化权益体系
    @Published var isProMember: Bool = false
    @Published var unlockedCharacters: Set<String> = [
        CompanionCharacter.mibao.rawValue,
        CompanionCharacter.orangeCat.rawValue,
        CompanionCharacter.wangcai.rawValue,
        CompanionCharacter.caishen.rawValue
    ]
    private let proMemberKey = "blindbox_pro_member_v13_1"
    private let unlockedCharsKey = "blindbox_unlocked_chars_v13_1"

    func activateProMember() {
        isProMember = true
        UserDefaults.standard.set(true, forKey: proMemberKey)
    }

    func isCharacterUnlocked(_ char: CompanionCharacter) -> Bool {
        if isProMember { return true }
        if unlockedCharacters.contains(char.rawValue) { return true }
        switch char {
        case .mibao, .orangeCat, .wangcai, .caishen: return true
        case .fortuna: return completedCount >= 2
        case .xiaoju:  return records.contains { $0.status == .completed && $0.item.category == .pet }
        case .yuelao:  return records.contains { $0.status == .completed && $0.isCoop }
        case .axing:   return streakCount >= 3
        case .tianguan: return completedCount >= 5
        }
    }

    func characterUnlockRequirement(_ char: CompanionCharacter) -> String {
        switch char {
        case .mibao, .orangeCat, .wangcai, .caishen: return "默认免费"
        case .fortuna: return "完成 2 次契约 或 80币/PRO解锁"
        case .xiaoju:  return "完成 1 次萌宠盲盒 或 80币/PRO解锁"
        case .yuelao:  return "完成 1 次同频契约 或 100币/PRO解锁"
        case .axing:   return "达成 3 连胜 或 120币/PRO解锁"
        case .tianguan: return "累计完成 5 次契约 或 150币/PRO解锁"
        }
    }

    func unlockCharacterWithCoins(_ char: CompanionCharacter) -> Bool {
        if isCharacterUnlocked(char) { return true }
        let cost = (char == .tianguan) ? 150 : ((char == .axing) ? 120 : 80)
        guard spendCoins(cost) else { return false }
        unlockedCharacters.insert(char.rawValue)
        UserDefaults.standard.set(Array(unlockedCharacters), forKey: unlockedCharsKey)
        return true
    }

    init() { loadData() }

    var completedCount: Int { records.filter { $0.status == .completed }.count }
    var abandonedCount: Int { records.filter { $0.status == .abandoned }.count }
    var unlockedItemIDs: Set<String> { Set(records.filter { $0.status == .completed }.map { $0.item.id }) }
    var pullsUntilGuaranteedSSR: Int { max(1, 10 - pityCounter) }

    var todayString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }

    var hasDrawnTodayBlessing: Bool { todayBlessing != nil && todayBlessingDateStr == todayString }
    var isSSRBoostActive: Bool { hasDrawnTodayBlessing && todayBlessing?.buffType == .ssrRateUp }
    var isCoinBoostActive: Bool { hasDrawnTodayBlessing && todayBlessing?.buffType == .coinBoost }

    var playerRankTitle: String {
        switch completedCount {
        case 0: return "契约萌新"
        case 1...4: return "活人感探险家"
        case 5...12: return "国风潮玩藏家"
        case 13...24: return "邪修大结果王"
        default: return "绝不反悔传说"
        }
    }

    var completionRateText: String {
        let finished = completedCount + abandonedCount
        guard finished > 0 else { return "100%" }
        return "\(Int((Double(completedCount) / Double(finished)) * 100))%"
    }

    var customUSDZURL: URL? {
        guard let filename = companion.customUSDZFilename else { return nil }
        let url = getDocumentsDirectory().appendingPathComponent(filename)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func importUSDZModel(from sourceURL: URL) -> Bool {
        let accessed = sourceURL.startAccessingSecurityScopedResource()
        defer { if accessed { sourceURL.stopAccessingSecurityScopedResource() } }
        let destFilename = "custom_model_\(Int(Date().timeIntervalSince1970)).usdz"
        let destURL = getDocumentsDirectory().appendingPathComponent(destFilename)
        do {
            try FileManager.default.copyItem(at: sourceURL, to: destURL)
            companion.customUSDZFilename = destFilename
            saveCompanion()
            return true
        } catch {
            return false
        }
    }

    func clearCustomUSDZ() {
        companion.customUSDZFilename = nil
        saveCompanion()
    }

    func claimTodayBlessing(_ blessing: FortuneBlessing) {
        let already = hasDrawnTodayBlessing
        todayBlessing = blessing
        todayBlessingDateStr = todayString
        if let encoded = try? JSONEncoder().encode(blessing) {
            UserDefaults.standard.set(encoded, forKey: blessingKey)
        }
        UserDefaults.standard.set(todayBlessingDateStr, forKey: blessingDateKey)

        if !already {
            switch blessing.buffType {
            case .freeReroll:
                freeRerollTickets += 1
                UserDefaults.standard.set(freeRerollTickets, forKey: freeRerollKey)
            case .warmBlessing:
                addCompanionAffection(30)
            default:
                break
            }
        }
    }

    func consumeFreeRerollTicket() -> Bool {
        guard freeRerollTickets > 0 else { return false }
        freeRerollTickets -= 1
        UserDefaults.standard.set(freeRerollTickets, forKey: freeRerollKey)
        return true
    }

    // 严苛防重复 6 联端盒（支持周边 3km LBS 真店 + 用户自建盲盒池 + 内置 88 款池）
    func generateTray(category: BoxCategory, budget: BudgetFilter, lbsItems: [BlindBoxItem] = []) -> [TrayBoxSlot] {
        let weightHints = ["手感偏沉 · 疑似大件", "摇起来叮当响", "轻盈蓬松 · 未知款", "盒身微温 · 气运旺", "重心偏下 · 很扎实", "极其神秘 · 毫无声响"]
        var usedInTray = Set<String>()
        var slots: [TrayBoxSlot] = []

        let catCustom = customItems.filter { $0.category == category }
        var lbsQueue = lbsItems.shuffled()
        var customQueue = catCustom.shuffled()

        for idx in 1...6 {
            // 1. 若开启周边 3km 实景模式且有真实 POI，优先装盒
            if !lbsQueue.isEmpty {
                let place = lbsQueue.removeFirst()
                usedInTray.insert(place.id)
                slots.append(TrayBoxSlot(id: idx, item: place, weightHint: place.addressHint ?? "周边 3km 真实好店"))
                continue
            }

            // 2. 若开启仅自建池或前2盒混入用户自建款
            if (useCustomPoolOnly && !catCustom.isEmpty) || (!customQueue.isEmpty && idx <= 2) {
                let picked = !customQueue.isEmpty ? customQueue.removeFirst() : catCustom.randomElement()!
                usedInTray.insert(picked.id)
                slots.append(TrayBoxSlot(id: idx, item: picked, weightHint: "自建心愿池 · 专属盲盒"))
                continue
            }

            // 3. 默认内置 88 款防重复抽签
            let strictExclude = usedInTray.union(sessionRejectedIDs).union(Set(recentDrawnIDs))
            let candidate = BlindBoxData.drawItem(
                category: category,
                budget: budget,
                forceSSR: (idx == 6 && pityCounter >= 9),
                ssrRateBoost: isSSRBoostActive,
                excludedIDs: strictExclude
            )
            let finalItem: BlindBoxItem
            if usedInTray.contains(candidate.id) || sessionRejectedIDs.contains(candidate.id) {
                finalItem = BlindBoxData.drawItem(category: category, budget: budget, ssrRateBoost: isSSRBoostActive, excludedIDs: usedInTray.union(sessionRejectedIDs))
            } else {
                finalItem = candidate
            }
            usedInTray.insert(finalItem.id)
            slots.append(TrayBoxSlot(id: idx, item: finalItem, weightHint: weightHints[(idx - 1) % weightHints.count]))
        }
        return slots
    }

    func rejectItemAndDrawReplacement(_ rejected: BlindBoxItem, category: BoxCategory, budget: BudgetFilter, currentTrayIDs: Set<String>) -> BlindBoxItem {
        sessionRejectedIDs.insert(rejected.id)
        if sessionRejectedIDs.count > 16 { sessionRejectedIDs = Set([rejected.id]) }
        let exclude = currentTrayIDs.union(sessionRejectedIDs).union(Set(recentDrawnIDs))
        let item = BlindBoxData.drawItem(category: category, budget: budget, ssrRateBoost: isSSRBoostActive, excludedIDs: exclude)
        if item.id == rejected.id {
            return BlindBoxData.drawItem(category: category, budget: budget, ssrRateBoost: isSSRBoostActive, excludedIDs: [rejected.id])
        }
        return item
    }

    func recordPullRarity(_ item: BlindBoxItem) {
        pityCounter = item.isHiddenSSR ? 0 : (pityCounter + 1)
        UserDefaults.standard.set(pityCounter, forKey: pityKey)
        recentDrawnIDs.removeAll { $0 == item.id }
        recentDrawnIDs.insert(item.id, at: 0)
        if recentDrawnIDs.count > 12 { recentDrawnIDs = Array(recentDrawnIDs.prefix(12)) }
        UserDefaults.standard.set(recentDrawnIDs, forKey: recentDrawnKey)
    }

    func saveCompanion() {
        if let encoded = try? JSONEncoder().encode(companion) {
            UserDefaults.standard.set(encoded, forKey: companionKey)
        }
    }

    func selectCharacter(_ char: CompanionCharacter) {
        companion.character = char
        companion.primaryColorIndex = char.defaultPrimaryColorIndex
        companion.outfitColorIndex = char.defaultOutfitColorIndex
        companion.customUSDZFilename = nil
        saveCompanion()
    }

    func addCompanionAffection(_ amount: Int) {
        companion.affectionXP += amount
        while companion.affectionXP >= 100 {
            companion.affectionXP -= 100
            companion.affectionLevel += 1
        }
        saveCompanion()
    }

    // 第一阶段公测限免：所有 3D 法宝配件与小票皮肤全部免费解锁
    func isAccessoryUnlocked(_ acc: CompanionAccessory) -> Bool {
        return true
    }

    func equipOrUnlockAccessory(_ acc: CompanionAccessory) -> Bool {
        companion.accessory = acc
        saveCompanion()
        return true
    }

    func isSkinUnlocked(_ skin: ReceiptSkin) -> Bool {
        if isProMember { return true }
        if purchasedSkins.contains(skin.rawValue) { return true }
        switch skin {
        case .xuanPaper: return true
        case .cinnabarRed: return completedCount >= 2
        case .obsidianGold: return streakCount >= 3
        }
    }

    func unlockSkinWithCoins(_ skin: ReceiptSkin) -> Bool {
        if isSkinUnlocked(skin) {
            selectedSkin = skin
            return true
        }
        guard spendCoins(skin.unlockCoinCost) else { return false }
        purchasedSkins.insert(skin.rawValue)
        UserDefaults.standard.set(Array(purchasedSkins), forKey: purchasedSkinsKey)
        selectedSkin = skin
        return true
    }

    func spendCoins(_ amount: Int) -> Bool {
        guard coins >= amount else { return false }
        coins -= amount
        UserDefaults.standard.set(coins, forKey: coinsKey)
        return true
    }

    func createContract(item: BlindBoxItem, isCoop: Bool = false, partnerName: String? = nil, coopCode: String? = nil, isCustomGift: Bool = false, giftFrom: String? = nil) -> ContractRecord {
        let now = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let serial = "NO.\(formatter.string(from: now))-\(String(format: "%03d", records.count + 1))"
        let deadline = now.addingTimeInterval(TimeInterval(item.durationMinutes * 60))
        let golden = GoldenSlotEvent.current(date: now)
        let lunar = LunarAlmanacInfo.today(date: now)
        let blessingTag = hasDrawnTodayBlessing
            ? "\(todayBlessing?.deityName ?? "") · \(todayBlessing?.shortTag ?? "")"
            : "\(lunar.solarTermHint) · 宜\(lunar.yiList.first ?? "觅食")"

        let record = ContractRecord(
            id: UUID().uuidString,
            serialNumber: serial,
            item: item,
            createdAt: now,
            deadline: deadline,
            status: .active,
            completedAt: nil,
            photoFilename: nil,
            partnerName: partnerName,
            isCoop: isCoop,
            coopCode: coopCode,
            isCustomGift: isCustomGift,
            giftFrom: giftFrom,
            dailyFortuneTag: blessingTag,
            lunarDateStamp: "\(lunar.lunarYearGanZhi) \(lunar.lunarMonthDay)",
            goldenSlotBonus: golden.isBonusActive
        )
        activeContract = record
        records.insert(record, at: 0)
        sessionRejectedIDs.removeAll()
        saveData()
        return record
    }

    func completeActiveContract(with image: UIImage?) -> ContractRecord? {
        guard var current = activeContract else { return nil }
        if let image = image { current.photoFilename = saveImage(image, id: current.id) }
        current.status = .completed
        current.completedAt = Date()
        updateRecord(current)
        activeContract = nil

        var reward = Double(current.item.rarity.coinReward)
        if current.goldenSlotBonus { reward *= 2.0 }
        if isCoinBoostActive { reward *= 1.5 }
        coins += Int(reward)
        streakCount += 1
        UserDefaults.standard.set(coins, forKey: coinsKey)
        UserDefaults.standard.set(streakCount, forKey: streakKey)

        addCompanionAffection(35)
        if var session = coopSession {
            session.myClears += 1
            session.currentStage = min(7, session.currentStage + 1)
            coopSession = session
            saveCoopSession()
        }
        if companion.accessory == .pigeonHat {
            companion.accessory = .none
            saveCompanion()
        }
        return current
    }

    func abandonActiveContract(wheelPenalty: String? = nil) -> ContractRecord? {
        guard var current = activeContract else { return nil }
        current.status = .abandoned
        current.completedAt = Date()
        current.wheelPenalty = wheelPenalty
        updateRecord(current)
        activeContract = nil
        streakCount = 0
        UserDefaults.standard.set(streakCount, forKey: streakKey)
        if var session = coopSession {
            session.myFlakes += 1
            session.jointPenaltyCount += 1
            session.currentStage = max(0, session.currentStage - 1)
            coopSession = session
            saveCoopSession()
        }
        companion.accessory = .pigeonHat
        saveCompanion()
        return current
    }

    func updateNickname(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            userNickname = trimmed
            UserDefaults.standard.set(trimmed, forKey: nicknameKey)
        }
    }

    static func encodeCustomGift(_ payload: CustomGiftPayload) -> String? {
        guard let data = try? JSONEncoder().encode(payload) else { return nil }
        return "BBX:" + data.base64EncodedString()
    }

    static func decodeCustomGift(_ code: String) -> CustomGiftPayload? {
        let cleaned = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleaned.hasPrefix("BBX:"), let data = Data(base64Encoded: String(cleaned.dropFirst(4))) else { return nil }
        return try? JSONDecoder().decode(CustomGiftPayload.self, from: data)
    }

    private func updateRecord(_ updated: ContractRecord) {
        if let idx = records.firstIndex(where: { $0.id == updated.id }) { records[idx] = updated }
        else { records.insert(updated, at: 0) }
        saveData()
    }

    private func saveData() {
        if let encoded = try? JSONEncoder().encode(records) { UserDefaults.standard.set(encoded, forKey: recordsKey) }
    }

    private func loadData() {
        if let savedName = UserDefaults.standard.string(forKey: nicknameKey) { userNickname = savedName }
        isProMember = UserDefaults.standard.bool(forKey: proMemberKey)
        if let savedChars = UserDefaults.standard.stringArray(forKey: unlockedCharsKey) {
            unlockedCharacters = Set(savedChars)
            unlockedCharacters.insert(CompanionCharacter.caishen.rawValue)
            unlockedCharacters.insert(CompanionCharacter.wangcai.rawValue)
            unlockedCharacters.insert(CompanionCharacter.mibao.rawValue)
            unlockedCharacters.insert(CompanionCharacter.orangeCat.rawValue)
        }
        if UserDefaults.standard.object(forKey: coinsKey) != nil { coins = UserDefaults.standard.integer(forKey: coinsKey) }
        streakCount = UserDefaults.standard.integer(forKey: streakKey)
        pityCounter = UserDefaults.standard.integer(forKey: pityKey)
        freeRerollTickets = UserDefaults.standard.integer(forKey: freeRerollKey)
        recentDrawnIDs = UserDefaults.standard.stringArray(forKey: recentDrawnKey) ?? []
        if UserDefaults.standard.object(forKey: shieldCountKey) != nil {
            shieldCardsCount = UserDefaults.standard.integer(forKey: shieldCountKey)
        }
        if let sender = UserDefaults.standard.string(forKey: shieldSenderKey) {
            lastShieldSender = sender
        }
        if let petData = UserDefaults.standard.data(forKey: myPetKey),
           let decodedPet = try? JSONDecoder().decode(PetProfile.self, from: petData) {
            myPet = decodedPet
        }
        if UserDefaults.standard.object(forKey: useRealPetKey) != nil {
            useRealPetAsAvatar = UserDefaults.standard.bool(forKey: useRealPetKey)
        }
        if let cloudData = UserDefaults.standard.data(forKey: cloudPetsKey),
           let decodedCloud = try? JSONDecoder().decode([PetProfile].self, from: cloudData), !decodedCloud.isEmpty {
            cloudPets = decodedCloud
        }
        if let coopData = UserDefaults.standard.data(forKey: coopSessionKey),
           let decodedCoop = try? JSONDecoder().decode(CoopChallengeSession.self, from: coopData) {
            coopSession = decodedCoop
        }
        if let customData = UserDefaults.standard.data(forKey: customItemsKey),
           let decodedCustom = try? JSONDecoder().decode([BlindBoxItem].self, from: customData) {
            customItems = decodedCustom
        }

        if let tRaw = UserDefaults.standard.string(forKey: themeKey), let mode = AppThemeMode(rawValue: tRaw) { themeMode = mode }
        if let sRaw = UserDefaults.standard.string(forKey: selectedSkinKey), let skin = ReceiptSkin(rawValue: sRaw) { selectedSkin = skin }
        if let savedSkins = UserDefaults.standard.stringArray(forKey: purchasedSkinsKey) {
            purchasedSkins = Set(savedSkins)
            purchasedSkins.insert(ReceiptSkin.xuanPaper.rawValue)
        }
        if let compData = UserDefaults.standard.data(forKey: companionKey),
           let decodedComp = try? JSONDecoder().decode(CompanionProfile.self, from: compData) {
            companion = decodedComp
        }
        if let savedAcc = UserDefaults.standard.stringArray(forKey: accessoriesKey) {
            unlockedAccessories = Set(savedAcc)
            unlockedAccessories.insert(CompanionAccessory.none.rawValue)
            unlockedAccessories.insert(CompanionAccessory.pigeonHat.rawValue)
        }
        if let bDate = UserDefaults.standard.string(forKey: blessingDateKey),
           let bData = UserDefaults.standard.data(forKey: blessingKey),
           let decodedBlessing = try? JSONDecoder().decode(FortuneBlessing.self, from: bData) {
            todayBlessingDateStr = bDate
            todayBlessing = decodedBlessing
        }
        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([ContractRecord].self, from: data) {
            records = decoded
            activeContract = decoded.first(where: { $0.status == .active })
        }
    }

    func saveImage(_ image: UIImage, id: String) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.85) else { return nil }
        let filename = "photo_\(id).jpg"
        try? data.write(to: getDocumentsDirectory().appendingPathComponent(filename))
        return filename
    }

    func loadImage(filename: String?) -> UIImage? {
        guard let filename = filename else { return nil }
        return UIImage(contentsOfFile: getDocumentsDirectory().appendingPathComponent(filename).path)
    }

    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
