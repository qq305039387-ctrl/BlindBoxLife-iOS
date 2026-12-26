import SwiftUI
import UIKit

enum CompanionCharacter: String, Codable, CaseIterable, Identifiable {
    case caishen = "财神爷 · 招财进宝"
    case fortuna = "幸运女神 · 如意降福"
    case yuelao = "月老 · 红线良缘"
    case tianguan = "天官挡煞 · 诸邪避易"
    case xiaoju = "小橘 · 新中式少女"
    case axing = "阿星 · 青衫少年"
    case wangcai = "大黄 · 中华田园犬"
    case mibao = "锦鲤 · 中华狸花猫"

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .caishen: return "财神爷"
        case .fortuna: return "幸运女神"
        case .yuelao: return "月老"
        case .tianguan: return "天官挡煞"
        case .xiaoju: return "小橘"
        case .axing: return "阿星"
        case .wangcai: return "招福大黄"
        case .mibao: return "锦鲤狸花"
        }
    }

    var isPet: Bool { self == .wangcai || self == .mibao }
    var isDog: Bool { self == .wangcai }
    var isCat: Bool { self == .mibao }
    var isDeity: Bool {
        switch self {
        case .caishen, .fortuna, .yuelao, .tianguan: return true
        default: return false
        }
    }

    var roleTag: String {
        switch self {
        case .caishen: return "正财守护"
        case .fortuna: return "欧气女神"
        case .yuelao: return "良缘红线"
        case .tianguan: return "挡煞护体"
        case .xiaoju: return "国风少女"
        case .axing: return "青衫少年"
        case .wangcai: return "中华田园犬"
        case .mibao: return "中华狸花猫"
        }
    }



    var videoPrefix: String {
        switch self {
        case .caishen: return "caishen"
        case .fortuna: return "fortuna"
        case .yuelao: return "yuelao"
        case .tianguan: return "tianguan"
        case .xiaoju: return "xiaoju"
        case .axing: return "axing"
        case .wangcai: return "wangcai"
        case .mibao: return "mibao"
        }
    }

    var assetImageName: String {
        switch self {
        case .caishen: return "art_caishen"
        case .fortuna: return "art_fortuna"
        case .yuelao: return "art_yuelao"
        case .tianguan: return "art_tianguan"
        case .xiaoju: return "art_xiaoju"
        case .axing: return "art_axing"
        case .wangcai: return "art_wangcai"
        case .mibao: return "art_mibao"
        }
    }

    var icon: String {
        switch self {
        case .caishen: return "yensign.circle.fill"
        case .fortuna: return "sparkles"
        case .yuelao: return "heart.circle.fill"
        case .tianguan: return "shield.lefthalf.filled"
        case .xiaoju, .axing: return "figure.stand"
        case .wangcai, .mibao: return "pawprint.fill"
        }
    }

    var defaultPrimaryColorIndex: Int {
        switch self {
        case .caishen: return 0  // 墨黑乌纱
        case .fortuna: return 0  // 黛黑云髻
        case .yuelao: return 1   // 霜雪银发
        case .tianguan: return 0 // 玄黑发冠
        case .xiaoju: return 2   // 珊瑚暖棕
        case .axing: return 0    // 墨黑
        case .wangcai: return 3  // 焦糖柴黄
        case .mibao: return 1    // 奶霜白
        }
    }

    var defaultOutfitColorIndex: Int {
        switch self {
        case .caishen: return 0  // 朱砂红袍
        case .fortuna: return 1  // 宣纸素锦
        case .yuelao: return 2   // 天青道袍
        case .tianguan: return 3 // 玄墨鎏金
        case .xiaoju: return 1   // 宣纸米白
        case .axing: return 2    // 天青衫
        case .wangcai: return 0  // 朱砂红绳
        case .mibao: return 2    // 天青项圈
        }
    }

    var pokeLines: [String] {
        switch self {
        case .caishen: return ["恭喜发财！今日正财偏财皆向你奔来！", "摸摸元宝，钱包鼓鼓不烧心！", "快去拆盲盒，今日财神方位大吉！"]
        case .fortuna: return ["如意在手，今日水逆统统退散~", "欧皇光环已为你点亮，去抽 SSR 吧！", "万事胜意，爱你老己！"]
        case .yuelao: return ["老夫的红线可结实着呢，别怕孤单~", "今日宜双人同频撕盒，缘分自来！", "愿有情人皆得圆满大结果。"]
        case .tianguan: return ["天官赐福，小人退散，诸邪避易！", "今日结界已开，专治职场内耗！", "不顺心的事本官替你挡下了！"]
        case .xiaoju: return ["今日宣纸素笺已备好，快去拆盲盒吧~", "摸摸头，今天也要拍一张好看的拍立得！", "拉钩上吊，拆开就不许放鸽子哦！"]
        case .axing: return ["顺应今日黄历，出门走走必有奇遇。", "不内耗，拆开即出发。", "放心，有我陪你拿大结果。"]
        case .wangcai: return ["汪呜！摇摇金铃，好运全来！", "带我去财神方位觅食吧主人！", "汪！不许放鸽子哦！"]
        case .mibao: return ["喵呜~ 锦鲤猫猫保佑你抽中隐藏款！", "咕噜咕噜，摸完本喵霉运清零~", "今天一起晒太阳还是喝村咖？"]
        }
    }

    var feedLines: [String] {
        isDeity
        ? ["心诚则灵！今日气运值再涨三分！", "善哉善哉，这就赐你一张欧皇好运！"]
        : (isPet ? ["嗷呜一口吃掉！尾巴摇成螺旋桨啦！", "真香！本瑞兽保佑你今日大吉！"] : ["能量满格！这就陪你去拿今日大结果！", "谢谢投喂，情绪价值直接拉满！"])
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
    var character: CompanionCharacter = .caishen
    var primaryColorIndex: Int = 0
    var outfitColorIndex: Int = 0
    var accessory: CompanionAccessory = .none
    var affectionLevel: Int = 1
    var affectionXP: Int = 0
    var customUSDZFilename: String? = nil
}
