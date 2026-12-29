import SwiftUI
import UIKit

enum CompanionCharacter: String, Codable, CaseIterable, Identifiable {
    case mibao = "锦鲤 · 中华狸花猫"
    case orangeCat = "橘宝 · 橘斑萌虎"
    case wangcai = "大黄 · 中华田园犬"
    case caishen = "财神爷 · 招财进宝"
    case fortuna = "幸运女神 · 如意降福"
    case yuelao = "月老 · 红线良缘"
    case tianguan = "天官挡煞 · 诸邪避易"
    case xiaoju = "小橘 · 新中式少女"
    case axing = "阿星 · 青衫少年"

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .mibao: return "锦鲤狸花"
        case .orangeCat: return "橘斑萌虎"
        case .wangcai: return "招福大黄"
        case .caishen: return "财神爷"
        case .fortuna: return "幸运女神"
        case .yuelao: return "月老"
        case .tianguan: return "天官挡煞"
        case .xiaoju: return "小橘"
        case .axing: return "阿星"
        }
    }

    var isPet: Bool { self == .wangcai || self == .mibao || self == .orangeCat }
    var isDog: Bool { self == .wangcai }
    var isCat: Bool { self == .mibao || self == .orangeCat }
    var isDeity: Bool {
        switch self {
        case .caishen, .fortuna, .yuelao, .tianguan: return true
        default: return false
        }
    }

    var roleTag: String {
        switch self {
        case .mibao: return "中华狸花猫"
        case .orangeCat: return "胖橘萌虎"
        case .wangcai: return "中华田园犬"
        case .caishen: return "正财守护"
        case .fortuna: return "欧气女神"
        case .yuelao: return "良缘红线"
        case .tianguan: return "挡煞护体"
        case .xiaoju: return "国风少女"
        case .axing: return "青衫少年"
        }
    }

    var videoPrefix: String {
        switch self {
        case .mibao: return "mibao"
        case .orangeCat: return "orangecat"
        case .wangcai: return "wangcai"
        case .caishen: return "caishen"
        case .fortuna: return "fortuna"
        case .yuelao: return "yuelao"
        case .tianguan: return "tianguan"
        case .xiaoju: return "xiaoju"
        case .axing: return "axing"
        }
    }

    var assetImageName: String {
        switch self {
        case .mibao: return "art_plinth_lihua"
        case .orangeCat: return "art_plinth_orange"
        case .wangcai: return "art_wangcai"
        case .caishen: return "art_caishen"
        case .fortuna: return "art_fortuna"
        case .yuelao: return "art_yuelao"
        case .tianguan: return "art_tianguan"
        case .xiaoju: return "art_xiaoju"
        case .axing: return "art_axing"
        }
    }

    var icon: String {
        switch self {
        case .mibao, .orangeCat, .wangcai: return "pawprint.fill"
        case .caishen: return "yensign.circle.fill"
        case .fortuna: return "sparkles"
        case .yuelao: return "heart.circle.fill"
        case .tianguan: return "shield.lefthalf.filled"
        case .xiaoju, .axing: return "figure.stand"
        }
    }

    var defaultPrimaryColorIndex: Int {
        switch self {
        case .mibao: return 0
        case .orangeCat: return 3
        case .wangcai: return 3
        case .caishen: return 0
        case .fortuna: return 0
        case .yuelao: return 1
        case .tianguan: return 0
        case .xiaoju: return 2
        case .axing: return 0
        }
    }

    var defaultOutfitColorIndex: Int {
        switch self {
        case .mibao: return 2
        case .orangeCat: return 0
        case .wangcai: return 0
        case .caishen: return 0
        case .fortuna: return 1
        case .yuelao: return 2
        case .tianguan: return 3
        case .xiaoju: return 1
        case .axing: return 2
        }
    }

    var pokeLines: [String] {
        switch self {
        case .mibao: return ["喵呜！来跟我击个掌，今日限定盲盒绝不踩雷~", "摸摸我的小爪垫，水逆和烦恼统统退散！", "哼，开出特赏记得晚上加罐罐哦！"]
        case .orangeCat: return ["橘座在此！按爪签契约，今天吃顿好的不许省！", "十个橘猫九个胖，还有一个在拆盲盒~", "击掌成功！本橘保佑你今天欧气爆表！"]
        case .wangcai: return ["汪呜！摇摇黄铜铃，好运全来找你！", "带我去周边 3km 觅食吧主人！", "汪！不许放鸽子哦！"]
        case .caishen: return ["恭喜发财！今日正财偏财皆向你奔来！", "摸摸元宝，钱包鼓鼓不烧心！", "快去拆盲盒，今日财神方位大吉！"]
        case .fortuna: return ["如意在手，今日水逆统统退散~", "欧皇光环已为你点亮，去抽 SSR 吧！"]
        case .yuelao: return ["老夫的红线可结实着呢，别怕孤单~", "今日宜双人同频撕盒，缘分自来！"]
        case .tianguan: return ["天官赐福，小人退散，诸邪避易！", "今日结界已开，专治职场内耗！"]
        case .xiaoju: return ["今天也要拍一张好看的拍立得哦~", "拉钩上吊，拆开就不许放鸽子！"]
        case .axing: return ["不内耗，拆开即出发。", "放心，有我陪你拿大结果。"]
        }
    }

    var feedLines: [String] {
        isCat
        ? ["呼噜呼噜~ 罐罐真香！本喵赐你一张欧皇好运！", "喵呜！贴贴一下，今天绝不内耗！"]
        : (isDog ? ["嗷呜一口吃掉！尾巴摇成螺旋桨啦！", "真香！本瑞兽保佑你今日大吉！"] : ["能量满格！这就陪你去拿今日大结果！"])
    }
}

