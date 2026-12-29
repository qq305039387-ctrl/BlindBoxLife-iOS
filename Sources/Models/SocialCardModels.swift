import SwiftUI

enum SocialCardKind: String, Codable, CaseIterable, Identifiable {
    case sabotage = "暗算卡"
    case shield = "护驾卡"

    var id: String { rawValue }
    var prefix: String { self == .sabotage ? "BBX-ATK:" : "BBX-SHD:" }
}

struct SocialCardPayload: Codable {
    let kind: SocialCardKind
    let from: String
    let title: String
    let detail: String
    let penalty: String
}

enum SocialCardCodec {
    static func encode(_ payload: SocialCardPayload) -> String? {
        guard let data = try? JSONEncoder().encode(payload) else { return nil }
        return payload.kind.prefix + data.base64EncodedString()
    }

    /// 支持直接粘贴整段微信聊天文案，自动提取其中的 BBX-ATK: 或 BBX-SHD: 口令
    static func decode(from rawText: String) -> SocialCardPayload? {
        let prefixes = ["BBX-ATK:", "BBX-SHD:"]
        for prefix in prefixes {
            if let range = rawText.range(of: prefix) {
                let tail = String(rawText[range.upperBound...])
                let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=")
                let base64Token = String(tail.unicodeScalars.prefix { allowed.contains($0) })
                if let data = Data(base64Encoded: base64Token),
                   let payload = try? JSONDecoder().decode(SocialCardPayload.self, from: data) {
                    return payload
                }
            }
        }
        return nil
    }
}

struct SocialCardPreset: Identifiable {
    let id = UUID()
    let tag: String
    let title: String
    let detail: String
    let penalty: String
}

struct SocialCardPresets {
    static let sabotagePresets: [SocialCardPreset] = [
        SocialCardPreset(tag: "晒宠突袭", title: "【晒宠突袭】3分钟内实拍你家主子此刻在干嘛", detail: "不许摆拍、不许P图！立刻用拍立得拍下你家猫/狗现在最真实的状态交作业！", penalty: "超时罚给主子买一根豪华猫条/狗咬胶"),
        SocialCardPreset(tag: "瑞兽丑照", title: "【晒宠突袭】交出主子最抽象的表情包", detail: "好友发动晒宠突袭！必须现拍一张主子的死亡仰拍或嫌弃脸发圈！", penalty: "请发动突袭的好友喝一杯柠檬茶"),
        SocialCardPreset(tag: "怪味饮品", title: "【被暗算】买一杯没喝过的怪味饮品", detail: "立刻去附近便利店或奶茶店买一杯你从未喝过的猎奇饮料，拍立得打卡喝完！", penalty: "在微信群发10秒语音承认自己是怂包"),
        SocialCardPreset(tag: "强加香菜", title: "【被暗算】下一顿必须加双倍香菜/葱", detail: "不管下一顿吃什么，必须拍照证明加了香菜或葱花，不许挑出来！", penalty: "请暗算你的好友喝一杯霸王茶姬"),
        SocialCardPreset(tag: "工位突袭", title: "【被暗算】3分钟内实拍当前桌面/鞋底", detail: "不许收拾、不许P图！立刻用后置拍立得拍下你此刻真实的桌面或脚下鞋子！", penalty: "给好友发一个 6.66 元鸽王红包"),
        SocialCardPreset(tag: "方言挑战", title: "【被暗算】发一段10秒方言彩虹屁", detail: "用最地道方言（粤语/川渝/东北话）给暗算你的人发10秒夸夸语音并截图打卡！", penalty: "原地做 20 个深蹲并拍视频"),
        SocialCardPreset(tag: "硬核探店", title: "【被暗算】强制升级周边3km盲盒探店", detail: "好友发动暗算！你今天不许点常吃的外卖，必须出门去一家没去过的店打卡！", penalty: "下次聚餐全权负责找店并买单")
    ]

