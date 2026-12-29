import Foundation
import AVFoundation
import SwiftUI

enum VoicePersona {
    case energeticCat   // 元气傲娇少女音（狸花猫 / 小橘 / 幸运女神）
    case luckyChibi     // 奶气喜庆小童/财神音（财神爷）
    case chillBuddy     // 慵懒温和青年音（招福大黄 / 阿星 / 天官 / 月老）

    var pitch: Float {
        switch self {
        case .energeticCat: return 1.24
        case .luckyChibi:   return 1.16
        case .chillBuddy:   return 0.88
        }
    }

    var rate: Float {
        switch self {
        case .energeticCat: return 0.52
        case .luckyChibi:   return 0.50
        case .chillBuddy:   return 0.46
        }
    }

    var badgeName: String {
        switch self {
        case .energeticCat: return "元气傲娇音"
        case .luckyChibi:   return "喜庆财神音"
        case .chillBuddy:   return "慵懒治愈音"
        }
    }

    static func forCharacter(_ char: CompanionCharacter) -> VoicePersona {
        switch char {
        case .mibao, .orangeCat, .xiaoju, .fortuna: return .energeticCat
        case .caishen: return .luckyChibi
        case .wangcai, .axing, .tianguan, .yuelao: return .chillBuddy
        }
    }
}

