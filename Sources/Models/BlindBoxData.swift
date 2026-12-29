import SwiftUI

struct BlindBoxData {
    static let allItems: [BlindBoxItem] = [
        BlindBoxItem(
            id: "pet_01", category: .pet,
            title: "抓拍主子的「死亡仰拍」丑照",
            detail: "立刻蹲下从下往上45度给自家猫/狗拍一张双下巴或鼻孔特写，越抽象越夯爆！",
            clue: "盒子里传来一声傲娇的呼噜声，主子正在酝酿表情包。",
            quote: "颜值高就是任性，死亡角度也是瑞兽御照。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "立刻给主子开一根平时舍不得喂的猫条/肉干",
            badgeSymbol: "pawprint.fill"
        ),
        BlindBoxItem(
            id: "pet_02", category: .pet,
            title: "给主子安排一顿「豪华加餐」",
            detail: "今天盲盒特批！给主子开一个豪华罐头、冻干或水煮鸡胸肉，拍立得记录干饭瞬间。",
            clue: "传来撕开罐头拉环的清脆声音，主子耳朵已经竖起来了。",
            quote: "干饭不积极，思想有问题，今天主子最大！",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "今晚给主子梳毛按摩 10 分钟",
            badgeSymbol: "fork.knife.circle.fill"
        ),
        BlindBoxItem(
            id: "pet_03", category: .pet,
            title: "抓拍「打哈欠 / 伸懒腰」神图",
            detail: "守在主子旁边，抓拍一张它打大哈欠、伸懒腰或揣手手的治愈瞬间。",
            clue: "懒洋洋的午后气息，松弛感直接拉满。",
            quote: "人类内耗，但小猫小狗永远活在当下。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "发朋友圈：我被我家主子萌晕了",
            badgeSymbol: "camera.aperture"
        ),
        BlindBoxItem(
            id: "pet_04", category: .pet,
            title: "主子「粉色/黑色肉垫」特写",
            detail: "趁主子放松时，用后置镜头近距离拍下它的小爪爪肉垫，留作今日瑞兽印记。",
            clue: "软乎乎、毛茸茸的触感，摸一下烦恼清零。",
            quote: "今日份招财小爪已盖章，好运正在派送。",
            rarity: .rare, budget: .low, durationMinutes: 60,
            penaltySuggestion: "给养宠好友发一张主子萌照炫耀",
            badgeSymbol: "hand.raised.fill"
        ),
        BlindBoxItem(
            id: "pet_05", category: .pet,
            title: "换一条从未走过的路遛弯/晒太阳",
            detail: "带狗子换一条新路线散步 20 分钟；如果是猫主子，就陪它在窗边一起晒 10 分钟太阳。",
            clue: "微风与阳光的味道，主子今天心情大好。",
            quote: "世界很大，有毛孩子陪着的每一步都是风景。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "明天加陪主子玩逗猫棒/扔球 15 分钟",
            badgeSymbol: "sun.max.fill"
        ),
        BlindBoxItem(
            id: "pet_06", category: .pet,
            title: "深情对视 10 秒不许笑挑战",
            detail: "捧着主子的脸（或蹲在它面前）对视 10 秒，看谁先移开视线，并拍下它的“嫌弃脸”。",
            clue: "空气突然安静，一场人类与瑞兽的心理博弈。",
            quote: "它看我的眼神，像在看一个不太聪明的铲屎官。",
            rarity: .rare, budget: .low, durationMinutes: 60,
            penaltySuggestion: "录一段夸主子 3 句彩虹屁的语音发给好友",
            badgeSymbol: "eye.fill"
        ),
        BlindBoxItem(
            id: "pet_07", category: .pet,
            title: "【SR】主子「逆子现场」实录",
            detail: "拍一张主子拆家、踩键盘、钻纸箱或把东西推下桌的“犯罪现场”留作呈堂证供！",
            clue: "盒子里传来纸箱被抓得沙沙响的声音！",
            quote: "自己养的逆子，哭着也要盖章「本宫甚悦」。",
            rarity: .superRare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "发朋友圈晒出逆子罪证并配文：谁来管管它",
            badgeSymbol: "flame.fill"
        ),
        BlindBoxItem(
            id: "pet_08", category: .pet,
            title: "【SSR】新中式「本命瑞兽」御照大片",
            detail: "找一束自然光或窗边光影，给主子拍一张杂志封面级的绝美写真，用拍立得海报装裱发圈！",
            clue: "金光环绕！今天主子的颜值直接封神！",
            quote: "岁岁常欢愉，有此瑞兽镇宅，万事皆顺遂。",
            rarity: .hiddenSSR, budget: .low, durationMinutes: 180,
            penaltySuggestion: "给主子买一个新玩具并拍照打卡",
            badgeSymbol: "crown.fill"
        ),
        BlindBoxItem(
            id: "eat_01", category: .eat,
            title: "街头热气腾腾的粉/面",
            detail: "找一家附近评分4.3以上的小馆子，必须加一个荷包蛋，认真嗦完。",
            clue: "盒子里传来清脆的筷子声，热气腾腾，碳水快乐。",
            quote: "听盲盒的，比听自己的选择困难症强。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "请监督你的朋友喝一杯柠檬茶",
            badgeSymbol: "takeoutbag.and.cup.and.straw.fill"
        ),
        BlindBoxItem(
            id: "eat_02", category: .eat,
            title: "便利店盲买三件套",
            detail: "走进最近的便利店，闭眼选三样你从未买过的零食或饭团组合当这一餐。",
            clue: "有塑料包装袋沙沙作响的声音，充满未知混搭感。",
            quote: "人生偶尔需要一点低成本的未知惊喜。",
            rarity: .rare, budget: .low, durationMinutes: 60,
            penaltySuggestion: "发朋友圈：我连便利店盲买都不敢",
            badgeSymbol: "bag.fill"
        ),
        BlindBoxItem(
            id: "eat_03", category: .eat,
            title: "热辣滚烫火锅/冒菜局",
            detail: "点一份你最爱的毛肚或肥牛，今天盲盒特批你放纵一顿，吃得夯爆了！",
            clue: "隐约闻到牛油和花椒的香气，盒身微微发烫。",
            quote: "没有什么烦恼是一顿热汤解决不了的。",
            rarity: .rare, budget: .mid, durationMinutes: 120,
            penaltySuggestion: "给好友发一个 6.66 元鸽王红包",
            badgeSymbol: "flame.fill"
        ),
        BlindBoxItem(
            id: "eat_04", category: .eat,
            title: "自律轻食/减脂能量碗",
            detail: "给肠胃放个假，选一份色彩丰富的鸡胸肉或牛肉波奇饭，吃完绝对不烧心。",
            clue: "盒子非常轻盈，摇起来像一片生菜叶子。",
            quote: "嘴上说着什么都行，抽到轻食可不许跑。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "明天原地做 30 个深蹲并录视频",
            badgeSymbol: "leaf.fill"
        ),
        BlindBoxItem(
            id: "eat_05", category: .eat,
            title: "老字号糖水/甜品暴击",
            detail: "去吃一碗双皮奶、杨枝甘露或烤布蕾，用甜味给老己充个电。",
            clue: "摇起来有冰块撞击玻璃碗的清脆声。",
            quote: "生活已经够苦了，盲盒命令你立刻加糖。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "给好友买一份同款甜品",
            badgeSymbol: "birthday.cake.fill"
        ),
        BlindBoxItem(
            id: "eat_06", category: .eat,
            title: "深夜烟火气烧烤摊",
            detail: "找一家炭火烧烤，点5串平时没点过的菜品，配一瓶冰镇汽水。",
            clue: "盒子里飘出一丝孜然味和炭火噼啪声。",
            quote: "人间烟火气，最抚打工人。",
            rarity: .superRare, budget: .mid, durationMinutes: 120,
            penaltySuggestion: "请搭子吃下一顿夜宵",
            badgeSymbol: "sparkles"
        ),
        BlindBoxItem(
            id: "eat_07", category: .eat,
            title: "中式DNA觉醒·养生煲仔饭",
            detail: "点一份带锅巴的腊味煲仔饭，配一碗老火靓汤，体验碳水与养生的双倍快乐。",
            clue: "盒底有焦香脆响，中式血脉正在觉醒。",
            quote: "中式DNA觉醒，这一口锅巴直接封神。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "泡一杯枸杞水拍照发朋友圈",
            badgeSymbol: "bowl.fill"
        ),
        BlindBoxItem(
            id: "eat_08", category: .eat,
            title: "手搓邪修汉堡/三明治",
            detail: "去超市买吐司、煎蛋、火腿和生菜，自己手搓一个豪华版三明治。",
            clue: "传来撕开保鲜膜和切菜的清脆声音。",
            quote: "AI什么都能生成，但手搓的三明治最有活人感。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "发一张厨艺翻车或成品照给好友打分",
            badgeSymbol: "hands.sparkles.fill"
        ),
        BlindBoxItem(
            id: "eat_09", category: .eat,
            title: "一顿不基础的麻辣烫",
            detail: "今天不点基础款！专挑你平时从来不夹的3种丸子或蔬菜放进碗里。",
            clue: "麻酱香气扑鼻而来，充满探索感。",
            quote: "生活基础，但今天的麻辣烫配菜绝对不基础。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "给好友发语音夸TA三句彩虹屁",
            badgeSymbol: "fireworks"
        ),
        BlindBoxItem(
            id: "eat_10", category: .eat,
            title: "冰美式+贝果白人饭体验",
            detail: "去咖啡店点一杯冰美式配芝士贝果，假装自己在电影片场上班。",
            clue: "冰块碰撞杯壁的清脆声，班味瞬间变高级。",
            quote: "喝完这杯，助我破鼎！",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "请好友喝一杯瑞幸或库迪",
            badgeSymbol: "cup.and.saucer.fill"
        ),
        BlindBoxItem(
            id: "eat_11", category: .eat,
            title: "地道沙县/隆江猪脚饭",
            detail: "点一份男人的浪漫——隆江猪脚饭（或沙县鸡腿饭），必须加卤蛋和酸菜。",
            clue: "盒子沉甸甸的，满满都是实在的大结果。",
            quote: "不烧心、不踩雷，这就是打工人的顶级大结果。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "发朋友圈：今天没吃到猪脚饭我已急哭",
            badgeSymbol: "fork.knife.circle.fill"
        ),
        BlindBoxItem(
            id: "eat_12", category: .eat,
            title: "日式拉面/寿喜锅一人食",
            detail: "找一家拉面馆或日式小店，安静地享受一顿不被打扰的高品质一人食。",
            clue: "听见吸溜拉面和温泉蛋破开的声音。",
            quote: "爱你老己，一个人也要吃得热气腾腾。",
            rarity: .rare, budget: .mid, durationMinutes: 120,
            penaltySuggestion: "给好友发一个5.20元情绪价值红包",
            badgeSymbol: "sun.max.fill"
        ),
        BlindBoxItem(
            id: "eat_13", category: .eat,
            title: "脆皮炸鸡+冰可乐快乐餐",
            detail: "今天彻底放弃身材管理，点一份外酥里嫩的炸鸡配满杯冰可乐。",
            clue: "咔嚓一声脆响！热量炸弹警告！",
            quote: "问我怕不怕胖？不知道，我的身材很曼妙。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "明天多走3000步并晒步数截图",
            badgeSymbol: "bolt.heart.fill"
        ),
        BlindBoxItem(
            id: "eat_14", category: .eat,
            title: "随机外卖盲盒·第7家店",
            detail: "打开外卖软件，直接向下滑，不管第7家店卖什么，闭眼点它的招牌菜！",
            clue: "命运的齿轮开始转动，刺激感拉满。",
            quote: "随橙想，第7家店反耳给了我一些古力！",
            rarity: .superRare, budget: .mid, durationMinutes: 90,
            penaltySuggestion: "截图第7家店发朋友圈并认怂",
            badgeSymbol: "dice.fill"
        ),
        BlindBoxItem(
            id: "eat_15", category: .eat,
            title: "夜市/小吃街20元挑战",
            detail: "带20元预算去小吃街，看看最多能买到几样让你开心的小吃。",
            clue: "铁板滋滋作响，空气里全是香气。",
            quote: "20块钱买到的情绪价值，简直夯爆了。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "请好友吃一根烤肠",
            badgeSymbol: "cart.fill"
        ),
        BlindBoxItem(
            id: "eat_16", category: .eat,
            title: "泰式冬阴功/越南河粉",
            detail: "换个东南亚口味！酸辣开胃的冬阴功或清爽的火车头河粉安排上。",
            clue: "一股清新的柠檬草和青柠香气飘出来。",
            quote: "换个口味，大脑就会以为你在度假。",
            rarity: .common, budget: .mid, durationMinutes: 120,
            penaltySuggestion: "学一句泰语萨瓦迪卡发语音给好友",
            badgeSymbol: "globe.asia.australia.fill"
        ),
        BlindBoxItem(
            id: "eat_17", category: .eat,
            title: "热乎乎的关东煮+烤红薯",
            detail: "去便利店买一碗萝卜魔芋关东煮，再配一个流蜜的烤红薯。",
            clue: "暖手又暖胃，秋冬幸福感天花板。",
            quote: "没有什么焦虑是一口热汤萝卜治不好的。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "给好友发一张暖心晚安语音",
            badgeSymbol: "thermometer.sun.fill"
        ),
        BlindBoxItem(
            id: "eat_18", category: .eat,
            title: "水果捞/现切鲜果大满贯",
            detail: "去水果店挑3种你最爱的水果，做成一大碗冰爽酸奶水果捞。",
            clue: "清脆的切水果声，维C正在疯狂飙升。",
            quote: "今天也是好好爱护老己的一天。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "连续三天每天喝够8杯水",
            badgeSymbol: "apple.logo"
        ),
        BlindBoxItem(
            id: "eat_19", category: .eat,
            title: "韩式部队锅/芝士年糕",
            detail: "拉丝芝士+辛拉面+火腿肠，把韩剧里的夜宵快乐直接搬到眼前。",
            clue: "咕嘟咕嘟冒泡的声音，芝士控狂喜。",
            quote: "这顿吃完，情绪价值直接拉满。",
            rarity: .rare, budget: .mid, durationMinutes: 120,
            penaltySuggestion: "跳一段10秒抽象舞蹈发给好友",
            badgeSymbol: "heart.fill"
        ),
        BlindBoxItem(
            id: "eat_20", category: .eat,
            title: "【SR】吃货邪修·自制神仙蘸料",
            detail: "不管今天吃什么，必须自己调一碗包含小米辣、蒜泥、麻油和神秘调料的蘸料。",
            clue: "盒子里传来疯狂摇晃调味瓶的声音。",
            quote: "美食界邪修大师，今天正式出师。",
            rarity: .superRare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把你的黑暗料理蘸料配方发朋友圈",
            badgeSymbol: "wand.and.stars"
        ),
        BlindBoxItem(
            id: "eat_21", category: .eat,
            title: "【SSR】随机路人/店员推荐",
            detail: "问今天遇到的第一位店员或朋友“你最近吃过最好吃的是什么”，然后立刻去吃它！",
            clue: "金光闪烁！盒子里装着一份来自命运的神秘菜单。",
            quote: "今日欧皇达成！把这一餐交给命运的随机连接。",
            rarity: .hiddenSSR, budget: .any, durationMinutes: 120,
            penaltySuggestion: "请那位朋友喝一杯霸王茶姬",
            badgeSymbol: "crown.fill"
        ),
        BlindBoxItem(
            id: "eat_22", category: .eat,
            title: "【SSR】豪华版“爱你老己”大餐",
            detail: "去吃一家你收藏夹里躺了很久、一直舍不得去吃的宝藏餐厅，今天立刻拔草！",
            clue: "礼花炸裂！收藏夹吃灰终结者！",
            quote: "收藏夹里的店今天终于吃上了，拿到大结果！",
            rarity: .hiddenSSR, budget: .mid, durationMinutes: 180,
            penaltySuggestion: "请好友吃一顿同等价位的大餐",
            badgeSymbol: "star.circle.fill"
        ),
        BlindBoxItem(
            id: "play_01", category: .play,
            title: "公园20分钟充电计划",
            detail: "去最近的公园或湖边，不刷短视频，单纯发呆吹风20分钟并拍一张天空。",
            clue: "盒子里有微风拂过树叶的沙沙声。",
            quote: "没有攻略的20分钟，反而比计划了一周更快乐。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "今晚睡前禁玩手机1小时",
            badgeSymbol: "tree.fill"
        ),
        BlindBoxItem(
            id: "play_02", category: .play,
            title: "城市微探险：左转右转",
            detail: "出门后第一个路口左转，第二个路口右转，拍下你发现的第一个有趣招牌。",
            clue: "里面好像装着一个指北针，正在疯狂旋转。",
            quote: "熟悉的地方没有风景，直到你换一条路走。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "给好友发一张自己的搞怪自拍",
            badgeSymbol: "signpost.right.and.left.fill"
        ),
        BlindBoxItem(
            id: "play_03", category: .play,
            title: "村咖/独立咖啡馆潜逃",
            detail: "找一家有松弛感的村咖或社区独立咖啡馆，点一杯饮品，彻底去去班味。",
            clue: "有磨豆机的嗡鸣和慵懒的爵士乐。",
            quote: "比起Citywalk，今天我只想要村咖感。",
            rarity: .rare, budget: .mid, durationMinutes: 180,
            penaltySuggestion: "请监督人喝一杯美式",
            badgeSymbol: "cup.and.saucer.fill"
        ),
        BlindBoxItem(
            id: "play_04", category: .play,
            title: "烟火气菜市场/夜市寻宝",
            detail: "去附近的菜市场或夜市逛一圈，花15元以内买一样让你开心的小吃或鲜花。",
            clue: "热闹的讨价还价声和淡淡的鲜花香气。",
            quote: "热爱生活的人，总能在菜市场找到活人感。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "给好友带一份同款小吃",
            badgeSymbol: "basket.fill"
        ),
        BlindBoxItem(
            id: "play_05", category: .play,
            title: "随机坐3站公交/地铁下车",
            detail: "坐上最近的一趟车，随机3站后下车，探索那个你从未停留过的街区。",
            clue: "传来地铁进站的提示音，目的地未知。",
            quote: "离开熟悉半径3公里，就是一场微型旅行。",
            rarity: .superRare, budget: .low, durationMinutes: 150,
            penaltySuggestion: "下次出门由朋友全权决定去哪",
            badgeSymbol: "tram.fill"
        ),
        BlindBoxItem(
            id: "play_06", category: .play,
            title: "二次元吃谷/潮玩店巡礼",
            detail: "去逛一家潮玩店、谷子店或文创杂货铺，哪怕不买也要挑一个最戳你的摆件拍照。",
            clue: "清脆的徽章碰撞声，吃谷人DNA动了。",
            quote: "谷子是谷子，快乐是快乐，这波新品夯爆了。",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "给好友安利一个你最爱的IP角色",
            badgeSymbol: "teddybear.fill"
        ),
        BlindBoxItem(
            id: "play_07", category: .play,
            title: "电玩城/抓娃娃20元决战",
            detail: "去商场电玩城换20元游戏币，体验一次抓娃娃、投篮或赛车，释放压力。",
            clue: "游戏币叮当作响，热血沸腾！",
            quote: "玩的就是心跳，抓到就是拿到大结果！",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "发朋友圈：我被娃娃机做局了",
            badgeSymbol: "gamecontroller.fill"
        ),
        BlindBoxItem(
            id: "play_08", category: .play,
            title: "书店盲选第3排第5本书",
            detail: "走进一家书店，直接走到文学区第3排，抽出第5本书，站着读完前10页。",
            clue: "纸张翻动的沙沙声，充满神秘感。",
            quote: "与一本书的随机偶遇，比算法推荐更浪漫。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "手抄书里最喜欢的一句话发给好友",
            badgeSymbol: "books.vertical.fill"
        ),
        BlindBoxItem(
            id: "play_09", category: .play,
            title: "深夜/傍晚江边骑行或散步",
            detail: "沿着河边、湖边或绿道走上30分钟，戴上耳机听一张完整的老专辑。",
            clue: "耳机里传来熟悉的旋律，晚风轻拂。",
            quote: "把所有烦恼都留在晚风里，明天见老己。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "给好友分享一首你循环最多的歌",
            badgeSymbol: "bicycle"
        ),
        BlindBoxItem(
            id: "play_10", category: .play,
            title: "花店买一枝10元内的鲜花",
            detail: "去花店只买一枝你最喜欢的花（哪怕是一枝洋甘菊或向日葵），带回家插起来。",
            clue: "淡淡的花香，生活仪式感瞬间拉满。",
            quote: "花10块钱买到的情绪价值，不烧心！",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "给好友拍一张天空并配句情话",
            badgeSymbol: "camera.macro"
        ),
        BlindBoxItem(
            id: "play_11", category: .play,
            title: "寻找城市里的“野生喵星人”",
            detail: "在小区或公园散步，找到一只流浪猫或可爱小狗，远距离抓拍一张萌照。",
            clue: "盒子里传来一声软萌的“喵~”。",
            quote: "吸一口野生小猫，血条瞬间回满。",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "学一声猫叫发语音给好友",
            badgeSymbol: "pawprint.fill"
        ),
        BlindBoxItem(
            id: "play_12", category: .play,
            title: "一个人看一场冷门电影",
            detail: "买一张今天最近场次的电影票，选一个黄金中间座，享受2小时沉浸式逃离。",
            clue: "爆米花的甜香和暗下来的影厅灯光。",
            quote: "一个人看电影，是成年人最高级的自由。",
            rarity: .rare, budget: .mid, durationMinutes: 180,
            penaltySuggestion: "写一段50字无剧透影评发朋友圈",
            badgeSymbol: "popcorn.fill"
        ),
        BlindBoxItem(
            id: "play_13", category: .play,
            title: "复古胶片感街头扫街",
            detail: "把手机相机调成黑白或复古滤镜，在老街区拍下3张有故事感的街头瞬间。",
            clue: "机械快门咔嚓一声，文艺青年附体。",
            quote: "这组片子发小红书，绝对夯爆了。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "把拍得最丑的一张原图发给好友",
            badgeSymbol: "camera.filters"
        ),
        BlindBoxItem(
            id: "play_14", category: .play,
            title: "去宜家/家居店躺平半小时",
            detail: "去大型家居店逛逛样板间，顺便吃一个1块钱冰淇淋，构想未来的理想小家。",
            clue: "柔软沙发的触感和香草冰淇淋的甜味。",
            quote: "先在脑海里住进大house，这也算赛博对账。",
            rarity: .common, budget: .low, durationMinutes: 150,
            penaltySuggestion: "请好友吃一个甜筒",
            badgeSymbol: "sofa.fill"
        ),
        BlindBoxItem(
            id: "play_15", category: .play,
            title: "图书馆/自习室当一回学霸",
            detail: "去市图书馆或安静的自习室待1小时，哪怕只是看漫画或写日记，感受专注氛围。",
            clue: "笔尖划过纸面的沙沙声，极其治愈。",
            quote: "离开床铺，你就已经打败了80%的拖延症。",
            rarity: .common, budget: .low, durationMinutes: 150,
            penaltySuggestion: "发一张桌面打卡照到朋友圈",
            badgeSymbol: "building.columns.fill"
        ),
        BlindBoxItem(
            id: "play_16", category: .play,
            title: "找一家老式照相馆/大头贴机",
            detail: "拉上朋友或自己去商场的大头贴机拍一组搞怪四连拍，把快乐打印出来。",
            clue: "倒计时3、2、1，闪光灯亮起！",
            quote: "实体照片的快乐，永远无法被电子相册替代。",
            rarity: .superRare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "用最丑的一张大头贴当微信头像1小时",
            badgeSymbol: "photo.on.rectangle.angled"
        ),
        BlindBoxItem(
            id: "play_17", category: .play,
            title: "去寺庙/古镇感受中式美学",
            detail: "去附近的古建筑、公园亭台或文化街区走一走，感受静谧的东方韵味。",
            clue: "隐约听见风铃声，中式DNA彻底觉醒。",
            quote: "远离喧嚣半日，心静自然不烧心。",
            rarity: .rare, budget: .low, durationMinutes: 180,
            penaltySuggestion: "给好友求一句赛博好运签文",
            badgeSymbol: "leaf.circle.fill"
        ),
        BlindBoxItem(
            id: "play_18", category: .play,
            title: "DIY手工坊/手搓体验",
            detail: "去陶艺馆、拼豆店或买一套手工材料包，亲手手搓一个小物件送给自己。",
            clue: "专注动手的满足感，彻底治愈精神内耗。",
            quote: "拒绝预制快乐，今天亲手手搓一份纪念品。",
            rarity: .superRare, budget: .mid, durationMinutes: 180,
            penaltySuggestion: "把成品送给今天联系的第一个好友",
            badgeSymbol: "paintbrush.fill"
        ),
        BlindBoxItem(
            id: "play_19", category: .play,
            title: "去天台/高处俯瞰城市夜景",
            detail: "找一个安全的观景台、高楼咖啡厅或跨江大桥，看看万家灯火。",
            clue: "微风吹过，整座城市的霓虹在你脚下。",
            quote: "世界很大，你现在的烦恼其实很小。",
            rarity: .rare, budget: .low, durationMinutes: 150,
            penaltySuggestion: "对着夜景录一段10秒感言发给好友",
            badgeSymbol: "moon.stars.fill"
        ),
        BlindBoxItem(
            id: "play_20", category: .play,
            title: "超市免费试吃+新品猎奇",
            detail: "去大型商超逛一圈，专门寻找3款包装最奇葩的新品零食拍照打卡。",
            clue: "购物车轱辘滚过的声音，充满逛街乐趣。",
            quote: "逛超市永远是成本最低的解压方式。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "买一款最奇葩的饮料自己喝完",
            badgeSymbol: "storefront.fill"
        ),
        BlindBoxItem(
            id: "play_21", category: .play,
            title: "【SSR】追一场限定日落",
            detail: "查好今天的日落时间，去视野最好的天台、江边或桥上，拍下今天的晚霞。",
            clue: "盒身泛起橘粉色的微光，这是一份限时大自然的馈赠。",
            quote: "今天的落日是盲盒送你的限定皮肤。",
            rarity: .hiddenSSR, budget: .low, durationMinutes: 180,
            penaltySuggestion: "在朋友圈手写“我错过了今天的晚霞”",
            badgeSymbol: "sun.horizon.fill"
        ),
        BlindBoxItem(
            id: "play_22", category: .play,
            title: "【SSR】说走就走的周边微逃离",
            detail: "挑一个1小时车程内没去过的古村、海边或山脚，立刻出发透透气！",
            clue: "金光闪耀！灵魂逃离计划正式启动！",
            quote: "拒绝被格子间格式化，今天我就是自由的风。",
            rarity: .hiddenSSR, budget: .mid, durationMinutes: 240,
            penaltySuggestion: "下次周末必须请搭子吃一顿烧烤",
            badgeSymbol: "car.fill"
        ),
        BlindBoxItem(
            id: "learn_01", category: .learn,
            title: "15分钟深度阅读打卡",
            detail: "打开手边的书或电子书，专注读完15页，拍下最触动你的一句话。",
            clue: "安静的纸张摩擦声，适合沉淀思绪。",
            quote: "打败拖延症的唯一方法：把决定权交给盲盒。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "抄写3遍“我再也不拖延了”",
            badgeSymbol: "book.closed.fill"
        ),
        BlindBoxItem(
            id: "learn_02", category: .learn,
            title: "跟学一道5分钟快手菜",
            detail: "搜一个3分钟美食教程，亲手做一道没做过的新菜并拍照。",
            clue: "传来锅铲碰撞的清脆声音。",
            quote: "会做饭的人，到哪都能把日子过得热气腾腾。",
            rarity: .rare, budget: .low, durationMinutes: 180,
            penaltySuggestion: "洗碗三天，不得反抗",
            badgeSymbol: "frying.pan.fill"
        ),
        BlindBoxItem(
            id: "learn_03", category: .learn,
            title: "跟读5句电影英文台词",
            detail: "挑一部你喜欢的电影片段，模仿语气跟读5句地道台词直到顺口。",
            clue: "盒子里有电影放映机的哒哒声。",
            quote: "每天1%的积累，年底就是另一个自己。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "用英语给好友发一段15秒语音",
            badgeSymbol: "film.fill"
        ),
        BlindBoxItem(
            id: "learn_04", category: .learn,
            title: "冥想呼吸10分钟",
            detail: "闭上眼睛，只关注一呼一吸，让高速运转的大脑彻底重启10分钟。",
            clue: "空灵的颂钵余音，让人瞬间安静。",
            quote: "真正的高手，都懂得主动给自己按下暂停键。",
            rarity: .superRare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "明天早起15分钟",
            badgeSymbol: "brain.head.profile"
        ),
        BlindBoxItem(
            id: "learn_05", category: .learn,
            title: "学一个AI提效邪修技巧",
            detail: "去B站或小红书搜一个能帮你省1小时的AI实用技巧，并亲手跑通一次。",
            clue: "键盘敲击声如雨点般丝滑，效率拉满。",
            quote: "别人还在苦哈哈加班，我靠AI邪修早早下班。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把学到的技巧教给一个朋友",
            badgeSymbol: "cpu.fill"
        ),
        BlindBoxItem(
            id: "learn_06", category: .learn,
            title: "跟练一遍中式八段锦",
            detail: "打开视频跟着练完完整12分钟的八段锦，体验中式DNA觉醒的通透感。",
            clue: "舒缓的古筝配乐，筋骨正在嘎吱作响。",
            quote: "练完一套八段锦，整个人神清气爽不烧心！",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "拍一张练功动作照发给好友",
            badgeSymbol: "figure.mind.and.body"
        ),
        BlindBoxItem(
            id: "learn_07", category: .learn,
            title: "背10个高情商回复金句",
            detail: "学10句既不委屈自己又能优雅外耗别人的高情商沟通话术，记在备忘录。",
            clue: "嘴角微微上扬，社交段位正在飙升。",
            quote: "与其内耗自己，不如优雅地外耗世界。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "立刻用一句高情商话术去夸夸好友",
            badgeSymbol: "quote.bubble.fill"
        ),
        BlindBoxItem(
            id: "learn_08", category: .learn,
            title: "看一集15分钟硬核纪录片",
            detail: "打开纪录片（宇宙、历史、美食或自然皆可），认真看完15分钟并记下1个冷知识。",
            clue: "深沉的旁白声响起，眼界瞬间打开。",
            quote: "多看世界，心胸就会变大。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "给好友科普一个你刚学到的冷知识",
            badgeSymbol: "tv.fill"
        ),
        BlindBoxItem(
            id: "learn_09", category: .learn,
            title: "学一个超实用手机剪辑转场",
            detail: "学一个30秒就能上手的运镜或剪辑转场技巧，随手拍两段素材拼出来。",
            clue: "剪辑轨道咔嚓对齐，大片既视感！",
            quote: "这波剪辑手法，直接夯爆了！",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "把成品视频发给好友点评",
            badgeSymbol: "scissors"
        ),
        BlindBoxItem(
            id: "learn_10", category: .learn,
            title: "手写一页漂亮的硬笔字",
            detail: "找一支顺手的笔，认真临摹或抄写一首你喜欢的歌词/古诗，拍照打卡。",
            clue: "笔尖与纸张摩擦的治愈沙沙声。",
            quote: "键盘敲多了，偶尔手搓一页字特别解压。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把丑字原图发朋友圈自黑",
            badgeSymbol: "pencil.and.outline"
        ),
        BlindBoxItem(
            id: "learn_11", category: .learn,
            title: "学一首新歌的高潮部分",
            detail: "挑一首最近单曲循环的歌，反复练唱副歌部分，下次KTV直接惊艳全场。",
            clue: "隐约听见麦克风的混响声。",
            quote: "只要我不尴尬，尴尬的就是听众。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "清唱10秒发语音给好友",
            badgeSymbol: "music.mic"
        ),
        BlindBoxItem(
            id: "learn_12", category: .learn,
            title: "搞懂一个理财/省钱小常识",
            detail: "花10分钟了解一个基础理财概念或复盘本周账单，让钱包不再莫名漏水。",
            clue: "金币落袋的清脆声响。",
            quote: "搞钱基础，守钱就不基础。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "今天少喝一杯奶茶存进小金库",
            badgeSymbol: "banknote.fill"
        ),
        BlindBoxItem(
            id: "learn_13", category: .learn,
            title: "学3个手机修图调色参数",
            detail: "学一套电影感或胶片感的修图参数，把你相册里的一张废片拯救成大片。",
            clue: "画面光影瞬间质感升级！",
            quote: "没有废片，只有还没觉醒的调色大师。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "帮好友免费修一张自拍",
            badgeSymbol: "slider.horizontal.3"
        ),
        BlindBoxItem(
            id: "learn_14", category: .learn,
            title: "10分钟速读一篇深度长文",
            detail: "放弃15秒短视频，找一篇干货满满的深度长文，安静读完并写下30字感悟。",
            clue: "大脑正在进行高质量深呼吸。",
            quote: "在碎片化时代，专注力是最稀缺的超能力。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把文章链接和感悟分享给好友",
            badgeSymbol: "doc.text.magnifyingglass"
        ),
        BlindBoxItem(
            id: "learn_15", category: .learn,
            title: "学一个实用急救/生活小技能",
            detail: "花5分钟学会海姆立克急救法、正确系鞋带或快速叠衣服技巧。",
            clue: "关键时刻能救命的硬核知识+1。",
            quote: "技能多不压身，主打一个靠谱不烧心。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "现场演示给身边的朋友看",
            badgeSymbol: "cross.case.fill"
        ),
        BlindBoxItem(
            id: "learn_16", category: .learn,
            title: "学5句粤语/方言地道表达",
            detail: "挑一门你感兴趣的方言（粤语/川渝话/东北话），学会5句最地道的生活用语。",
            clue: "充满活人感的趣味口音正在加载。",
            quote: "学会这几句，去旅游绝对不被宰。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "用刚学的方言给好友发一条语音",
            badgeSymbol: "waveform"
        ),
        BlindBoxItem(
            id: "learn_17", category: .learn,
            title: "画一幅3分钟抽象简笔画",
            detail: "不管画技多烂，拿纸笔3分钟画出你今天的心情或一只小猫。",
            clue: "铅笔飞速涂鸦的声音，灵魂画手降临。",
            quote: "毕加索看了都说很有活人感。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "把你的抽象画设为聊天背景1天",
            badgeSymbol: "scribble.variable"
        ),
        BlindBoxItem(
            id: "learn_18", category: .learn,
            title: "学一个超酷的魔术/纸牌小把戏",
            detail: "搜一个1分钟零道具小魔术，练熟它，下次聚会直接成为全场焦点。",
            clue: "见证奇迹的时刻到了！",
            quote: "社交破冰神器，学会直接老叟戏顽童。",
            rarity: .superRare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "录一段穿帮魔术发给好友笑",
            badgeSymbol: "suit.spade.fill"
        ),
        BlindBoxItem(
            id: "learn_19", category: .learn,
            title: "整理一个专属灵感/知识库",
            detail: "把你微信收藏夹里吃灰的文章和截图分类整理一遍，删掉过时的，留下精华。",
            clue: "数字空间瞬间变得井井有条。",
            quote: "整理信息，就是整理你的人生。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把收藏夹最离谱的一条分享给好友",
            badgeSymbol: "folder.fill.badge.gearshape"
        ),
        BlindBoxItem(
            id: "learn_20", category: .learn,
            title: "模仿一段经典喜剧台词配音",
            detail: "挑一段周星驰电影或热门动画的经典片段，用手机录一段属于你的配音。",
            clue: "喜剧之王附体，笑声停不下来。",
            quote: "这段配音，我将辞职在家全职研究！",
            rarity: .superRare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "把配音发给好友接受无情吐槽",
            badgeSymbol: "theatermasks.fill"
        ),
        BlindBoxItem(
            id: "learn_21", category: .learn,
            title: "【SSR】电影感手机摄影课",
            detail: "打开手机2x或3x焦段，利用自然光影，在身边拍出3张有故事感的照片。",
            clue: "清脆的快门声！你的审美即将升级。",
            quote: "好照片不靠设备，靠你此刻发现美的眼睛。",
            rarity: .hiddenSSR, budget: .low, durationMinutes: 120,
            penaltySuggestion: "帮好友免费拍一组精修照",
            badgeSymbol: "camera.aperture"
        ),
        BlindBoxItem(
            id: "learn_22", category: .learn,
            title: "【SSR】开启你的“一人公司”脑暴",
            detail: "花20分钟写下3个你最擅长的技能，构思一个能靠自己赚到副业第一桶金的小点子。",
            clue: "金光爆发！超级个体的大门正在打开！",
            quote: "种下一颗想法的种子，静待大结果！",
            rarity: .hiddenSSR, budget: .low, durationMinutes: 120,
            penaltySuggestion: "请好友喝杯咖啡聊聊你的点子",
            badgeSymbol: "lightbulb.max.fill"
        ),
        BlindBoxItem(
            id: "do_01", category: .doTask,
            title: "桌面/相册10分钟断舍离",
            detail: "清理掉桌面上5件杂物，或删掉手机相册里30张没用的截图。",
            clue: "听起来像东西被整齐归位的声音。",
            quote: "物理空间清爽了，脑子里的杂念也会少一半。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把乱糟糟的桌面拍给好友看",
            badgeSymbol: "trash.slash.fill"
        ),
        BlindBoxItem(
            id: "do_02", category: .doTask,
            title: "重启一段老友联系",
            detail: "翻翻通讯录，给一个很久没聊的老朋友发一句“最近还好吗？”。",
            clue: "手机屏幕亮起一条久违的消息提示。",
            quote: "主动一点，很多美好的故事就从这一句开始。",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "发5元红包到好友群",
            badgeSymbol: "message.fill"
        ),
        BlindBoxItem(
            id: "do_03", category: .doTask,
            title: "多巴胺暴汗20分钟",
            detail: "去楼下快走、慢跑2公里，或者跟着视频做一组20分钟燃脂/拉伸。",
            clue: "心跳加速的节奏感，充满力量。",
            quote: "多巴胺不会骗人，动完你会感谢现在的自己。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "明天加练20个俯卧撑",
            badgeSymbol: "figure.run"
        ),
        BlindBoxItem(
            id: "do_04", category: .doTask,
            title: "数字戒断1小时",
            detail: "把手机开启飞行模式或扣在桌上1小时，只做现实世界里的事。",
            clue: "安静得能听见秒针走动的声音。",
            quote: "拿回注意力，你就拿回了对生活的掌控权。",
            rarity: .superRare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "给好友发一个5元监督费",
            badgeSymbol: "airplane"
        ),
        BlindBoxItem(
            id: "do_05", category: .doTask,
            title: "给手机和电脑换一套全新壁纸",
            detail: "挑一张让你看了心情瞬间变好的高颜值壁纸，给每天看几百次的屏幕换个心情。",
            clue: "屏幕亮起，视觉焕然一新。",
            quote: "微小的改变，也能带来巨大的情绪价值。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "把新壁纸分享给好友",
            badgeSymbol: "iphone.gen3"
        ),
        BlindBoxItem(
            id: "do_06", category: .doTask,
            title: "大声夸奖镜子里的老己3句",
            detail: "对着镜子认真说出自己今天的3个优点，不许敷衍，说完微笑打卡。",
            clue: "温柔又充满能量的自我对话。",
            quote: "爱你老己，明天见！",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "发朋友圈：今天也是被老己迷倒的一天",
            badgeSymbol: "heart.circle.fill"
        ),
        BlindBoxItem(
            id: "do_07", category: .doTask,
            title: "今晚提前30分钟上床睡觉",
            detail: "不刷手机、不熬夜，今晚比平时早睡半小时，给自己一个高质量睡眠大结果。",
            clue: "枕头散发出柔软的云朵气息。",
            quote: "早睡一次，等于给身体做了一次免费SPA。",
            rarity: .rare, budget: .low, durationMinutes: 180,
            penaltySuggestion: "如果熬夜了，明天请好友吃早餐",
            badgeSymbol: "bed.double.fill"
        ),
        BlindBoxItem(
            id: "do_08", category: .doTask,
            title: "把房间彻底换个小布局",
            detail: "移动一盆绿植、换一套床单或整理书架，让熟悉的空间产生新鲜感。",
            clue: "家具挪动，好运气也跟着流动起来。",
            quote: "换个视角看房间，心情立刻不基础。",
            rarity: .rare, budget: .low, durationMinutes: 150,
            penaltySuggestion: "拍一张改造前后对比照",
            badgeSymbol: "lamp.desk.fill"
        ),
        BlindBoxItem(
            id: "do_09", category: .doTask,
            title: "给家人打一通5分钟闲聊电话",
            detail: "不聊压力、不报喜不报忧，单纯问问爸妈今天吃了什么、天气怎么样。",
            clue: "电话那头传来熟悉又温暖的声音。",
            quote: "有些爱不需要理由，打通电话就是最好的礼物。",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "给家人发一个暖心红包",
            badgeSymbol: "phone.fill"
        ),
        BlindBoxItem(
            id: "do_10", category: .doTask,
            title: "做一次彻底的“赛博大扫除”",
            detail: "退订10个不再看的公众号、清理微信缓存、删除3个吃灰的App。",
            clue: "手机瞬间轻了2个G，呼吸都顺畅了。",
            quote: "信息减负，大脑才不会过载。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "晒出你的微信存储空间截图",
            badgeSymbol: "sparkles.rectangle.stack.fill"
        ),
        BlindBoxItem(
            id: "do_11", category: .doTask,
            title: "泡个热水脚+听一首老歌",
            detail: "接一盆42度左右的热水泡脚15分钟，彻底洗掉一整天的班味和疲惫。",
            clue: "热气腾腾，全身毛孔都在欢呼。",
            quote: "泡脚一开，中式DNA直接拉满。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "明天多喝两杯温水",
            badgeSymbol: "drop.fill"
        ),
        BlindBoxItem(
            id: "do_12", category: .doTask,
            title: "给身边的陌生人一次善意",
            detail: "帮后面的人扶一下门、对外卖小哥说声谢谢辛苦了，或给保洁阿姨一个微笑。",
            clue: "世界因为你这个微小的举动变暖了一点。",
            quote: "传递出去的善意，总会以另一种方式回到你身边。",
            rarity: .rare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "在备忘录记下今天一件开心的小事",
            badgeSymbol: "hands.clap.fill"
        ),
        BlindBoxItem(
            id: "do_13", category: .doTask,
            title: "列一张“今年必做10件小事”清单",
            detail: "不写宏大目标，只写10件你真心想做、能让你快乐的小事（比如看海、露营）。",
            clue: "笔尖沙沙作响，对生活的期待感回来了。",
            quote: "生活要有奔头，哪怕是一件很小的事。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "立刻选其中一件定下日期",
            badgeSymbol: "list.bullet.clipboard.fill"
        ),
        BlindBoxItem(
            id: "do_14", category: .doTask,
            title: "用非惯用手刷牙/吃饭10分钟",
            detail: "尝试用左手（或非惯用手）完成一件日常小事，激活沉睡的右脑神经元。",
            clue: "有点笨拙但莫名好笑的奇特体验。",
            quote: "打破自动化惯性，找回久违的活人感。",
            rarity: .rare, budget: .low, durationMinutes: 60,
            penaltySuggestion: "录一段搞笑操作发给好友",
            badgeSymbol: "hand.raised.fill"
        ),
        BlindBoxItem(
            id: "do_15", category: .doTask,
            title: "晒晒太阳+做10次深呼吸",
            detail: "走到阳台或户外，闭眼感受阳光照在脸上，慢慢做10次深呼吸。",
            clue: "天然免费的维生素D正在疯狂充值。",
            quote: "植物需要光合作用，人类也一样。",
            rarity: .common, budget: .low, durationMinutes: 60,
            penaltySuggestion: "拍一张有阳光光影的照片",
            badgeSymbol: "sun.max.trianglebadge.exclamationmark.fill"
        ),
        BlindBoxItem(
            id: "do_16", category: .doTask,
            title: "给自己泡一杯特调饮品",
            detail: "用家里现有的茶包、牛奶、冰块或水果，手搓一杯专属“盲盒特调”。",
            clue: "冰块摇晃的声音，居家调酒师上线。",
            quote: "手搓特调，好不好喝不重要，仪式感必须到位。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "闭眼一口气喝完自己的特调",
            badgeSymbol: "wineglass.fill"
        ),
        BlindBoxItem(
            id: "do_17", category: .doTask,
            title: "翻看3年前的旧照片5分钟",
            detail: "把相册滑到3年前的今天，看看那时候的你在哪、在烦恼什么，笑一笑。",
            clue: "时光机启动，一场跨越3年的赛博对账。",
            quote: "你看，当年以为过不去的坎，现在都成了笑谈。",
            rarity: .rare, budget: .low, durationMinutes: 90,
            penaltySuggestion: "选一张3年前的照片发朋友圈",
            badgeSymbol: "clock.arrow.circlepath"
        ),
        BlindBoxItem(
            id: "do_18", category: .doTask,
            title: "完成一件你拖延了超过一周的小事",
            detail: "不管是回一条消息、寄一个快递还是缝一颗扣子，今天花5分钟彻底干掉它！",
            clue: "压在心头的一块小石头轰然落地！",
            quote: "干掉拖延症的爽感，比刷1小时手机强百倍！",
            rarity: .superRare, budget: .low, durationMinutes: 120,
            penaltySuggestion: "发朋友圈：我终于把拖延症治好了",
            badgeSymbol: "checkmark.seal.fill"
        ),
        BlindBoxItem(
            id: "do_19", category: .doTask,
            title: "睡前写下“今日3件感恩小事”",
            detail: "不需要大事，哪怕是“今天风很舒服”“外卖没洒”，写下来治愈自己。",
            clue: "温柔的笔触，把平凡的一天变成宝藏。",
            quote: "越懂得庆祝微小的大结果，人生越顺遂。",
            rarity: .common, budget: .low, durationMinutes: 120,
            penaltySuggestion: "发给好友一句“谢谢你一直在”",
            badgeSymbol: "book.pages.fill"
        ),
        BlindBoxItem(
            id: "do_20", category: .doTask,
            title: "来一场10分钟“只听歌不看屏”",
            detail: "把手机锁屏放远，选3首最爱的歌，闭上眼睛只用耳朵感受旋律和鼓点。",
            clue: "沉浸式音浪包裹全身，极其解压。",
            quote: "耳朵的顶级SPA，建议每天安排。",
            rarity: .common, budget: .low, durationMinutes: 90,
            penaltySuggestion: "把这3首歌组成歌单发给好友",
            badgeSymbol: "headphones"
        ),
        BlindBoxItem(
            id: "do_21", category: .doTask,
            title: "【SSR】写给半年后自己的信",
            detail: "在备忘录写下3句给半年后自己的话，拍下截图打卡封存。",
            clue: "时间胶囊正在启动，这是一份穿越时空的契约。",
            quote: "你正在经历的此刻，终将成为未来笑着讲起的故事。",
            rarity: .hiddenSSR, budget: .low, durationMinutes: 120,
            penaltySuggestion: "请自己吃一顿大餐并反思",
            badgeSymbol: "envelope.badge.fill"
        ),
        BlindBoxItem(
            id: "do_22", category: .doTask,
            title: "【SSR】盲盒免死金牌·彻底摆烂日",
            detail: "恭喜抽中终极隐藏款！今天盲盒特批你无罪恶感躺平2小时，想干嘛就干嘛！",
            clue: "全屏金光！今日份终极特权已激活！",
            quote: "偶尔理直气壮地摆烂，也是最高级的爱你老己！",
            rarity: .hiddenSSR, budget: .low, durationMinutes: 120,
            penaltySuggestion: "居然连摆烂都鸽？罚你明天多睡1小时",
            badgeSymbol: "crown.fill"
        )
    ]

