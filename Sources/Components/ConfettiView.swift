import SwiftUI

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var color: Color
    var size: CGFloat
    var rotation: Double
}

struct ConfettiBurstView: View {
    let trigger: Bool
    @State private var particles: [ConfettiParticle] = []
    @State private var animate = false
    private let colors: [Color] = [.yellow, .orange, .pink, .cyan, .purple, .mint, .white]

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                RoundedRectangle(cornerRadius: 2)
                    .fill(p.color)
                    .frame(width: p.size, height: p.size * 0.6)
                    .rotationEffect(.degrees(animate ? p.rotation + 360 : p.rotation))
                    .offset(x: animate ? p.x : 0, y: animate ? p.y : 0)
                    .opacity(animate ? 0 : 1)
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { newValue in
            if newValue { fire() }
        }
    }

    private func fire() {
        particles = (0..<42).map { _ in
            let angle = Double.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 80...230)
            return ConfettiParticle(
                x: cos(angle) * distance,
                y: sin(angle) * distance - 40,
                color: colors.randomElement()!,
                size: CGFloat.random(in: 6...12),
                rotation: Double.random(in: 0...360)
            )
        }
        animate = false
        withAnimation(.easeOut(duration: 1.15)) { animate = true }
    }
}
