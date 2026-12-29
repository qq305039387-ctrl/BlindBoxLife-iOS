import SwiftUI

struct ProUnlockSheet: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss
    @State private var toastMsg = ""

    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // 顶部黑金/橘黑潮玩 PRO 会员卡
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("盲盒契约 PRO", systemImage: "crown.fill")
                                    .font(.system(size: 20, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(store.isProMember ? "已激活" : "限时买断")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(Color(red: 1.0, green: 0.353, blue: 0.212))
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }

                            Text("解锁全套 8 款写实手办 · 全部高定拍立得相纸 · 无限自建池 · 真人声优语音包槽位")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.78))
                                .lineSpacing(4)

                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("¥18")
                                    .font(.system(size: 32, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                                Text("一次买断 · 永久生效")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.65))
                            }
                            .padding(.top, 4)

                            Button {
                                store.activateProMember()
                                SoundEngine.shared.playWoodenStampCoins()
                                toastMsg = "恭喜！PRO 权益已激活，全部手办与皮肤已解锁！"
                            } label: {
                                Text(store.isProMember ? "PRO 尊享权益已生效" : "立即解锁 PRO 永久权益（体验激活）")
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(store.isProMember ? Color(red: 0.133, green: 0.773, blue: 0.369) : Color(red: 1.0, green: 0.353, blue: 0.212))
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                            .disabled(store.isProMember)
                        }
                        .padding(20)
                        .background(Color(red: 0.094, green: 0.094, blue: 0.106))
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        // 任务免费解锁进度清单
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("任务免费解锁进度")
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                    .foregroundStyle(theme.primaryText)
                                Spacer()
                                Text("当前 \(store.coins) 币")
                                    .font(.caption.bold().monospaced())
                                    .foregroundStyle(theme.cinnabar)
                            }

                            ForEach(CompanionCharacter.allCases.filter { $0 != .caishen && $0 != .wangcai && $0 != .mibao && $0 != .orangeCat }) { char in
                                let unlocked = store.isCharacterUnlocked(char)
                                HStack(spacing: 12) {
                                    Image(char.assetImageName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 44, height: 44)
                                        .background(theme.bgColor)
                                        .clipShape(Circle())

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(char.shortName)
                                            .font(.subheadline.bold())
                                            .foregroundStyle(theme.primaryText)
                                        Text(unlocked ? "已解锁 · 可在典藏展台展示" : store.characterUnlockRequirement(char))
                                            .font(.caption2)
                                            .foregroundStyle(theme.secondaryText)
                                    }

                                    Spacer()

                                    if unlocked {
                                        Text("已拥有")
                                            .font(.caption2.bold())
                                            .foregroundStyle(Color(red: 0.133, green: 0.773, blue: 0.369))
                                    } else {
                                        Button("币解锁") {
                                            if store.unlockCharacterWithCoins(char) {
                                                SoundEngine.shared.playWoodenStampCoins()
                                                toastMsg = "已用盲盒币解锁「\(char.shortName)」！"
                                            } else {
                                                Haptics.warning()
                                                toastMsg = "盲盒币不足，去完成契约赚币或升级 PRO！"
                                            }
                                        }
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(theme.primaryText)
                                        .foregroundStyle(theme.surfaceColor)
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .ornateCard(theme: theme)
                        .padding(.horizontal, 20)

                        if !toastMsg.isEmpty {
                            Text(toastMsg).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                        }
                    }
                    .padding(.bottom, 26)
                }
            }
            .navigationTitle("任务解锁与 PRO")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
        }
    }
}
