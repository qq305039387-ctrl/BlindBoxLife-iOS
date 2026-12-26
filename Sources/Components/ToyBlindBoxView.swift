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
        case .eat, .doTask: return "art_box_cinnabar"
        case .play, .learn: return "art_box_obsidian"
        }
    }

    var body: some View {
        ZStack {
            // 影棚底部柔和投影
            Ellipse()
                .fill(Color.black.opacity(0.32))
                .frame(width: 210, height: 28)
                .blur(radius: 14)
                .offset(y: 122)

            VStack(spacing: 0) {
                // 顶部批次与保底标签
                HStack(spacing: 8) {
                    Text("卷0\(boxNumber) · \(category.shortTitle)")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.62))
                        .foregroundStyle(Color(red: 0.94, green: 0.84, blue: 0.56))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color(red: 0.84, green: 0.68, blue: 0.36).opacity(0.5), lineWidth: 1))

                    Text(pullsUntilSSR == 1 ? "本次必出SSR" : "\(pullsUntilSSR)抽保底SSR")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(category.accentColor.opacity(0.9))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())

                    if isGoldenBonus {
                        Text("吉时2X")
                            .font(.system(size: 9, weight: .black))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(Color(red: 0.88, green: 0.72, blue: 0.34))
                            .foregroundStyle(.black)
                            .clipShape(Capsule())
                    }
                }
                .padding(.bottom, 4)

                // 高清实拍质感盲盒 PNG 主体
                ZStack {
                    Image(boxAssetName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 248, height: 248)
                        .shadow(color: .black.opacity(0.28), radius: 18, y: 12)
                        .scaleEffect(isLidOpen ? 1.12 : 1.0)
                        .opacity(isLidOpen ? 0.0 : 1.0)

                    // 实时撕拉金箔进度条叠层
                    if tearProgress > 0.02 && !isLidOpen {
                        Rectangle()
                            .fill(Color(red: 0.92, green: 0.78, blue: 0.42).opacity(0.75))
                            .frame(width: 140 * tearProgress, height: 6)
                            .clipShape(Capsule())
                            .offset(y: -76)
                    }
                }

                // 底部手感/透视线索胶囊
                if let clue = clueText {
                    Text("透视：\(clue)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color(red: 0.96, green: 0.86, blue: 0.56))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.72))
                        .clipShape(Capsule())
                        .padding(.horizontal, 16)
                } else {
                    Text(weightHint)
                        .font(.system(size: 10, weight: .semibold, design: .serif))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.45))
                        .foregroundStyle(Color(red: 0.95, green: 0.90, blue: 0.80))
                        .clipShape(Capsule())
                }
            }
            .rotationEffect(.degrees(shakeAngle))
            .rotation3DEffect(.degrees(shakeAngle * 0.7), axis: (x: 0, y: 1, z: 0))
        }
    }
}