    static let penaltyWheelItems: [PenaltyWheelItem] = [
        PenaltyWheelItem(
            shortTitle: "朋友圈社死",
            fullDetail: "发一条朋友圈：“我承认我是今日鸽王，谁评论区扣1我给谁发1元安慰奖（限前3人）”且保留2小时！",
            tag: "社死级",
            color: Color(red: 0.78, green: 0.22, blue: 0.24)
        ),
        PenaltyWheelItem(
            shortTitle: "抽象语音",
            fullDetail: "给微信置顶第1位好友发一条10秒语音：“不知道，我的身材很曼妙，但我是个放鸽子的坏蛋。”",
            tag: "抽象级",
            color: Color(red: 0.85, green: 0.42, blue: 0.18)
        ),
        PenaltyWheelItem(
            shortTitle: "奶茶赎罪券",
            fullDetail: "立刻请监督你或离你最近的一位朋友喝一杯奶茶/咖啡（20元以内），绝不赖账！",
            tag: "破财级",
            color: Color(red: 0.78, green: 0.62, blue: 0.20)
        ),
        PenaltyWheelItem(
            shortTitle: "深蹲20个",
            fullDetail: "立刻原地做20个标准深蹲，边做边大喊“爱你老己，下次绝不放鸽子！”",
            tag: "体能级",
            color: Color(red: 0.14, green: 0.52, blue: 0.42)
        ),
        PenaltyWheelItem(
            shortTitle: "丑照换头像",
            fullDetail: "现拍一张最搞怪的鼻孔自拍，设为微信头像（或发给好友）保留30分钟！",
            tag: "高能级",
            color: Color(red: 0.16, green: 0.44, blue: 0.74)
        ),
        PenaltyWheelItem(
            shortTitle: "彩虹屁轰炸",
            fullDetail: "给好友手打一段不少于50字的夸张彩虹屁，必须包含“夯爆了”“低山臭水遇知音”两个词！",
            tag: "甜度级",
            color: Color(red: 0.34, green: 0.36, blue: 0.56)
        ),
        PenaltyWheelItem(
            shortTitle: "6.66元红包",
            fullDetail: "给监督人或好友群发一个 6.66 元拼手气红包，备注：“鸽王进贡，求放过”。",
            tag: "破财级",
            color: Color(red: 0.62, green: 0.24, blue: 0.36)
        ),
        PenaltyWheelItem(
            shortTitle: "欧皇免罚卡",
            fullDetail: "居然转到了万中无一的【免死金牌】！本次违约特赦免罚，但下次双倍奉还！",
            tag: "幸运SSR",
            color: Color(red: 0.22, green: 0.56, blue: 0.58)
        )
    ]

