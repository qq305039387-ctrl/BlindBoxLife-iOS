import SwiftUI

enum AppThemeMode: String, Codable, CaseIterable {
    case xuanPaper = "宣纸米白"
    case obsidianInk = "玄墨炭黑"

    var colorScheme: ColorScheme {
        self == .obsidianInk ? .dark : .light
    }

    var bgColor: Color {
        self == .obsidianInk
        ? Color(red: 0.078, green: 0.078, blue: 0.086)   // 玄墨 #141416
        : Color(red: 0.957, green: 0.937, blue: 0.902)   // 宣纸 #F4EFE6
    }

    var surfaceColor: Color {
        self == .obsidianInk
        ? Color(red: 0.122, green: 0.120, blue: 0.130)
        : Color(red: 0.988, green: 0.980, blue: 0.962)
    }

    var primaryText: Color {
        self == .obsidianInk
        ? Color(red: 0.945, green: 0.925, blue: 0.890)
        : Color(red: 0.118, green: 0.112, blue: 0.105)
    }

    var secondaryText: Color {
        self == .obsidianInk ? Color(red: 0.94, green: 0.92, blue: 0.88).opacity(0.56) : Color(red: 0.18, green: 0.16, blue: 0.14).opacity(0.55)
    }

    var hairlineBorder: Color {
        self == .obsidianInk ? Color(red: 0.78, green: 0.64, blue: 0.32).opacity(0.24) : Color(red: 0.24, green: 0.20, blue: 0.16).opacity(0.14)
    }

    var cinnabar: Color { Color(red: 0.722, green: 0.196, blue: 0.153) } // 朱砂红 #B83227
    var matteGold: Color { Color(red: 0.784, green: 0.635, blue: 0.322) } // 哑光鎏金 #C8A252
    var celadon: Color { Color(red: 0.365, green: 0.545, blue: 0.510) }   // 天青 #5D8B82
}

enum ReceiptSkin: String, Codable, CaseIterable, Identifiable {
    case xuanPaper = "宣纸素笺"
    case cinnabarRed = "朱砂御制"
    case obsidianGold = "玄墨鎏金"

    var id: String { rawValue }

    var unlockRequirementText: String {
        switch self {
        case .xuanPaper: return "默认解锁"
        case .cinnabarRed: return "累计完成 2 次 或 80 币解锁"
        case .obsidianGold: return "连胜 3 次 或 150 币解锁"
        }
    }

    var unlockCoinCost: Int {
        switch self {
        case .xuanPaper: return 0
        case .cinnabarRed: return 80
        case .obsidianGold: return 150
        }
    }

    var paperBackground: Color {
        switch self {
        case .xuanPaper: return Color(red: 0.968, green: 0.948, blue: 0.912)
        case .cinnabarRed: return Color(red: 0.650, green: 0.165, blue: 0.145)
        case .obsidianGold: return Color(red: 0.095, green: 0.095, blue: 0.105)
        }
    }

    var inkPrimary: Color {
        switch self {
        case .xuanPaper: return Color(red: 0.12, green: 0.11, blue: 0.10)
        case .cinnabarRed: return Color(red: 0.96, green: 0.88, blue: 0.72)
        case .obsidianGold: return Color(red: 0.90, green: 0.80, blue: 0.56)
        }
    }

    var inkSecondary: Color { inkPrimary.opacity(0.58) }
}

enum Rarity: String, Codable, CaseIterable {
    case common = "N"
    case rare = "R"
    case superRare = "SR"
    case hiddenSSR = "SSR"

    var label: String {
        switch self {
        case .common: return "N · 日常不烧心"
        case .rare: return "R · 夯爆惊喜款"
        case .superRare: return "SR · 邪修限定款"
        case .hiddenSSR: return "SSR · 隐藏大结果"
        }
    }

    var color: Color {
        switch self {
        case .common: return Color(red: 0.48, green: 0.52, blue: 0.54)
        case .rare: return Color(red: 0.24, green: 0.52, blue: 0.48)
        case .superRare: return Color(red: 0.72, green: 0.20, blue: 0.16)
        case .hiddenSSR: return Color(red: 0.78, green: 0.62, blue: 0.24)
        }
    }

    var coinReward: Int {
        switch self {
        case .common: return 20
        case .rare: return 35
        case .superRare: return 65
        case .hiddenSSR: return 150
        }
    }
}

enum BoxCategory: String, CaseIterable, Codable, Identifiable {
    case eat = "今天吃什么"
    case play = "今天去哪玩"
    case learn = "今天学什么"
    case doTask = "今天做什么"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .eat: return "觅食"
        case .play: return "游历"
        case .learn: return "修身"
        case .doTask: return "行乐"
        }
    }

    var icon: String {
        switch self {
        case .eat: return "fork.knife"
        case .play: return "safari.fill"
        case .learn: return "book.closed.fill"
        case .doTask: return "sparkles"
        }
    }

    // 新中式传统矿物专色：朱砂、天青、靛青、琥珀
    var accentColor: Color {
        switch self {
        case .eat: return Color(red: 0.722, green: 0.196, blue: 0.153)    // 朱砂红
        case .play: return Color(red: 0.235, green: 0.478, blue: 0.435)   // 天青绿
        case .learn: return Color(red: 0.165, green: 0.275, blue: 0.482)  // 靛青蓝
        case .doTask: return Color(red: 0.690, green: 0.435, blue: 0.196) // 琥珀褐金
        }
    }

    var secondaryShade: Color {
        switch self {
        case .eat: return Color(red: 0.54, green: 0.13, blue: 0.11)
        case .play: return Color(red: 0.15, green: 0.34, blue: 0.31)
        case .learn: return Color(red: 0.10, green: 0.18, blue: 0.34)
        case .doTask: return Color(red: 0.50, green: 0.30, blue: 0.12)
        }
    }

    var gradientColors: [Color] { [accentColor, secondaryShade] }
}

