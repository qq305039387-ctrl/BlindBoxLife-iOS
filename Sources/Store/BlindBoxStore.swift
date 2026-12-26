import SwiftUI
import UIKit

final class BlindBoxStore: ObservableObject {
    @Published var records: [ContractRecord] = []
    @Published var activeContract: ContractRecord?
    @Published var userNickname: String = "盲盒玩家"
    @Published var coins: Int = 120
    @Published var streakCount: Int = 0
    @Published var pityCounter: Int = 0
    @Published var themeMode: AppThemeMode = .xuanPaper {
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
    private let themeKey = "blindbox_theme_v8"
    private let selectedSkinKey = "blindbox_selected_skin_v8"
    private let purchasedSkinsKey = "blindbox_purchased_skins_v8"
    private let companionKey = "blindbox_companion_v8"
    private let accessoriesKey = "blindbox_accessories_v8"
    private let recentDrawnKey = "blindbox_recent_drawn_v8"
    private let blessingKey = "blindbox_blessing_v8"
    private let blessingDateKey = "blindbox_blessing_date_v8"
    private let freeRerollKey = "blindbox_free_reroll_v8"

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

    // 严苛防重复 6 联端盒
    func generateTray(category: BoxCategory, budget: BudgetFilter) -> [TrayBoxSlot] {
        let weightHints = ["手感偏沉 · 疑似大件", "摇起来叮当响", "轻盈蓬松 · 未知款", "盒身微温 · 气运旺", "重心偏下 · 很扎实", "极其神秘 · 毫无声响"]
        var usedInTray = Set<String>()
        var slots: [TrayBoxSlot] = []

        for idx in 1...6 {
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

    func isAccessoryUnlocked(_ acc: CompanionAccessory) -> Bool {
        if unlockedAccessories.contains(acc.rawValue) { return true }
        switch acc {
        case .none, .pigeonHat: return true
        case .goldIngot: return records.contains { $0.status == .completed && $0.item.category == .eat }
        case .sunglasses: return records.contains { $0.status == .completed && $0.item.category == .play }
        case .headphones: return records.contains { $0.status == .completed && $0.item.category == .learn }
        case .jadeRuyi: return records.contains { $0.status == .completed && $0.item.isHiddenSSR }
        }
    }

    func equipOrUnlockAccessory(_ acc: CompanionAccessory) -> Bool {
        if isAccessoryUnlocked(acc) {
            companion.accessory = acc
            saveCompanion()
            return true
        }
        guard spendCoins(acc.unlockCost) else { return false }
        unlockedAccessories.insert(acc.rawValue)
        UserDefaults.standard.set(Array(unlockedAccessories), forKey: accessoriesKey)
        companion.accessory = acc
        saveCompanion()
        return true
    }

    func isSkinUnlocked(_ skin: ReceiptSkin) -> Bool {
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
        if UserDefaults.standard.object(forKey: coinsKey) != nil { coins = UserDefaults.standard.integer(forKey: coinsKey) }
        streakCount = UserDefaults.standard.integer(forKey: streakKey)
        pityCounter = UserDefaults.standard.integer(forKey: pityKey)
        freeRerollTickets = UserDefaults.standard.integer(forKey: freeRerollKey)
        recentDrawnIDs = UserDefaults.standard.stringArray(forKey: recentDrawnKey) ?? []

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
