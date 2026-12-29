import SwiftUI
import UIKit

struct CoopBlameReportView: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss

    let session: CoopChallengeSession
    @State private var cachedImage: UIImage?
    @State private var savedToast = ""

    private var theme: AppThemeMode { store.themeMode }
    private let lunar = LunarAlmanacInfo.today()

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        blameScrollPoster
                            .padding(.horizontal, 18)
                            .padding(.top, 10)

                        // 配文预览
                        VStack(alignment: .leading, spacing: 6) {
                            Label("微信群 / 朋友圈甩锅配文（发微信自动复制）", systemImage: "text.quote")
                                .font(.caption2.bold())
                                .foregroundStyle(theme.secondaryText)
                            Text(session.roastCaption)
                                .font(.caption)
                                .foregroundStyle(theme.primaryText)
                                .lineSpacing(3)
                        }
                        .padding(14)
                        .ornateCard(theme: theme)
                        .padding(.horizontal, 18)

                        // 三通道直发
                        HStack(spacing: 10) {
                            Button { saveReportToPhotos() } label: {
                                Label("存相册", systemImage: "square.and.arrow.down")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(theme.surfaceColor).foregroundStyle(theme.primaryText)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(theme.matteGold.opacity(0.6), lineWidth: 1))
                            }

                            Button {
                                saveReportToPhotos()
                                let ok = SocialBridge.openWeChat(copyText: session.roastCaption)
                                savedToast = ok ? "甩锅战报已存相册并复制配文，正在前往微信！" : "战报与配文已备好，请打开微信艾特 TA！"
                            } label: {
                                Label("发微信艾特TA", systemImage: "message.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(Color(red: 0.14, green: 0.62, blue: 0.34)).foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }

                            Button {
                                saveReportToPhotos()
                                let ok = SocialBridge.openDouyin(copyCaption: session.roastCaption)
                                savedToast = ok ? "已存战报并复制话题，正在前往抖音！" : "已存相册并复制文案，请打开抖音发布！"
                            } label: {
                                Label("发抖音", systemImage: "play.rectangle.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity).padding(.vertical, 13)
                                    .background(Color.black).foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 18)

                        if !savedToast.isEmpty {
                            Text(savedToast).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                        }
                    }
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("双人闯关甩锅战报")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .onAppear { renderPoster() }
        }
    }

    // MARK: - 新中式宣纸鎏金《双人闯关甩锅战报》海报本体
    private var blameScrollPoster: some View {
        let imperialRed = Color(red: 0.64, green: 0.15, blue: 0.13)
        let gold = Color(red: 0.89, green: 0.76, blue: 0.44)
        let xuanBg = Color(red: 0.968, green: 0.946, blue: 0.904)
        let inkDark = Color(red: 0.14, green: 0.12, blue: 0.11)

        return VStack(spacing: 0) {
            // 顶部朱砂鎏金大牌匾
            VStack(spacing: 4) {
                HStack {
                    Text("盲盒契约 · 同频卷宗")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .foregroundStyle(gold.opacity(0.9))
                    Spacer()
                    Text("口令 \(session.code)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(gold)
                }

                Text("双人闯关甩锅战报")
                    .font(.system(size: 24, weight: .black, design: .serif))
                    .foregroundStyle(Color(red: 0.99, green: 0.95, blue: 0.85))
                    .padding(.top, 2)

                Text("《\(session.theme.rawValue)》 · 进度 \(session.currentStage)/7 关")
                    .font(.system(size: 11, weight: .semibold, design: .serif))
                    .foregroundStyle(gold)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(imperialRed)

            // 宣纸主体战报区
            VStack(spacing: 14) {
                // 7关进度朱砂节点
                HStack(spacing: 6) {
                    ForEach(1...7, id: \.self) { idx in
                        VStack(spacing: 3) {
                            Circle()
                                .fill(idx <= session.currentStage ? imperialRed : gold.opacity(0.28))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Text("\(idx)")
                                        .font(.system(size: 10, weight: .black, design: .serif))
                                        .foregroundStyle(idx <= session.currentStage ? gold : inkDark.opacity(0.5))
                                )
                            Text(idx == 7 ? "Boss" : "第\(idx)关")
                                .font(.system(size: 8))
                                .foregroundStyle(inkDark.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 6)
                .background(Color.white.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(gold.opacity(0.45), lineWidth: 0.8))

                // 双人 VS 战绩卡
                HStack(spacing: 10) {
                    playerStatColumn(
                        name: store.userNickname,
                        badge: session.myRoleBadge,
                        clears: session.myClears,
                        flakes: session.myFlakes,
                        isBlamed: session.myFlakes > session.partnerFlakes,
                        red: imperialRed,
                        gold: gold,
                        ink: inkDark
                    )

                    Text("VS")
                        .font(.system(size: 16, weight: .black, design: .serif))
                        .foregroundStyle(imperialRed)

                    playerStatColumn(
                        name: session.partnerName,
                        badge: session.partnerRoleBadge,
                        clears: session.partnerClears,
                        flakes: session.partnerFlakes,
                        isBlamed: session.partnerFlakes > session.myFlakes,
                        red: imperialRed,
                        gold: gold,
                        ink: inkDark
                    )
                }

                // 互坑数据条
                HStack {
                    Label("连坐受罚 \(session.jointPenaltyCount)次", systemImage: "exclamationmark.triangle.fill")
                    Spacer()
                    Label("暗算 \(session.sabotageCount)次", systemImage: "flame.fill")
                    Spacer()
                    Label("护驾 \(session.shieldUsedCount)次", systemImage: "shield.fill")
                }
                .font(.system(size: 10, weight: .bold, design: .serif))
                .foregroundStyle(inkDark.opacity(0.75))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(gold.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                // 江湖甩锅最终判词 + 朱红方章
                HStack(alignment: .center, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("【江湖甩锅判词】")
                            .font(.system(size: 10, weight: .black, design: .serif))
                            .foregroundStyle(imperialRed)
                        Text(session.blameHeadline)
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .foregroundStyle(inkDark)
                            .lineSpacing(3)
                    }
                    Spacer()
                    VStack(spacing: 1) {
                        HStack(spacing: 2) { Text("绝"); Text("不") }
                        HStack(spacing: 2) { Text("背"); Text("锅") }
                    }
                    .font(.system(size: 9.5, weight: .black, design: .serif))
                    .foregroundStyle(Color(red: 0.99, green: 0.96, blue: 0.90))
                    .padding(5)
                    .background(imperialRed)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                    .rotationEffect(.degrees(-8))
                }
                .padding(12)
                .background(Color.white.opacity(0.68))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(imperialRed.opacity(0.35), lineWidth: 1))
            }
            .padding(16)
            .background(xuanBg)

            // 底部落款
            HStack {
                Text("\(lunar.lunarYearGanZhi) \(lunar.lunarMonthDay)")
                Spacer()
                Text("盲盒契约 · 绝不反悔")
            }
            .font(.system(size: 9.5, weight: .bold, design: .serif))
            .foregroundStyle(gold)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(imperialRed)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(imperialRed, lineWidth: 5))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.75), lineWidth: 1.2).padding(3))
        .shadow(color: .black.opacity(0.22), radius: 14, y: 8)
    }

    private func playerStatColumn(name: String, badge: String, clears: Int, flakes: Int, isBlamed: Bool, red: Color, gold: Color, ink: Color) -> some View {
        VStack(spacing: 6) {
            Text(name)
                .font(.system(size: 14, weight: .black, design: .serif))
                .foregroundStyle(ink)
                .lineLimit(1)

            Text(badge)
                .font(.system(size: 9.5, weight: .bold, design: .serif))
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(isBlamed ? red : Color(red: 0.22, green: 0.48, blue: 0.43))
                .foregroundStyle(.white)
                .clipShape(Capsule())

            Text("过关 \(clears) · 放鸽 \(flakes)")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundStyle(ink.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(Color.white.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(isBlamed ? red.opacity(0.6) : gold.opacity(0.45), lineWidth: 1))
    }

    @MainActor
    private func renderPoster() {
        let renderer = ImageRenderer(content: blameScrollPoster.frame(width: 360).padding(14).background(theme.bgColor))
        renderer.scale = 3.0
        cachedImage = renderer.uiImage
    }

    @MainActor
    private func saveReportToPhotos() {
        if cachedImage == nil { renderPoster() }
        guard let img = cachedImage else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
        Haptics.success()
        savedToast = "双人甩锅战报已保存到相册！"
    }
}
