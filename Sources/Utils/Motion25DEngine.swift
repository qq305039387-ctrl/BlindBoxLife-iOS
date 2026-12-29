import SwiftUI
import CoreMotion

/// 2.5D 陀螺仪裸眼景深引擎（低通滤波平滑输出，真机丝滑无抖动）
final class Motion25DEngine: ObservableObject {
    static let shared = Motion25DEngine()

    @Published var tiltX: Double = 0.0   // 左右倾斜 (-1.0 ... 1.0)
    @Published var tiltY: Double = 0.0   // 前后倾斜 (-1.0 ... 1.0)

    private let manager = CMMotionManager()
    private var isStarted = false

    private init() {
        start()
    }

    func start() {
        guard !isStarted, manager.isDeviceMotionAvailable else { return }
        isStarted = true
        manager.deviceMotionUpdateInterval = 1.0 / 45.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let self = self, let attitude = data?.attitude else { return }
            let rawX = max(-1.0, min(1.0, attitude.roll / 0.55))
            let rawY = max(-1.0, min(1.0, (attitude.pitch - 0.55) / 0.55))
            // 低通滤波防抖
            self.tiltX = self.tiltX * 0.82 + rawX * 0.18
            self.tiltY = self.tiltY * 0.82 + rawY * 0.18
        }
    }
}

/// 2.5D 裸眼立体悬浮修饰器
struct Parallax25DModifier: ViewModifier {
    @ObservedObject private var motion = Motion25DEngine.shared
    let depth: CGFloat
    let maxDegrees: Double

    func body(content: Content) -> some View {
        content
            .offset(x: CGFloat(motion.tiltX) * depth, y: CGFloat(motion.tiltY) * depth * 0.7)
            .rotation3DEffect(
                .degrees(motion.tiltX * maxDegrees),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.55
            )
            .rotation3DEffect(
                .degrees(-motion.tiltY * maxDegrees * 0.75),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.55
            )
    }
}

extension View {
    func parallax25D(depth: CGFloat = 10, maxDegrees: Double = 8) -> some View {
        modifier(Parallax25DModifier(depth: depth, maxDegrees: maxDegrees))
    }
}