    static let shieldPresets: [SocialCardPreset] = [
        SocialCardPreset(tag: "免死金牌", title: "好友护驾 · 免死金牌", detail: "关键时刻保你一命！可免除一次违约惩罚或直接代过当前盲盒关卡。", penalty: "下次记得请恩人喝奶茶"),
        SocialCardPreset(tag: "拒当鸽王", title: "连坐救星 · 绝不背锅", detail: "双人闯关救急专用！抵消一次放鸽子风险，保住你的绝不反悔连胜纪录。", penalty: "口头夸恩人三句夯爆了"),
        SocialCardPreset(tag: "欧气空投", title: "财神护体 · 诸邪避易", detail: "好友空投的顶级护驾卡，专治奇葩暗算与拖延症，使用即刻过关！", penalty: "祝你下一抽直接出 SSR")
    ]
}

enum CoopChallengeTheme: String, CaseIterable, Codable, Identifiable {
    case antiBurnout = "打工人反内耗渡劫"
    case streetFood = "城市街头觅食录"
    case weekendEscape = "周末微逃离计划"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .antiBurnout: return "7关治愈班味 · 谁先摆烂谁请客"
        case .streetFood: return "7关吃遍街头 · 专治“随便吃点啥”"
        case .weekendEscape: return "7关逃离床铺 · 晒出真实活人感"
        }
    }

    var stageNames: [String] {
        switch self {
        case .antiBurnout: return ["午时回血", "桌面清净", "公园吹风", "拒绝内耗", "早睡渡劫", "微光摄影", "终极Boss·彻底松弛"]
        case .streetFood: return ["碳水开胃", "便利店盲买", "糖水加糖", "烟火小吃", "未知新店", "自调蘸料", "终极Boss·3km探店"]
        case .weekendEscape: return ["出门左转", "村咖潜逃", "寻找小猫", "书店偶遇", "鲜花仪式", "晚风散步", "终极Boss·限定日落"]
        }
    }
}

struct CoopChallengeSession: Codable, Equatable {
    let id: String
    let code: String
    var partnerName: String
    var theme: CoopChallengeTheme
    var currentStage: Int       // 0...7
    var myClears: Int
    var partnerClears: Int
    var myFlakes: Int
    var partnerFlakes: Int
    var sabotageCount: Int
    var shieldUsedCount: Int
    var jointPenaltyCount: Int
    let createdAt: Date

    var isFinished: Bool { currentStage >= 7 }

    var myRoleBadge: String {
        if myFlakes > partnerFlakes { return "拖后腿鸽王" }
        if myClears >= partnerClears + 2 { return "速通卷王" }
        if shieldUsedCount > 0 { return "金牌护体" }
        if myFlakes == 0 && myClears > 0 { return "绝不反悔战神" }
        return "同频大侠"
    }

    var partnerRoleBadge: String {
        if partnerFlakes > myFlakes { return "当代鸽王" }
        if partnerClears >= myClears + 2 { return "带飞大佬" }
        if sabotageCount > 0 { return "暗算大师" }
        if partnerFlakes == 0 && partnerClears > 0 { return "靠谱搭子" }
        return "神秘队友"
    }

    var blameHeadline: String {
        if myFlakes == 0 && partnerFlakes == 0 {
            return "双双履约 · 堪称当代绝不反悔天花板！"
        } else if partnerFlakes > myFlakes {
            return "全责在【\(partnerName)】！建议立刻安排奶茶赔罪！"
        } else if myFlakes > partnerFlakes {
            return "我承认这把怪我鸽了，但【\(partnerName)】也有督促不力之责！"
        } else {
            return "卧龙凤雏 · 咱俩谁也别笑谁，一起领罚吧！"
        }
    }

    var roastCaption: String {
        "【盲盒契约 · 双人闯关甩锅战报】和@\(partnerName) 挑战《\(theme.rawValue)》（进度 \(currentStage)/7）！我是「\(myRoleBadge)」，TA是「\(partnerRoleBadge)」😂 \(blameHeadline) #盲盒契约 #双人闯关 #甩锅战报"
    }
}
