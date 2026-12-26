import Foundation

struct LunarAlmanacInfo {
    let gregorianDateText: String
    let weekdayText: String
    let lunarYearGanZhi: String
    let lunarMonthDay: String
    let solarTermHint: String
    let yiList: [String]
    let jiList: [String]
    let wealthDirection: String
    let joyDirection: String
    let fortuneDirection: String
    let recommendedCategory: BoxCategory

    static func today(date: Date = Date()) -> LunarAlmanacInfo {
        let gCal = Calendar(identifier: .gregorian)
        let gFmt = DateFormatter()
        gFmt.locale = Locale(identifier: "zh_CN")
        gFmt.dateFormat = "yyyy年M月d日"
        let gregorianText = gFmt.string(from: date)

        let wFmt = DateFormatter()
        wFmt.locale = Locale(identifier: "zh_CN")
        wFmt.dateFormat = "EEEE"
        let weekdayText = wFmt.string(from: date)

        let cCal = Calendar(identifier: .chinese)
        let comps = cCal.dateComponents([.year, .month, .day, .isLeapMonth], from: date)

        let stems = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
        let branches = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
        let zodiacs = ["鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪"]

        let yearIdx = max(0, (comps.year ?? 1) - 1)
        let ganZhi = "\(stems[yearIdx % 10])\(branches[yearIdx % 12])\(zodiacs[yearIdx % 12])年"

        let lunarMonths = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"]
        let lunarDays = [
            "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
            "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
            "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
        ]
        let mIdx = max(0, min(11, (comps.month ?? 1) - 1))
        let dIdx = max(0, min(29, (comps.day ?? 1) - 1))
        let leapPrefix = (comps.isLeapMonth == true) ? "闰" : ""
        let lunarMonthDay = "\(leapPrefix)\(lunarMonths[mIdx])\(lunarDays[dIdx])"

        let month = gCal.component(.month, from: date)
        let day = gCal.component(.day, from: date)
        let solarTerm = approximateSolarTerm(month: month, day: day)

        let dayOfYear = gCal.ordinality(of: .day, in: .year, for: date) ?? 1
        let directions = ["正东", "东南", "正南", "西南", "正西", "西北", "正北", "东北"]
        let wealthDir = directions[dayOfYear % directions.count]
        let joyDir = directions[(dayOfYear + 3) % directions.count]
        let fortuneDir = directions[(dayOfYear + 5) % directions.count]

        let yiPools: [[String]] = [
            ["觅食", "拆隐藏款", "会友", "纳财"],
            ["微出行", "逛村咖", "赏晚霞", "摄影"],
            ["静读", "断舍离", "习新技", "早睡"],
            ["品茗", "赠祝福", "双人撕盒", "纳福"]
        ]
        let jiPools: [[String]] = [
            ["内耗", "放鸽子", "纠结选店"],
            ["熬夜", "宅家发霉", "说随便"],
            ["拖延", "暴饮暴食", "久坐"],
            ["急躁", "委屈老己", "失约"]
        ]
        let cats: [BoxCategory] = [.eat, .play, .learn, .doTask]
        let idx = dayOfYear % 4

        return LunarAlmanacInfo(
            gregorianDateText: gregorianText,
            weekdayText: weekdayText,
            lunarYearGanZhi: ganZhi,
            lunarMonthDay: lunarMonthDay,
            solarTermHint: solarTerm,
            yiList: yiPools[idx],
            jiList: jiPools[idx],
            wealthDirection: wealthDir,
            joyDirection: joyDir,
            fortuneDirection: fortuneDir,
            recommendedCategory: cats[idx]
        )
    }

    private static func approximateSolarTerm(month: Int, day: Int) -> String {
        switch month {
        case 1: return day < 20 ? "小寒时节" : "大寒时节"
        case 2: return day < 19 ? "立春时节" : "雨水时节"
        case 3: return day < 21 ? "惊蛰时节" : "春分时节"
        case 4: return day < 20 ? "清明时节" : "谷雨时节"
        case 5: return day < 21 ? "立夏时节" : "小满时节"
        case 6: return day < 21 ? "芒种时节" : "夏至时节"
        case 7: return day < 23 ? "小暑时节" : "大暑时节"
        case 8: return day < 23 ? "立秋时节" : "处暑时节"
        case 9: return day < 23 ? "白露时节" : "秋分时节"
        case 10: return day < 23 ? "寒露时节" : "霜降时节"
        case 11: return day < 22 ? "立冬时节" : "小雪时节"
        default: return day < 22 ? "大雪时节" : "冬至时节"
        }
    }
}