enum CompanionAccessory: String, Codable, CaseIterable, Identifiable {
    case none = "无配件"
    case goldIngot = "鎏金元宝"
    case jadeRuyi = "祥云如意"
    case headphones = "降噪耳机"
    case sunglasses = "墨玉墨镜"
    case pigeonHat = "鸽王头套"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .none: return "nosign"
        case .goldIngot: return "yensign.circle.fill"
        case .jadeRuyi: return "sparkles"
        case .headphones: return "headphones"
        case .sunglasses: return "sunglasses.fill"
        case .pigeonHat: return "bird.fill"
        }
    }

    var unlockCost: Int {
        switch self {
        case .none, .pigeonHat: return 0
        case .goldIngot: return 60
        case .jadeRuyi: return 80
        case .headphones: return 50
        case .sunglasses: return 50
        }
    }

    var unlockHint: String {
        switch self {
        case .none: return "默认"
        case .goldIngot: return "完成「觅食」或 60币"
        case .jadeRuyi: return "抽中 SSR 或 80币"
        case .headphones: return "完成「修身」或 50币"
        case .sunglasses: return "完成「游历」或 50币"
        case .pigeonHat: return "违约限定 · 免费整蛊"
        }
    }
}

struct CompanionPalette {
    static let primarySwatches: [(name: String, uiColor: UIColor, color: Color)] = [
        ("墨玉乌黑", UIColor(red: 0.14, green: 0.14, blue: 0.16, alpha: 1), Color(red: 0.14, green: 0.14, blue: 0.16)),
        ("霜雪月白", UIColor(red: 0.94, green: 0.92, blue: 0.88, alpha: 1), Color(red: 0.94, green: 0.92, blue: 0.88)),
        ("珊瑚暖棕", UIColor(red: 0.72, green: 0.42, blue: 0.34, alpha: 1), Color(red: 0.72, green: 0.42, blue: 0.34)),
        ("焦糖柴黄", UIColor(red: 0.84, green: 0.58, blue: 0.28, alpha: 1), Color(red: 0.84, green: 0.58, blue: 0.28)),
        ("雾蓝青黛", UIColor(red: 0.26, green: 0.36, blue: 0.46, alpha: 1), Color(red: 0.26, green: 0.36, blue: 0.46))
    ]

    static let outfitSwatches: [(name: String, uiColor: UIColor, color: Color)] = [
        ("朱砂正红", UIColor(red: 0.72, green: 0.19, blue: 0.15, alpha: 1), Color(red: 0.72, green: 0.19, blue: 0.15)),
        ("宣纸素锦", UIColor(red: 0.91, green: 0.87, blue: 0.79, alpha: 1), Color(red: 0.91, green: 0.87, blue: 0.79)),
        ("天青瓷绿", UIColor(red: 0.26, green: 0.50, blue: 0.46, alpha: 1), Color(red: 0.26, green: 0.50, blue: 0.46)),
        ("玄墨鎏金", UIColor(red: 0.16, green: 0.16, blue: 0.18, alpha: 1), Color(red: 0.16, green: 0.16, blue: 0.18)),
        ("靛青雅蓝", UIColor(red: 0.18, green: 0.30, blue: 0.52, alpha: 1), Color(red: 0.18, green: 0.30, blue: 0.52))
    ]
}

struct CompanionProfile: Codable, Equatable {
    var character: CompanionCharacter = .mibao
    var primaryColorIndex: Int = 0
    var outfitColorIndex: Int = 2
    var accessory: CompanionAccessory = .none
    var affectionLevel: Int = 1
    var affectionXP: Int = 0
    var customUSDZFilename: String? = nil
}
