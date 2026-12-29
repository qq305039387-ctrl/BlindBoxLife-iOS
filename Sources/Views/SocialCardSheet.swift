import SwiftUI
import UIKit

struct SocialCardSheet: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedTab: Int

    @State private var mainMode = 0 // 0: 发卡给微信好友, 1: 拆好友发来的口令
    @State private var cardKind: SocialCardKind = .sabotage
    @State private var title = ""
    @State private var detail = ""
    @State private var penalty = "请暗算你的好友喝一杯奶茶"
    @State private var generatedCode = ""

    @State private var pastedCode = ""
    @State private var feedbackMsg = ""
    @State private var isError = false

    private var theme: AppThemeMode { store.themeMode }

    var body: some View {
        NavigationStack {
            ZStack {
                NewChinesePaperBackground(theme: theme)

                VStack(spacing: 12) {
                    Picker("模式", selection: $mainMode) {
                        Text("发卡坑/救好友").tag(0)
                        Text("拆微信暗算/护驾口令").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    if mainMode == 0 {
                        sendCardView
                    } else {
                        redeemCardView
                    }
                }
            }
            .navigationTitle("微信暗算卡 / 护驾卡")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("关闭") { dismiss() } } }
        }
    }

    private var sendCardView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                // 卡牌类型切换
                HStack(spacing: 10) {
                    cardTypeButton(
                        kind: .sabotage,
                        subtitle: "强行篡改好友下一关任务",
                        icon: "flame.fill",
                        color: theme.cinnabar
                    )
                    cardTypeButton(
                        kind: .shield,
                        subtitle: "送 TA 一张免死金牌救命",
                        icon: "shield.lefthalf.filled",
                        color: theme.celadon
                    )
                }
                .padding(.horizontal, 18)

                // 一键套用爆梗模板
                VStack(alignment: .leading, spacing: 8) {
                    Text(cardKind == .sabotage ? "一键套用「暗算」整蛊模板" : "一键套用「护驾」救命模板")
                        .font(.caption.bold())
                        .foregroundStyle(theme.secondaryText)
                        .padding(.horizontal, 18)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            let list = cardKind == .sabotage ? SocialCardPresets.sabotagePresets : SocialCardPresets.shieldPresets
                            ForEach(list) { preset in
                                Button {
                                    title = preset.title
                                    detail = preset.detail
                                    penalty = preset.penalty
                                    Haptics.selection()
                                } label: {
                                    Text(preset.tag)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 12).padding(.vertical, 7)
                                        .background(cardKind == .sabotage ? theme.cinnabar.opacity(0.14) : theme.celadon.opacity(0.16))
                                        .foregroundStyle(cardKind == .sabotage ? theme.cinnabar : theme.celadon)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke((cardKind == .sabotage ? theme.cinnabar : theme.celadon).opacity(0.35), lineWidth: 1))
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }

                // 自定义编辑区
                VStack(spacing: 10) {
                    TextField(cardKind == .sabotage ? "暗算任务标题（点上方可一键套用）" : "护驾金牌标题", text: $title)
                        .font(.subheadline)
                        .padding(12)
                        .background(theme.bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    TextField(cardKind == .sabotage ? "具体整蛊指令" : "给好友的护驾留言", text: $detail)
                        .font(.subheadline)
                        .padding(12)
                        .background(theme.bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    if cardKind == .sabotage {
                        TextField("若 TA 认怂的惩罚", text: $penalty)
                            .font(.subheadline)
                            .padding(12)
                            .background(theme.bgColor)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    JadeWeChatButton(title: cardKind == .sabotage ? "生成暗算口令 · 发微信坑 TA" : "生成护驾口令 · 发微信救 TA") {
                        generateAndSend()
                    }
                }
                .padding(16)
                .ornateCard(theme: theme)
                .padding(.horizontal, 18)

                if !generatedCode.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("已复制完整微信话术并尝试拉起微信！")
                            .font(.caption.bold())
                            .foregroundStyle(theme.cinnabar)
                        Text(generatedCode)
                            .font(.caption2.monospaced())
                            .foregroundStyle(theme.secondaryText)
                            .lineLimit(3)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .ornateCard(theme: theme)
                    .padding(.horizontal, 18)
                }
            }
            .padding(.bottom, 24)
        }
    }

    private func cardTypeButton(kind: SocialCardKind, subtitle: String, icon: String, color: Color) -> some View {
        let selected = cardKind == kind
        return Button {
            cardKind = kind
            title = ""
            detail = ""
            generatedCode = ""
            Haptics.selection()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: icon)
                    Text(kind.rawValue).font(.system(size: 16, weight: .black, design: .serif))
                }
                .foregroundStyle(selected ? .white : color)

                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(selected ? .white.opacity(0.88) : theme.secondaryText)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(selected ? color : theme.surfaceColor)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? theme.matteGold : theme.matteGold.opacity(0.35), lineWidth: 1.2))
        }
        .buttonStyle(.plain)
    }

    private var redeemCardView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("粘贴微信好友发来的整段消息或口令")
                            .font(.caption.bold())
                            .foregroundStyle(theme.primaryText)
                        Spacer()
                        Button("读取剪贴板") {
                            if let clip = UIPasteboard.general.string {
                                pastedCode = clip
                                Haptics.light()
                            }
                        }
                        .font(.caption.bold())
                        .foregroundStyle(theme.cinnabar)
                    }

                    TextEditor(text: $pastedCode)
                        .frame(height: 120)
                        .font(.caption.monospaced())
                        .padding(6)
                        .background(theme.bgColor)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(theme.matteGold.opacity(0.4), lineWidth: 1))

                    Button {
                        activatePastedCode()
                    } label: {
                        Text("立即拆封生效")
                            .font(.system(size: 15, weight: .bold, design: .serif))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(theme.cinnabar)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.matteGold, lineWidth: 1.2))
                    }
                }
                .padding(16)
                .ornateCard(theme: theme)
                .padding(.horizontal, 18)

                if !feedbackMsg.isEmpty {
                    Text(feedbackMsg)
                        .font(.caption.bold())
                        .foregroundStyle(isError ? theme.cinnabar : theme.celadon)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                // 当前持有的护驾免死金牌提示
                HStack(spacing: 12) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.title2)
                        .foregroundStyle(theme.matteGold)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("当前持有护驾免死金牌：\(store.shieldCardsCount) 张")
                            .font(.subheadline.bold())
                            .foregroundStyle(theme.primaryText)
                        Text("可在首页契约执行时一键免罚代过（最近护驾：\(store.lastShieldSender)）")
                            .font(.caption2)
                            .foregroundStyle(theme.secondaryText)
                    }
                    Spacer()
                }
                .padding(14)
                .ornateCard(theme: theme)
                .padding(.horizontal, 18)
            }
        }
    }

    private func generateAndSend() {
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (cardKind == .sabotage ? SocialCardPresets.sabotagePresets[0].title : SocialCardPresets.shieldPresets[0].title)
            : title
        let finalDetail = detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? (cardKind == .sabotage ? SocialCardPresets.sabotagePresets[0].detail : SocialCardPresets.shieldPresets[0].detail)
            : detail
        let payload = SocialCardPayload(
            kind: cardKind,
            from: store.userNickname,
            title: finalTitle,
            detail: finalDetail,
            penalty: penalty
        )
        guard let token = SocialCardCodec.encode(payload) else { return }
        generatedCode = token

        let wechatMsg: String
        if cardKind == .sabotage {
            wechatMsg = "【盲盒契约 · 暗算卡来袭😈】我向你发动了暗算卡，强行改写了你的盲盒任务！复制整段消息打开 App →「同频」→「暗算/护驾卡」拆封接招：\(token)"
        } else {
            wechatMsg = "【盲盒契约 · 护驾免死金牌🛡️】兄弟/闺蜜来救你了！送你一张护驾免死金牌，复制整段消息打开 App →「同频」→「暗算/护驾卡」领取：\(token)"
        }
        _ = SocialBridge.openWeChat(copyText: wechatMsg)
        Haptics.success()
    }

    private func activatePastedCode() {
        guard let payload = SocialCardCodec.decode(from: pastedCode) else {
            isError = true
            feedbackMsg = "未识别到有效的 BBX-ATK: 或 BBX-SHD: 口令，请复制好友发来的完整消息！"
            Haptics.warning()
            return
        }
        isError = false
        if payload.kind == .sabotage {
            _ = store.applySabotageCard(payload)
            SoundEngine.shared.playStampThud()
            feedbackMsg = "中招了！已被【\(payload.from)】暗算，当前契约已强行篡改！"
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                dismiss()
                selectedTab = 0
            }
        } else {
            store.redeemShieldCard(payload)
            SoundEngine.shared.playBlessingBell()
            feedbackMsg = "领取成功！获得【\(payload.from)】赠送的护驾免死金牌 +1（现有 \(store.shieldCardsCount) 张）！"
            pastedCode = ""
        }
    }
}