    static func drawItem(
        category: BoxCategory,
        budget: BudgetFilter,
        forceSSR: Bool = false,
        ssrRateBoost: Bool = false,
        excludedIDs: Set<String> = [],
        seed: Int? = nil
    ) -> BlindBoxItem {
        let basePool = allItems.filter { item in
            item.category == category && (budget == .any || item.budget == .any || item.budget == budget)
        }
        let categoryAll = allItems.filter { $0.category == category }
        let fullCandidates = basePool.isEmpty ? categoryAll : basePool

        if let seed = seed {
            let index = abs(seed) % fullCandidates.count
            return fullCandidates[index]
        }

        // 严格过滤黑名单（反悔排重 + 无放回抽签袋）
        let freshCandidates = fullCandidates.filter { !excludedIDs.contains($0.id) }
        let candidates = freshCandidates.isEmpty ? fullCandidates : freshCandidates

        if forceSSR, let ssr = candidates.filter({ $0.rarity == .hiddenSSR }).randomElement() {
            return ssr
        }
        let ssrThreshold = ssrRateBoost ? 30 : 15
        let roll = Int.random(in: 1...100)
        if roll <= ssrThreshold, let ssr = candidates.filter({ $0.rarity == .hiddenSSR }).randomElement() {
            return ssr
        } else if roll <= 42, let sr = candidates.filter({ $0.rarity == .superRare }).randomElement() {
            return sr
        } else if roll <= 72, let r = candidates.filter({ $0.rarity == .rare }).randomElement() {
            return r
        }
        return candidates.randomElement()!
    }
}


