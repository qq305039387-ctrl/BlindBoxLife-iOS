import SwiftUI

struct ActiveContractView: View {
    @EnvironmentObject var store: BlindBoxStore
    @Binding var selectedTab: Int

    @State private var showPolaroidCamera = false
    @State private var showPenaltyArenaSheet = false
    @State private var finishedRecordForPoster: ContractRecord?
    @State private var now = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.bgColor.ignoresSafeArea()

                if let record = store.activeContract {
                    let isOverdue = now >= record.deadline
                    ScrollView {
                        VStack(spacing: 20) {
                            VStack(spacing: 6) {
                                Text(isOverdue ? "契约已超时 · 违约警告" : (record.isCustomGift ? "好友投喂盲盒 · 来自 \(record.giftFrom ?? "神秘人")" : (record.isCoop ? "双人同频契约 · 口令 \(record.coopCode ?? "")" : "契约执行倒计时")))
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12).padding(.vertical, 5)
                                    .background(isOverdue ? theme.cinnabar.opacity(0.18) : record.item.category.accentColor.opacity(0.16))
                                    .foregroundStyle(isOverdue ? theme.cinnabar : record.item.category.accentColor)
                                    .clipShape(Capsule())

                                Text(remainingTimeString(until: record.deadline))
                                    .font(.system(size: 42, weight: .black, design: .monospaced))
                                    .foregroundStyle(isOverdue ? theme.cinnabar : theme.primaryText)
                                    .padding(.top, 4)

                                Text(isOverdue ? "已超时，请进入惩罚游乐场接受审判！" : "拍立得核销奖励 +\(record.item.rarity.coinReward * (record.goldenSlotBonus ? 2 : 1)) 盲盒币")
                                    .font(.caption2.bold())
                                    .foregroundStyle(isOverdue ? theme.cinnabar : theme.matteGold)
                            }
                            .padding(.top, 14)

                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    Text(record.item.rarity.label).font(.caption.bold()).foregroundStyle(record.item.rarity.color)
                                    Spacer()
                                    Text(record.lunarDateStamp ?? record.serialNumber).font(.caption2.monospaced()).foregroundStyle(theme.secondaryText)
                                }

                                Text(record.item.title).font(.title2.bold()).foregroundStyle(theme.primaryText)
                                Text(record.item.detail).font(.subheadline).foregroundStyle(theme.secondaryText).lineSpacing(4)

                                if let partner = record.partnerName {
                                    HStack {
                                        Image(systemName: "person.2.fill")
                                        Text("同频监督人：\(partner)")
                                    }
                                    .font(.caption.bold())
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(theme.bgColor)
                                    .foregroundStyle(theme.primaryText)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }

                                Divider().overlay(theme.hairlineBorder)

                                Label("违约惩罚：\(record.item.penaltySuggestion)", systemImage: "exclamationmark.triangle.fill")
                                    .font(.caption)
                                    .foregroundStyle(theme.cinnabar)
                            }
                            .padding(22)
                            .background(theme.surfaceColor)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .overlay(RoundedRectangle(cornerRadius: 18).stroke(theme.hairlineBorder, lineWidth: 1))
                            .padding(.horizontal)

                            VStack(spacing: 12) {
                                if !isOverdue {
                                    Button {
                                        Haptics.medium()
                                        showPolaroidCamera = true
                                    } label: {
                                        Label("打开后置拍立得 · 实拍显影核销", systemImage: "camera.aperture")
                                            .font(.headline.bold())
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 16)
                                            .background(theme.primaryText)
                                            .foregroundStyle(theme.bgColor)
                                            .clipShape(Capsule())
                                    }
                                }

                                Button {
                                    Haptics.warning()
                                    showPenaltyArenaSheet = true
                                } label: {
                                    Label(isOverdue ? "超时认罚 · 启动惩罚审判" : "我认怂了 · 进入四重惩罚审判", systemImage: "dial.high.fill")
                                        .font(isOverdue ? .headline.bold() : .caption.bold())
                                        .frame(maxWidth: isOverdue ? .infinity : nil)
                                        .padding(.vertical, isOverdue ? 16 : 8)
                                        .background(isOverdue ? theme.cinnabar : Color.clear)
                                        .foregroundStyle(isOverdue ? .white : theme.cinnabar)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.bottom, 30)
                    }
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "shippingbox").font(.system(size: 52)).foregroundStyle(theme.secondaryText.opacity(0.5))
                        Text("当前没有执行中的契约").font(.headline).foregroundStyle(theme.primaryText)
                        Text("6 联端盒货架已备妥，快去挑一个盲盒吧").font(.caption).foregroundStyle(theme.secondaryText)
                        Button("去挑盲盒") { selectedTab = 0 }
                            .font(.subheadline.bold())
                            .padding(.horizontal, 26).padding(.vertical, 12)
                            .background(theme.primaryText).foregroundStyle(theme.bgColor)
                            .clipShape(Capsule())
                    }
                }
            }
            .navigationTitle("契约执行")
            .navigationBarTitleDisplayMode(.inline)
            .onReceive(timer) { input in now = input }
            .fullScreenCover(isPresented: $showPolaroidCamera) {
                if let record = store.activeContract {
                    PolaroidCameraView(taskTitle: record.item.title) { img in
                        SoundEngine.shared.playBoxOpen(isSSR: true)
                        finishedRecordForPoster = store.completeActiveContract(with: img)
                    }
                }
            }
            .sheet(isPresented: $showPenaltyArenaSheet) {
                PenaltyArenaView { selectedPenalty in
                    showPenaltyArenaSheet = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        finishedRecordForPoster = store.abandonActiveContract(wheelPenalty: selectedPenalty)
                    }
                }
            }
            .sheet(item: $finishedRecordForPoster) { record in
                PosterShareView(record: record)
            }
        }
    }

    private func remainingTimeString(until deadline: Date) -> String {
        let diff = max(0, Int(deadline.timeIntervalSince(now)))
        return String(format: "%02d:%02d:%02d", diff / 3600, (diff % 3600) / 60, diff % 60)
    }
}
