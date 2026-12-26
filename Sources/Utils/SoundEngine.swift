import Foundation
import AVFoundation
import UIKit

final class SoundEngine: ObservableObject {
    static let shared = SoundEngine()

    @Published var isMuted: Bool {
        didSet { UserDefaults.standard.set(isMuted, forKey: "blindbox_muted_v4") }
    }

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let sampleRate: Double = 44100.0
    private var isEngineStarted = false

    private init() {
        self.isMuted = UserDefaults.standard.bool(forKey: "blindbox_muted_v4")
        setupEngine()
    }

    private func setupEngine() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            try engine.start()
            player.play()
            isEngineStarted = true
        } catch {
            isEngineStarted = false
        }
    }

    private func ensureRunning() {
        if !engine.isRunning {
            try? engine.start()
            player.play()
        }
    }

    private func playBuffer(_ samples: [Float]) {
        guard !isMuted, isEngineStarted, !samples.isEmpty else { return }
        ensureRunning()
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)) else { return }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        if let channelData = buffer.floatChannelData?[0] {
            for i in 0..<samples.count { channelData[i] = samples[i] }
        }
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    func playTearTick() {
        let count = Int(sampleRate * 0.032)
        var samples = [Float](repeating: 0, count: count)
        var last: Float = 0
        for i in 0..<count {
            let env = Float(1.0 - Double(i) / Double(count))
            let noise = Float.random(in: -1...1)
            let hp = noise - 0.75 * last
            last = noise
            samples[i] = hp * env * 0.28
        }
        playBuffer(samples)
        Haptics.selection()
    }

    func playShakeRattle() {
        let count = Int(sampleRate * 0.14)
        var samples = [Float](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let burst1 = t < 0.04 ? sin(2 * .pi * 520 * t) * exp(-t * 75) : 0
            let t2 = t - 0.065
            let burst2 = (t2 > 0 && t2 < 0.05) ? sin(2 * .pi * 680 * t2) * exp(-t2 * 65) : 0
            samples[i] = Float((burst1 + burst2) * 0.45)
        }
        playBuffer(samples)
        Haptics.medium()
    }

    func playBoxOpen(isSSR: Bool) {
        if isSSR {
            let notes: [Double] = [523.25, 659.25, 783.99, 1046.50]
            let noteDur = 0.085
            let total = Int(sampleRate * 0.65)
            var samples = [Float](repeating: 0, count: total)
            for (idx, freq) in notes.enumerated() {
                let startSample = Int(Double(idx) * noteDur * sampleRate)
                for i in startSample..<total {
                    let t = Double(i - startSample) / sampleRate
                    samples[i] += Float(sin(2 * .pi * freq * t) * exp(-t * 5.5) * 0.22)
                }
            }
            playBuffer(samples)
            Haptics.success()
        } else {
            let total = Int(sampleRate * 0.22)
            var samples = [Float](repeating: 0, count: total)
            for i in 0..<total {
                let t = Double(i) / sampleRate
                let freq = 420.0 + 520.0 * (t / 0.22)
                samples[i] = Float(sin(2 * .pi * freq * t) * exp(-t * 14.0) * 0.35)
            }
            playBuffer(samples)
            Haptics.heavy()
        }
    }

    func playWheelTick() {
        let count = Int(sampleRate * 0.018)
        var samples = [Float](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            samples[i] = Float(sin(2 * .pi * 1250 * t) * exp(-t * 180.0) * 0.35)
        }
        playBuffer(samples)
        Haptics.light()
    }

    func playStampThud() {
        let count = Int(sampleRate * 0.18)
        var samples = [Float](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let freq = 180.0 * exp(-t * 12.0) + 55.0
            samples[i] = Float(sin(2 * .pi * freq * t) * exp(-t * 18.0) * 0.6)
        }
        playBuffer(samples)
        Haptics.heavy()
    }

    // 6. 3D 动漫角色/猫狗互动音效（Q弹互动音 / 猫咪轻喵 / 狗狗轻汪）
    func playCompanionInteract(isCat: Bool, isDog: Bool) {
        if isCat {
            let total = Int(sampleRate * 0.24)
            var samples = [Float](repeating: 0, count: total)
            for i in 0..<total {
                let t = Double(i) / sampleRate
                let p = t / 0.24
                let freq = 680.0 + 380.0 * sin(.pi * p)
                let env = sin(.pi * p) * exp(-t * 3.0)
                samples[i] = Float(sin(2 * .pi * freq * t) * env * 0.26)
            }
            playBuffer(samples)
            Haptics.light()
        } else if isDog {
            let total = Int(sampleRate * 0.20)
            var samples = [Float](repeating: 0, count: total)
            for i in 0..<total {
                let t = Double(i) / sampleRate
                let b1 = t < 0.065 ? sin(2 * .pi * (340 - 120 * t / 0.065) * t) * exp(-t * 28) : 0
                let t2 = t - 0.10
                let b2 = (t2 > 0 && t2 < 0.07) ? sin(2 * .pi * (390 - 140 * t2 / 0.07) * t2) * exp(-t2 * 25) : 0
                samples[i] = Float((b1 + b2) * 0.38)
            }
            playBuffer(samples)
            Haptics.medium()
        } else {
            let total = Int(sampleRate * 0.18)
            var samples = [Float](repeating: 0, count: total)
            for i in 0..<total {
                let t = Double(i) / sampleRate
                let freq = 520.0 + 420.0 * (t / 0.18)
                let env = exp(-t * 15.0)
                samples[i] = Float(sin(2 * .pi * freq * t) * env * 0.30)
            }
            playBuffer(samples)
            Haptics.light()
        }
    }

    // 7. 今日气运空灵颂钵/风铃祝福音效
    func playBlessingBell() {
        let total = Int(sampleRate * 0.85)
        var samples = [Float](repeating: 0, count: total)
        let freqs: [(Double, Double)] = [(528.0, 0.22), (792.0, 0.12), (1056.0, 0.08)]
        for i in 0..<total {
            let t = Double(i) / sampleRate
            var val = 0.0
            for (f, amp) in freqs {
                val += sin(2 * .pi * f * t) * exp(-t * 3.2) * amp
            }
            samples[i] = Float(val)
        }
        playBuffer(samples)
        Haptics.success()
    }

    // 8. 拍立得机械快门 + 吐片马达声
    func playPolaroidShutter() {
        let total = Int(sampleRate * 0.48)
        var samples = [Float](repeating: 0, count: total)
        for i in 0..<total {
            let t = Double(i) / sampleRate
            // 0~0.04s 机械快门咔嚓
            let click = t < 0.035 ? Float.random(in: -1...1) * Float(exp(-t * 95.0)) * 0.55 : 0
            // 0.10~0.46s 拍立得吐纸微弱马达嗡嗡声
            let motor: Float = (t > 0.10 && t < 0.46) ? Float(sin(2 * .pi * 165 * t) * 0.08 + Double.random(in: -0.05...0.05)) : 0
            samples[i] = click + motor
        }
        playBuffer(samples)
        Haptics.heavy()
    }

    // 9. 掷圣杯木质清脆落地声
    func playWoodClack() {
        let total = Int(sampleRate * 0.22)
        var samples = [Float](repeating: 0, count: total)
        for i in 0..<total {
            let t = Double(i) / sampleRate
            let hit1 = t < 0.06 ? sin(2 * .pi * 820 * t) * exp(-t * 55) : 0
            let t2 = t - 0.09
            let hit2 = (t2 > 0 && t2 < 0.08) ? sin(2 * .pi * 740 * t2) * exp(-t2 * 48) : 0
            samples[i] = Float((hit1 + hit2) * 0.48)
        }
        playBuffer(samples)
        Haptics.medium()
    }
}

enum Haptics {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func heavy() { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    static func selection() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
}
