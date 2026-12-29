import SwiftUI

struct ToyBlindBoxView: View {
    let category: BoxCategory
    let boxNumber: Int
    let weightHint: String
    let tearProgress: CGFloat
    let shakeAngle: Double
    let isLidOpen: Bool
    let clueText: String?
    let pullsUntilSSR: Int
    let isGoldenBonus: Bool

    @State private var isSquished = false
    @State private var floatUp = false

    var body: some View {
        VStack(spacing: 6) {
            // 极简顶部轻标签（绝不裁切，留白高级）
            HStack(spacing: 6) {
                Text("NO.0\(boxNumber) · \(category.shortTitle)")
                    .font(.system(size: 10.5, weight: .bold, design: .rounded))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Color(red: 0.95, green: 0.95, blue: 0.94))
                    .foregroundStyle(Color(red: 0.24, green: 0.24, blue: 0.27))
                    .clipShape(Capsule())

                Text(pullsUntilSSR == 1 ? "本次必出特赏" : "\(pullsUntilSSR)抽保底特赏")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(Color(red: 1.0, green: 0.353, blue: 0.212).opacity(0.12))
                    .foregroundStyle(Color(red: 1.0, green: 0.353, blue: 0.212))
                    .clipShape(Capsule())
            }
            .padding(.top, 6)

            // 2.5D 狸花猫开盒盲盒主视觉（陀螺仪裸眼视差 + 呼吸漂浮 + 滑动蓄力 + Q弹捏捏）
            ZStack {
                // 底层柔软影棚投影（随浮动与挤压同步缩放）
                Ellipse()
                    .fill(Color.black.opacity(0.10))
                    .frame(width: isSquished ? 176 : 158, height: 22)
                    .blur(radius: 10)
                    .offset(y: 96)
                    .parallax25D(depth: -5, maxDegrees: 0)

                // 中层：2.5D 写实狸花猫招手盲盒主体
                Image("art_box_miao_25d")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 236, height: 236)
                    .shadow(color: .black.opacity(0.12), radius: 14, y: 10)
                    .scaleEffect(
                        x: (isSquished ? 1.07 : 1.0) + tearProgress * 0.06,
                        y: (isSquished ? 0.93 : 1.0) + tearProgress * 0.06,
                        anchor: .bottom
                    )
                    .scaleEffect(isLidOpen ? 1.14 : 1.0)
                    .opacity(isLidOpen ? 0.0 : 1.0)
                    .offset(y: floatUp ? -5 : 2)
                    .rotationEffect(.degrees(shakeAngle + Double(tearProgress) * (tearProgress > 0.05 ? 4.5 * sin(Double(tearProgress) * 28.0) : 0)))
                    .parallax25D(depth: 11, maxDegrees: 9)
                    .onTapGesture {
                        triggerJellyBounce()
                    }
            }
            .frame(height: 236)

            // 底部极简透视/线索提示
            if let clue = clueText {
                Text("🐾 \(clue)")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Color(red: 1.0, green: 0.353, blue: 0.212))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 14).padding(.vertical, 5)
                    .background(Color(red: 1.0, green: 0.353, blue: 0.212).opacity(0.09))
                    .clipShape(Capsule())
                    .padding(.horizontal, 14)
            } else {
                Text(weightHint)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(red: 0.44, green: 0.44, blue: 0.48))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                floatUp = true
            }
        }
    }

    private func triggerJellyBounce() {
        SoundEngine.shared.playCompanionInteract(isCat: true, isDog: false)
        withAnimation(.spring(response: 0.18, dampingFraction: 0.45)) {
            isSquished = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.50)) {
                isSquished = false
            }
        }
    }
}