enum BudgetFilter: String, CaseIterable, Codable, Identifiable {
    case any = "全部"
    case low = "30元内"
    case mid = "100元内"

    var id: String { rawValue }
}

struct BlindBoxItem: Identifiable, Codable, Hashable {
    let id: String
    let category: BoxCategory
    let title: String
    let detail: String
    let clue: String
    let quote: String
    let rarity: Rarity
    let budget: BudgetFilter
    let durationMinutes: Int
    let penaltySuggestion: String
    let badgeSymbol: String

    var isHiddenSSR: Bool { rarity == .hiddenSSR }
}

struct TrayBoxSlot: Identifiable {
    let id: Int
    let item: BlindBoxItem
    let weightHint: String
    var isPeeked: Bool = false
}

enum ContractStatus: String, Codable {
    case active
    case completed
    case abandoned
}

struct ContractRecord: Identifiable, Codable {
    let id: String
    let serialNumber: String
    let item: BlindBoxItem
    let createdAt: Date
    let deadline: Date
    var status: ContractStatus
    var completedAt: Date?
    var photoFilename: String?
    var partnerName: String?
    var isCoop: Bool
    var coopCode: String?
    var isCustomGift: Bool = false
    var giftFrom: String? = nil
    var wheelPenalty: String? = nil
    var dailyFortuneTag: String? = nil
    var lunarDateStamp: String? = nil
    var goldenSlotBonus: Bool = false
}

struct CustomGiftPayload: Codable {
    let from: String
    let title: String
    let detail: String
    let penalty: String
    let minutes: Int
}

struct GiftTemplate: Identifiable {
    let id = UUID()
    let tag: String
    let title: String
    let detail: String
    let penalty: String
}

struct PenaltyWheelItem: Identifiable {
    let id = UUID()
    let shortTitle: String
    let fullDetail: String
    let tag: String
    let color: Color
}

struct GoldenSlotEvent {
    let title: String
    let subtitle: String
    let badge: String
    let targetCategory: BoxCategory
    let isBonusActive: Bool

    static func current(date: Date = Date()) -> GoldenSlotEvent {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: date)
        let minute = cal.component(.minute, from: date)
        let weekday = cal.component(.weekday, from: date)
        let isWeekend = (weekday == 1 || weekday == 7)

        if (hour == 11) || (hour == 12) || (hour == 13 && minute <= 30) {
            return GoldenSlotEvent(title: "午时干饭限定", subtitle: "11:00-13:30 核销双倍盲盒币", badge: "午时 2X", targetCategory: .eat, isBonusActive: true)
        } else if hour >= 21 || hour < 3 {
            return GoldenSlotEvent(title: "亥时深夜限定", subtitle: "21:00-03:00 核销双倍盲盒币", badge: "亥时 2X", targetCategory: .doTask, isBonusActive: true)
        } else if isWeekend {
            return GoldenSlotEvent(title: "休沐 48H 周末限定", subtitle: "周末游历盲盒享双倍奖励", badge: "休沐 2X", targetCategory: .play, isBonusActive: true)
        } else {
            return GoldenSlotEvent(title: "午时/亥时开启双倍", subtitle: "黄金时辰打卡可获 2X 盲盒币", badge: "吉时开放", targetCategory: .eat, isBonusActive: false)
        }
    }
}

struct SocialCopyGenerator {
    static func captions(for record: ContractRecord) -> [String] {
        let lunar = record.lunarDateStamp ?? LunarAlmanacInfo.today().lunarMonthDay
        if record.status == .abandoned {
            let penalty = record.wheelPenalty ?? record.item.penaltySuggestion
            return [
                "【\(lunar) · 鸽王留念】本想靠盲盒治拖延，结果治好了我的脸皮😂 惩罚已接：\(penalty) #盲盒契约 #今日鸽王",
                "嘴上说着什么都行，真抽到【\(record.item.title)】跑得比谁都快！愿赌服输，评论区监督我受罚！ #盲盒契约"
            ]
        } else if record.isCoop {
            let partner = record.partnerName ?? "搭子"
            return [
                "【\(lunar) · 双人同频】治好了我和\(partner)的“随便吃点啥”绝症！被盲盒安排去【\(record.item.title)】，活人感拉满✨ #盲盒契约 #新中式拍立得",
                "别问今天去哪了，问就是盲盒和黄历逼的！和\(partner)一起拿下今日大结果！ #盲盒契约"
            ]
        } else {
            return [
                "【\(lunar) · 今日大结果】把决定权交给盲盒，拍立得已显影：【\(record.item.title)】。不内耗，不烧心，爱你老己✨ #盲盒契约 #新中式拍立得 #今日气运",
                "按手印、拆盲盒、拍立得定格今日份生活彩蛋：【\(record.item.title)】！这波中式美学小票直接夯爆了✨ #盲盒契约 #生活方式"
            ]
        }
    }
}
