import SwiftUI

enum PetSpecies: String, Codable, CaseIterable, Identifiable {
    case cat = "猫主子"
    case dog = "狗瑞兽"
    case other = "奇趣异宠"

    var id: String { rawValue }
    var defaultAsset: String {
        switch self {
        case .cat: return "art_mibao"
        case .dog: return "art_wangcai"
        case .other: return "art_caishen"
        }
    }
    var treatName: String {
        switch self {
        case .cat: return "小鱼干"
        case .dog: return "肉骨头"
        case .other: return "仙果"
        }
    }
}

struct PetProfile: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var species: PetSpecies
    var breed: String
    var ownerName: String
    var personalityTag: String
    var bio: String
    var photoFilename: String? = nil
    var fallbackAsset: String = "art_mibao"
    var petCount: Int = 0       // 被云撸/投喂次数

    static let personalityPresets = [
        "干饭王", "拆家逆子", "高冷主子", "粘人精", "招财进宝", "睡神附体", "社牛瑞兽"
    ]

    static let starterCloudPets: [PetProfile] = [
        PetProfile(
            id: "starter_dahuang",
            name: "招福大黄",
            species: .dog,
            breed: "中华田园犬",
            ownerName: "盲盒官方",
            personalityTag: "招财进宝",
            bio: "摇摇黄铜铃，今天好运全来找你！",
            photoFilename: nil,
            fallbackAsset: "art_wangcai",
            petCount: 88
        ),
        PetProfile(
            id: "starter_lihua",
            name: "锦鲤狸花",
            species: .cat,
            breed: "中华狸花猫",
            ownerName: "盲盒官方",
            personalityTag: "高冷主子",
            bio: "摸完本喵的锦鲤项圈，水逆退散~",
            photoFilename: nil,
            fallbackAsset: "art_mibao",
            petCount: 99
        )
    ]
}

struct PetCardSharePayload: Codable {
    let name: String
    let species: PetSpecies
    let breed: String
    let ownerName: String
    let personalityTag: String
    let bio: String
}

enum PetCardCodec {
    static let prefix = "BBX-PET:"

    static func encode(_ pet: PetProfile) -> String? {
        let payload = PetCardSharePayload(
            name: pet.name,
            species: pet.species,
            breed: pet.breed,
            ownerName: pet.ownerName,
            personalityTag: pet.personalityTag,
            bio: pet.bio
        )
        guard let data = try? JSONEncoder().encode(payload) else { return nil }
        return prefix + data.base64EncodedString()
    }

    static func decode(from rawText: String) -> PetProfile? {
        guard let range = rawText.range(of: prefix) else { return nil }
        let tail = String(rawText[range.upperBound...])
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=")
        let token = String(tail.unicodeScalars.prefix { allowed.contains($0) })
        guard let data = Data(base64Encoded: token),
              let payload = try? JSONDecoder().decode(PetCardSharePayload.self, from: data) else {
            return nil
        }
        return PetProfile(
            id: "cloud_\(UUID().uuidString.prefix(8))",
            name: payload.name,
            species: payload.species,
            breed: payload.breed,
            ownerName: payload.ownerName,
            personalityTag: payload.personalityTag,
            bio: payload.bio,
            photoFilename: nil,
            fallbackAsset: payload.species.defaultAsset,
            petCount: 1
        )
    }
}

enum PetAllianceMode: String, CaseIterable, Identifiable {
    case marriage = "瑞兽结亲帖"
    case sworn = "异姓拜把子盟书"

    var id: String { rawValue }
    var stampTop: String { self == .marriage ? "良缘" : "义结" }
    var stampBot: String { self == .marriage ? "天成" : "金兰" }
    var blessingLine: String {
        self == .marriage
        ? "两小无猜，干饭同盆；岁岁常相伴，猫狗双全大吉！"
        : "有福同享，拆家同扛；今日义结金兰，以后罩着你！"
    }
}
