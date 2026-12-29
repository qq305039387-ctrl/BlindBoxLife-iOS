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

    private var boxAssetName: String {
        switch category {
        case .eat, .doTask, .pet: return "art_box_cinnabar"
        case .play, .learn: return "art_box_obsidian"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            // 顶部批次与保底标签（完整显示，绝不裁切）
            HStack(spacing: 6) {
                Text("卷0\(boxNumber) · \(category.shortTitle)")
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(red: 0.12, green: 0.12, blue: 0.14))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())

                Text(pullsUntilSSR == 1 ? "本次必出SSR" : "\(pullsUntilSSR)抽保底SSR")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color(red: 1.0, green: 0.353, blue: 0.212))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())

                if isGoldenBonus {
                    Text("吉时2X")
                        .font(.system(size: 10, weight: .black))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(red: 0.96, green: 0.62, blue: 0.04))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }
            .padding(.top, 4)

            // 高清实拍质感盲盒 PNG 主体 + 影棚柔光投影
            ZStack {
                Ellipse()
                    .fill(Color.black.opacity(0.14))
                    .frame(width: 156, height: 22)
                    .blur(radius: 10)
                    .offset(y: 88)

                Image(boxAssetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 204, height: 204)
                    .shadow(color: .black.opacity(0.18), radius: 12, y: 8)
                    .scaleEffect(isLidOpen ? 1.10 : 1.0)
                    .opacity(isLidOpen ? 0.0 : 1.0)

                if tearProgress > 0.02 && !isLidOpen {
                    Rectangle()
                        .fill(Color(red: 1.0, green: 0.353, blue: 0.212).opacity(0.85))
                        .frame(width: 124 * tearProgress, height: 5)
                        .clipShape(Capsule())
                        .offset(y: -62)
                }
            }
            .frame(height: 210)

            // 底部手感/透视线索胶囊（完整留白）
            if let clue = clueText {
                Text("透视：\(clue)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color(red: 1.0, green: 0.353, blue: 0.212))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color(red: 1.0, green: 0.353, blue: 0.212).opacity(0.10))
                    .clipShape(Capsule())
                    .padding(.horizontal, 12)
            } else {
                Text(weightHint)
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.black.opacity(0.06))
                    .foregroundStyle(Color(red: 0.28, green: 0.28, blue: 0.30))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 6)
        .rotationEffect(.degrees(shakeAngle))
        .rotation3DEffect(.degrees(shakeAngle * 0.6), axis: (x: 0, y: 1, z: 0))
    }
}