final class VoiceCompanionEngine: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = VoiceCompanionEngine()

    @Published var isVoiceEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isVoiceEnabled, forKey: "blindbox_tts_fallback_v13_1")
            if !isVoiceEnabled { stopSpeaking() }
        }
    }
    @Published var isSpeaking: Bool = false
    @Published var currentSubtitle: String = ""

    private let synthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVAudioPlayer?

    private override init() {
        // 默认优先播放真人配音音频文件（Sources/Resources/Voices/*.m4a），默认关闭生硬的系统机械朗读
        if UserDefaults.standard.object(forKey: "blindbox_tts_fallback_v13_1") != nil {
            self.isVoiceEnabled = UserDefaults.standard.bool(forKey: "blindbox_tts_fallback_v13_1")
        } else {
            self.isVoiceEnabled = false
        }
        super.init()
        synthesizer.delegate = self
    }

    private func preferredChineseVoice(for persona: VoicePersona) -> AVSpeechSynthesisVoice? {
        let zhVoices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix("zh-CN") }
        // 优先选择 iOS 17+ 高品质 Enhanced / Premium 语音
        let sorted = zhVoices.sorted { lhs, rhs in
            lhs.quality.rawValue > rhs.quality.rawValue
        }
        if persona == .chillBuddy {
            if let male = sorted.first(where: { $0.name.contains("Yunjian") || $0.name.contains("Kangkang") || $0.identifier.lowercased().contains("male") }) {
                return male
            }
        }
        return sorted.first ?? AVSpeechSynthesisVoice(language: "zh-CN")
    }

    /// 若 Sources/Resources/Voices/ 下放入了真人/AI 精配音频则优先播放，否则无缝使用人设语音合成
    private func tryPlayBundledAudio(filePrefix: String) -> Bool {
        for ext in ["m4a", "mp3", "wav"] {
            if let url = Bundle.main.url(forResource: filePrefix, withExtension: ext)
                ?? Bundle.main.url(forResource: filePrefix, withExtension: ext, subdirectory: "Voices") {
                do {
                    audioPlayer = try AVAudioPlayer(contentsOf: url)
                    audioPlayer?.play()
                    DispatchQueue.main.async { self.isSpeaking = true }
                    let dur = audioPlayer?.duration ?? 2.0
                    DispatchQueue.main.asyncAfter(deadline: .now() + dur) {
                        self.isSpeaking = false
                    }
                    return true
                } catch {
                    return false
                }
            }
        }
        return false
    }

    func speak(_ text: String, persona: VoicePersona, bundledAudioName: String? = nil) {
        guard !SoundEngine.shared.isMuted else { return }
        stopSpeaking()

        DispatchQueue.main.async {
            self.currentSubtitle = text
        }

        // 1. 优先播放真人/AI 精配音频（放入 Sources/Resources/Voices/ 即自动生效）
        if let name = bundledAudioName, tryPlayBundledAudio(filePrefix: name) {
            return
        }

        // 2. 若未放入真人音频且未手动开启系统语音兜底，则只展示气泡与解压拟声，不播机械音
        guard isVoiceEnabled else { return }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = preferredChineseVoice(for: persona)
        utterance.pitchMultiplier = persona.pitch
        utterance.rate = persona.rate
        utterance.volume = 0.92
        utterance.preUtteranceDelay = 0.05

        DispatchQueue.main.async { self.isSpeaking = true }
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        audioPlayer?.stop()
        DispatchQueue.main.async { self.isSpeaking = false }
    }

    // MARK: - 场景化特色配音
    func speakClue(for character: CompanionCharacter, clue: String) {
        let persona = VoicePersona.forCharacter(character)
        let prefix: String
        switch persona {
        case .energeticCat: prefix = "喵呜！偷偷告诉你盒子里有线索："
        case .luckyChibi:   prefix = "恭喜发财！本财神帮你听了一下："
        case .chillBuddy:   prefix = "嗯，我听着这盒子有点意思："
        }
        speak(prefix + clue, persona: persona)
    }

    func speakBoxOpen(for character: CompanionCharacter, itemTitle: String, isSSR: Bool) {
        let persona = VoicePersona.forCharacter(character)
        let line: String
        if isSSR {
            switch persona {
            case .energeticCat: line = "哇塞！居然开出隐藏特赏，\(itemTitle)！算你运气好，晚上记得加罐罐！"
            case .luckyChibi:   line = "恭喜发财！隐藏特赏，\(itemTitle)！今天你的好运指数直接爆表！"
            case .chillBuddy:   line = "可以啊，直接拿下了隐藏特赏，\(itemTitle)。绝不反悔哦。"
            }
        } else {
            switch persona {
            case .energeticCat: line = "喵呜！今日限定盲盒是，\(itemTitle)！快来按爪签契约，不许放鸽子哦！"
            case .luckyChibi:   line = "猫爪一戳，好运到家！今天安排你去，\(itemTitle)！"
            case .chillBuddy:   line = "怎么才来？今天的契约是，\(itemTitle)，要一起完成吗？"
            }
        }
        speak(line, persona: persona)
    }

    func speakCoopMatch(partnerName: String) {
        SoundEngine.shared.playPawHighFive()
        speak("同频契约达成！你和\(partnerName)的契约度百分之百，谁先放鸽子谁请喝奶茶！", persona: .energeticCat)
    }

    func speakCollectionLine(for character: CompanionCharacter) {
        let persona = VoicePersona.forCharacter(character)
        let signatureLines: [String]
        switch character {
        case .mibao:
            signatureLines = [
                "喵呜！今日限定盲盒已经送达啦，快来按爪签契约，不许放鸽子哦！",
                "哼，这次开出特赏算你运气好，晚上记得给我加罐罐！"
            ]
        case .caishen:
            signatureLines = [
                "恭喜发财！猫爪一戳，财源到家！今天的发财指数，爆表！",
                "木鱼敲一下，烦恼全退散，功德加一加一再加一！"
            ]
        case .wangcai:
            signatureLines = [
                "怎么才来？等你好久了。今天的同频任务，要一起做完吗？",
                "坐下歇会吧，有我招福大黄罩着，今天绝不内耗。"
            ]
        default:
            signatureLines = character.pokeLines
        }
        let line = signatureLines.randomElement() ?? "大吉大利！"
        speak(line, persona: persona, bundledAudioName: "\(character.videoPrefix)_line")
    }

    func speakPetGreeting(pet: PetProfile) {
        let persona: VoicePersona = pet.species == .dog ? .chillBuddy : .energeticCat
        let line = "你摸了摸\(pet.ownerName)家的\(pet.name)！\(pet.bio)"
        speak(line, persona: persona)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }
}