extension BlindBoxData {
    static let giftTemplates: [GiftTemplate] = [
        GiftTemplate(tag: "情侣甜蜜", title: "今晚我请你吃顿好的", detail: "立刻选一家你想去的店，发定位给我，今晚我买单！", penalty: "罚你亲我一下并夸我三句"),
        GiftTemplate(tag: "闺蜜勒索", title: "立刻拍一张现在的状态", detail: "不许美颜不许找角度，3分钟内拍一张当前工位/自拍发我！", penalty: "请我喝一杯霸王茶姬"),
        GiftTemplate(tag: "损友整蛊", title: "抽象语音挑战", detail: "给我发一条10秒语音，深情朗诵：“不知道，我的身材很曼妙。”", penalty: "发 6.66 元鸽王红包"),
        GiftTemplate(tag: "周末逃跑", title: "周末村咖/公园约会", detail: "本周六下午空出2小时，不许说累，跟我去喝咖啡晒太阳！", penalty: "下次聚餐全权负责找店"),
        GiftTemplate(tag: "室友跑腿", title: "顺路带份快乐水", detail: "回来路上顺手帮我带一瓶冰阔落或烤肠，功德+10086！", penalty: "承包宿舍三天倒垃圾"),
        GiftTemplate(tag: "反内耗", title: "立刻去休息15分钟", detail: "放下手头所有事，去倒杯温水看看窗外，这是盲盒的强制命令！", penalty: "罚你今晚必须11点前睡觉")
    ]
}
