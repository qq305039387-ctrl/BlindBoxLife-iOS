import SwiftUI
import AVFoundation
import UIKit

/// 方案 B：iOS 透明通道双轨无缝视频引擎（HEVC with Alpha .mov）
/// 底层常驻 Idle 无缝循环轨，顶层预加载 Action 互动轨（poke / celebrate），零闪烁切换；
/// 若当前角色尚未放入 .mov 视频，自动返回 hasVideo == false 以便视图平滑降级为高清透明 PNG。
final class AlphaCompanionPlayerView: UIView {
    private let idleLayer = AVPlayerLayer()
    private let actionLayer = AVPlayerLayer()

    private var idlePlayer: AVQueuePlayer?
    private var idleLooper: AVPlayerLooper?
    private var actionPlayer: AVPlayer?
    private var actionEndObserver: NSObjectProtocol?

    private var currentPrefix: String = ""

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false

        idleLayer.backgroundColor = UIColor.clear.cgColor
        idleLayer.videoGravity = .resizeAspect
        layer.addSublayer(idleLayer)

        actionLayer.backgroundColor = UIColor.clear.cgColor
        actionLayer.videoGravity = .resizeAspect
        actionLayer.opacity = 0.0
        layer.addSublayer(actionLayer)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        idleLayer.frame = bounds
        actionLayer.frame = bounds
        CATransaction.commit()
    }

    static func videoURL(prefix: String, action: String) -> URL? {
        let name = "\(prefix)_\(action)"
        return Bundle.main.url(forResource: name, withExtension: "mov")
            ?? Bundle.main.url(forResource: name, withExtension: "mov", subdirectory: "Videos")
    }

    static func hasIdleVideo(for prefix: String) -> Bool {
        videoURL(prefix: prefix, action: "idle") != nil
    }

    func loadCharacter(prefix: String) {
        guard currentPrefix != prefix else { return }
        currentPrefix = prefix
        cleanup()

        guard let idleURL = Self.videoURL(prefix: prefix, action: "idle") else { return }
        let item = AVPlayerItem(url: idleURL)
        let qPlayer = AVQueuePlayer(playerItem: item)
        qPlayer.isMuted = true
        qPlayer.actionAtItemEnd = .none
        let looper = AVPlayerLooper(player: qPlayer, templateItem: item)

        idlePlayer = qPlayer
        idleLooper = looper
        idleLayer.player = qPlayer
        qPlayer.play()
    }

    func triggerAction(_ actionName: String) {
        guard !currentPrefix.isEmpty,
              let url = Self.videoURL(prefix: currentPrefix, action: actionName) else { return }

        if let obs = actionEndObserver {
            NotificationCenter.default.removeObserver(obs)
            actionEndObserver = nil
        }

        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        actionPlayer = player
        actionLayer.player = player

        actionEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            self?.fadeBackToIdle()
        }

        CATransaction.begin()
        CATransaction.setAnimationDuration(0.12)
        actionLayer.opacity = 1.0
        CATransaction.commit()
        player.play()
    }

    private func fadeBackToIdle() {
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.18)
        actionLayer.opacity = 0.0
        CATransaction.commit()
        actionPlayer?.pause()
    }

    private func cleanup() {
        if let obs = actionEndObserver {
            NotificationCenter.default.removeObserver(obs)
            actionEndObserver = nil
        }
        idlePlayer?.pause()
        actionPlayer?.pause()
        idleLooper = nil
        idlePlayer = nil
        actionPlayer = nil
        idleLayer.player = nil
        actionLayer.player = nil
        actionLayer.opacity = 0.0
    }

    deinit { cleanup() }
}

struct AlphaVideoCompanionView: UIViewRepresentable {
    let characterPrefix: String
    let animCommand: CompanionAnimCommand

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> AlphaCompanionPlayerView {
        let view = AlphaCompanionPlayerView()
        view.loadCharacter(prefix: characterPrefix)
        return view
    }

    func updateUIView(_ uiView: AlphaCompanionPlayerView, context: Context) {
        uiView.loadCharacter(prefix: characterPrefix)
        if context.coordinator.lastCommand != animCommand {
            context.coordinator.lastCommand = animCommand
            switch animCommand {
            case .idle: break
            case .poke: uiView.triggerAction("poke")
            case .celebrate, .feed: uiView.triggerAction("celebrate")
            }
        }
    }

    final class Coordinator {
        var lastCommand: CompanionAnimCommand = .idle
    }
}
