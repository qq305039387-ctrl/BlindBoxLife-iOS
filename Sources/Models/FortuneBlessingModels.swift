import SwiftUI

enum BlessingBuffType: String, Codable {
    case coinBoost       // 财神：打卡盲盒币 +50%
    case freeReroll      // 祛霉运 / 挡煞：赠送 1 张免费反悔重抽卡
    case ssrRateUp       // 幸运女神：今日 SSR 隐藏款爆率翻倍
    case romanticCoop    // 丘比特 / 月老：双人同频浪漫签文加持
    case warmBlessing    // 思亲 / 文昌：专属温情/灵感祝福与羁绊加速
}

struct FortuneBlessing: Identifiable, Codable, Equatable {
    let id: String
    let deityName: String       // 如：财神爷、幸运女神、丘比特、月老、天官挡煞、祛霉运锦鲤、思亲安康、文昌上岸
    let shortTag: String        // 2-4字竖排印章
    let title: String           // 主祝福标题
    let mantra: String          // 温情/网感签文
    let yiText: String          // 今日宜
    let buffTitle: String       // 玩法 Buff 说明
    let buffType: BlessingBuffType
    let symbol: String          // SF Symbol
    let accentHex: String       // 专色（朱砂/墨金/松石/绛紫等）


    var assetImageName: String {
        switch id {
        case "blessing_caishen":  return "art_caishen"
        case "blessing_fortuna":  return "art_fortuna"
        case "blessing_cupid":    return "art_xiaoju"
        case "blessing_yuelao":   return "art_yuelao"
        case "blessing_dangsha":  return "art_tianguan"
        case "blessing_qumeiyun": return "art_mibao"
        case "blessing_siqin":    return "art_wangcai"
        case "blessing_wenchang": return "art_axing"
        default:                  return "art_caishen"
        }
    }

    var accentColor: Color {
        switch accentHex {
        case "gold": return Color(red: 0.84, green: 0.64, blue: 0.22)
        case "crimson": return Color(red: 0.78, green: 0.19, blue: 0.21)
        case "rose": return Color(red: 0.85, green: 0.34, blue: 0.44)
        case "jade": return Color(red: 0.12, green: 0.56, blue: 0.46)
        case "indigo": return Color(red: 0.18, green: 0.34, blue: 0.76)
        case "amber": return Color(red: 0.88, green: 0.44, blue: 0.16)
        default: return Color(red: 0.78, green: 0.19, blue: 0.21)
        }
    }

    static let allBlessings: [FortuneBlessing] = [
        FortuneBlessing(
            id: "blessing_caishen",
            deityName: "财神爷",
            shortTag: "八方来财",
            title: "正财偏财 · 搞钱顺遂",
            mantra: "财神今日点名关照你！无论是主业还是副业，该来的好消息都在路上，钱包即将鼓起来。",
            yiText: "谈合作 · 记账存钱 · 吃顿好的",
            buffTitle: "今日盲盒打卡收益 +50% 盲盒币",
            buffType: .coinBoost,
            symbol: "yensign.circle.fill",
            accentHex: "gold"
        ),
        FortuneBlessing(
            id: "blessing_fortuna",
            deityName: "幸运女神",
            shortTag: "欧皇附体",
            title: "水逆退散 · 万事胜意",
            mantra: "幸运女神把今天的聚光灯打在了你身上！小概率的美好事件正在靠近，闭眼冲就对了。",
            yiText: "拆隐藏款 · 尝试新店 · 买张刮刮乐",
            buffTitle: "今日拆盒 SSR 隐藏款爆率翻倍",
            buffType: .ssrRateUp,
            symbol: "sparkles",
            accentHex: "amber"
        ),
        FortuneBlessing(
            id: "blessing_cupid",
            deityName: "丘比特",
            shortTag: "心动信号",
            title: "桃花朵朵 · 甜蜜升温",
            mantra: "丘比特已经拉满弓弦！今天非常适合主动一点，一句简单的问候就能擦出意想不到的火花。",
            yiText: "双人同频撕盒 · 夸夸喜欢的人",
            buffTitle: "双人同频撕盒激活专属浪漫签文",
            buffType: .romanticCoop,
            symbol: "heart.circle.fill",
            accentHex: "rose"
        ),
        FortuneBlessing(
            id: "blessing_yuelao",
            deityName: "月老",
            shortTag: "良缘天定",
            title: "红线牵引 · 双向奔赴",
            mantra: "月老替你把红线系得牢牢的。愿你珍惜眼前人，也愿对的人穿越人海稳稳走向你。",
            yiText: "约会散步 · 拍一张双人拍立得",
            buffTitle: "双人共开盲盒羁绊经验翻倍",
            buffType: .romanticCoop,
            symbol: "infinity.circle.fill",
            accentHex: "crimson"
        ),
        FortuneBlessing(
            id: "blessing_dangsha",
            deityName: "天官挡煞",
            shortTag: "诸邪避易",
            title: "小人退散 · 职场护体",
            mantra: "已为你撑起电子结界！今天所有烂人烂事、甩锅与精神内耗一律弹开，只留顺心与清净。",
            yiText: "拒绝委屈自己 · 准点下班",
            buffTitle: "获赠 1 张【免费反悔重抽卡】",
            buffType: .freeReroll,
            symbol: "shield.lefthalf.filled",
            accentHex: "indigo"
        ),
        FortuneBlessing(
            id: "blessing_qumeiyun",
            deityName: "祛霉运锦鲤",
            shortTag: "触底反弹",
            title: "霉运清零 · 否极泰来",
            mantra: "过去的阴霾到此为止！这条电子锦鲤帮你把所有不顺统统吃掉，从此刻起一路走上坡路。",
            yiText: "换新壁纸 · 晒太阳 · 吃顿甜品",
            buffTitle: "获赠 1 张【免费反悔重抽卡】",
            buffType: .freeReroll,
            symbol: "fish.fill",
            accentHex: "jade"
        ),
        FortuneBlessing(
            id: "blessing_siqin",
            deityName: "思亲安康",
            shortTag: "岁岁平安",
            title: "家人康健 · 温暖挂念",
            mantra: "山海再远，牵挂常在。愿远方与身边的父母亲人无病无灾、三餐热乎、岁岁常安康。",
            yiText: "给家里打个电话 · 转发御守给爸妈",
            buffTitle: "解锁温情赠亲御守 · 搭子羁绊 +30",
            buffType: .warmBlessing,
            symbol: "house.and.flag.fill",
            accentHex: "crimson"
        ),
        FortuneBlessing(
            id: "blessing_wenchang",
            deityName: "文昌上岸",
            shortTag: "逢考必过",
            title: "灵感爆棚 · 稳稳上岸",
            mantra: "文昌星今日高照！卡壳的方案、难背的考点、纠结的选择，今天都会突然豁然开朗。",
            yiText: "15分钟深度阅读 · 攻克拖延小事",
            buffTitle: "学习类盲盒打卡羁绊经验 +50",
            buffType: .warmBlessing,
            symbol: "book.circle.fill",
            accentHex: "indigo"
        )
    ]
}
