import Foundation
import AVFoundation
import UIKit

final class SoundEngine: ObservableObject {
    static let shared = SoundEngine()

    @Published var isMuted: Bool {
        didSet {
            UserDefaults.standard.set(isMuted, forKey: "blindbox_muted_v4")
            if isMuted { stopLoFiBgm() }
        }
    }

    @Published var isLoFiBgmEnabled: Bool = false

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let bgmPlayer = AVAudioPlayerNode()
    private let sampleRate: Double = 44100.0
    private var isEngineStarted = false
    private var bgmTimer: Timer?
    private var bgmStep = 0

    private init() {
        self.isMuted = UserDefaults.standard.bool(forKey: "blindbox_muted_v4")
        setupEngine()
    }

    private func setupEngine() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
            engine.attach(player)
            engine.attach(bgmPlayer)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            engine.connect(bgmPlayer, to: engine.mainMixerNode, format: format)
            bgmPlayer.volume = 0.22
            try engine.start()
            player.play()
            bgmPlayer.play()
            isEngineStarted = true
        } catch {
            isEngineStarted = false
        }
    }

    private func ensureRunning() {
        if !engine.isRunning {
            try? engine.start()
            player.play()
            bgmPlayer.play()
        }
    }

    private func playBuffer(_ samples: [Float], on targetPlayer: AVAudioPlayerNode? = nil) {
        guard !isMuted, isEngineStarted, !samples.isEmpty else { return }
        ensureRunning()
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)) else { return }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        if let channelData = buffer.floatChannelData?[0] {
            for i in 0..<samples.count { channelData[i] = samples[i] }
        }
        (targetPlayer ?? player).scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }

    // MARK: - 国风 Lo-Fi 轻快五声音阶氛围 BGM（阮/铃铛微电音质感，零包体积）
    func toggleLoFiBgm() {
        if isLoFiBgmEnabled {
            stopLoFiBgm()
        } else {
            if isMuted { isMuted = false }
            startLoFiBgm()
        }
    }

    private func startLoFiBgm() {
        isLoFiBgmEnabled = true
        bgmTimer?.invalidate()
        // 中国五声音阶 Lo-Fi 舒缓循环 (C4, D4, E4, G4, A4, C5)
        let pentatonic: [Double] = [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 392.00, 329.63]
        playLoFiPluck(freq: pentatonic[0])
        bgmStep = 1
        bgmTimer = Timer.scheduledTimer(withTimeInterval: 0.72, repeats: true) { [weak self] _ in
            guard let self = self, self.isLoFiBgmEnabled, !self.isMuted else { return }
            let freq = pentatonic[self.bgmStep % pentatonic.count]
            self.playLoFiPluck(freq: freq)
            self.bgmStep += 1
        }
    }

    func stopLoFiBgm() {
        isLoFiBgmEnabled = false
        bgmTimer?.invalidate()
        bgmTimer = nil
        bgmPlayer.stop()
        if engine.isRunning { bgmPlayer.play() }
    }

    private func playLoFiPluck(freq: Double) {
        let count = Int(sampleRate * 0.62)
        var samples = [Float](repeating: 0, count: count)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let fundamental = sin(2 * .pi * freq * t)
            let harmonic = 0.25 * sin(2 * .pi * (freq * 2.0) * t)
            let warmEnv = exp(-t * 4.2) * (1.0 - exp(-t * 90.0))
            samples[i] = Float((fundamental + harmonic) * warmEnv * 0.16)
        }
        playBuffer(samples, on: bgmPlayer)
    }

    // MARK: - v13.0 升级解压 Sound UX
    /// 滑动启封：猫咪呼噜低频 + 机械拉链轻脆声
    func playPurrZipTick() {
        let count = Int(sampleRate * 0.042)
        var samples = [Float](repeating: 0, count: count)
        var last: Float = 0
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let env = Float(1.0 - Double(i) / Double(count))
            let noise = Float.random(in: -1...1)
            let zip = (noise - 0.72 * last) * 0.22
            last = noise
            let purr = Float(sin(2 * .pi * 28.0 * t) * sin(2 * .pi * 145.0 * t)) * 0.14
            samples[i] = (zip + purr) * env
        }
        playBuffer(samples)
        Haptics.selection()
    }

    /// 纸盒啵嘤弹开 + 小猫欢呼喵呜 + 彩带铃声
    func playPopMeowOpen(isSSR: Bool) {
        let total = Int(sampleRate * (isSSR ? 0.72 : 0.38))
        var samples = [Float](repeating: 0, count: total)
        for i in 0..<total {
            let t = Double(i) / sampleRate
            // 0~0.09s 啵嘤弹开空气音
            let pop = t < 0.09 ? sin(2 * .pi * (240.0 + 900.0 * t / 0.09) * t) * exp(-t * 28.0) * 0.42 : 0
            // 0.08~0.30s 软萌上扬喵呜音
            let mt = t - 0.08
            let meow: Double
            if mt > 0 && mt < 0.22 {
                let p = mt / 0.22
                let f = 640.0 + 440.0 * sin(.pi * p)
                meow = sin(2 * .pi * f * mt) * sin(.pi * p) * exp(-mt * 3.5) * 0.24
            } else {
                meow = 0
            }
            samples[i] = Float(pop + meow)
        }
        if isSSR {
            let notes: [Double] = [523.25, 659.25, 783.99, 1046.50]
            for (idx, freq) in notes.enumerated() {
                let startSample = Int((0.18 + Double(idx) * 0.08) * sampleRate)
                for i in startSample..<total {
                    let t = Double(i - startSample) / sampleRate
                    samples[i] += Float(sin(2 * .pi * freq * t) * exp(-t * 5.8) * 0.20)
                }
            }
        }
        playBuffer(samples)
        if isSSR { Haptics.success() } else { Haptics.heavy() }
    }

    /// 同频配对成功：两只猫爪“啪嗒”碰掌 + 轻快同频和弦
    func playPawHighFive() {
        let total = Int(sampleRate * 0.42)
        var samples = [Float](repeating: 0, count: total)
        for i in 0..<total {
            let t = Double(i) / sampleRate
            let clap = t < 0.045 ? Double.random(in: -1...1) * exp(-t * 85.0) * 0.45 : 0
            let ct = t - 0.05
            let chord = ct > 0 ? (sin(2 * .pi * 523.25 * ct) + sin(2 * .pi * 659.25 * ct) + sin(2 * .pi * 783.99 * ct)) * exp(-ct * 8.0) * 0.14 : 0
            samples[i] = Float(clap + chord)
        }
        playBuffer(samples)
        Haptics.success()
    }

    /// 典藏盖章：木质印章“咚” + 清脆铜钱叮当
    func playWoodenStampCoins() {
        let total = Int(sampleRate * 0.52)
        var samples = [Float](repeating: 0, count: total)
        for i in 0..<total {
            let t = Double(i) / sampleRate
            let thud = t < 0.14 ? sin(2 * .pi * (160.0 * exp(-t * 14.0) + 52.0) * t) * exp(-t * 22.0) * 0.55 : 0
            var coins = 0.0
            for (delay, freq) in [(0.11, 2180.0), (0.19, 2560.0), (0.27, 2940.0)] {
                let ct = t - delay
                if ct > 0 {
                    coins += sin(2 * .pi * freq * ct) * exp(-ct * 16.0) * 0.16
                }
            }
            samples[i] = Float(thud + coins)
        }
        playBuffer(samples)
        Haptics.heavy()
    }

    // 保留全部既有基础音效方法
    func playTearTick() { playPurrZipTick() }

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

    func playBoxOpen(isSSR: Bool) { playPopMeowOpen(isSSR: isSSR) }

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

    func playStampThud() { playWoodenStampCoins() }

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

    func playPolaroidShutter() {
        let total = Int(sampleRate * 0.48)
        var samples = [Float](repeating: 0, count: total)
        for i in 0..<total {
            let t = Double(i) / sampleRate
            let click = t < 0.035 ? Float.random(in: -1...1) * Float(exp(-t * 95.0)) * 0.55 : 0
            let motor: Float = (t > 0.10 && t < 0.46) ? Float(sin(2 * .pi * 165 * t) * 0.08 + Double.random(in: -0.05...0.05)) : 0
            samples[i] = click + motor
        }
        playBuffer(samples)
        Haptics.heavy()
    }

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
