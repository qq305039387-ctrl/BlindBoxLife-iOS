import SwiftUI
import UIKit

struct CustomGiftSheet: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedTab: Int

    @State private var mode = 0
    @State private var title = ""
    @State private var detail = ""
    @State private var penalty = "请我喝一杯奶茶"
    @State private var generatedCode = ""
    @State private var inputCode = ""
    @State private var errorMsg = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("模式", selection: $mode) {
                    Text("给朋友塞盲盒").tag(0)
                    Text("拆朋友的盲盒").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                if mode == 0 {
                    // 社交快捷模板库
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(BlindBoxData.giftTemplates) { tpl in
                                Button {
                                    title = tpl.title
                                    detail = tpl.detail
                                    penalty = tpl.penalty
                                    Haptics.selection()
                                } label: {
                                    Text(tpl.tag)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.pink.opacity(0.2))
                                        .foregroundStyle(.pink)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                    }

                    Form {
                        Section("自定义盲盒内容（或点上方一键套模板）") {
                            TextField("盲盒标题", text: $title)
                            TextField("具体指令", text: $detail)
                            TextField("违约惩罚", text: $penalty)
                        }
                        Section {
                            Button("生成神秘盲盒口令") {
                                guard !title.isEmpty else { return }
                                let payload = CustomGiftPayload(
                                    from: store.userNickname,
                                    title: title,
                                    detail: detail.isEmpty ? "拆开即签契约，必须立刻执行！" : detail,
                                    penalty: penalty,
                                    minutes: 120
                                )
                                if let code = BlindBoxStore.encodeCustomGift(payload) {
                                    generatedCode = code
                                    let msg = "【盲盒契约 · 神秘投喂】我给你塞了一个专属盲盒！复制这段口令打开 App 点礼盒图标即可拆开：\(code)"
                                    _ = SocialBridge.openWeChat(copyText: msg)
                                    Haptics.success()
                                }
                            }
                            .font(.headline)
                        }
                        if !generatedCode.isEmpty {
                            Section("已自动复制到剪贴板，快发给微信好友！") {
                                Text(generatedCode).font(.caption2.monospaced()).foregroundStyle(.secondary).lineLimit(3)
                            }
                        }
                    }
                } else {
                    Form {
                        Section("粘贴好友发来的 BBX: 神秘口令") {
                            TextEditor(text: $inputCode).frame(height: 100).font(.caption.monospaced())
                        }
                        if !errorMsg.isEmpty {
                            Text(errorMsg).font(.caption).foregroundStyle(.red)
                        }
                        Section {
                            Button("签下契约并拆开！") {
                                if let payload = BlindBoxStore.decodeCustomGift(inputCode) {
                                    let customItem = BlindBoxItem(
                                        id: "gift_\(UUID().uuidString.prefix(6))",
                                        category: .doTask,
                                        title: payload.title,
                                        detail: payload.detail,
                                        clue: "来自 \(payload.from) 的神秘投喂",
                                        quote: "来自好友 \(payload.from) 的专属盲盒契约！",
                                        rarity: .hiddenSSR,
                                        budget: .any,
                                        durationMinutes: payload.minutes,
                                        penaltySuggestion: payload.penalty,
                                        badgeSymbol: "gift.fill"
                                    )
                                    _ = store.createContract(item: customItem, isCoop: true, partnerName: payload.from, coopCode: "GIFT", isCustomGift: true, giftFrom: payload.from)
                                    SoundEngine.shared.playBoxOpen(isSSR: true)
                                    dismiss()
                                    selectedTab = 2
                                } else {
                                    errorMsg = "口令格式不对，请完整复制 BBX: 开头的神秘代码"
                                    Haptics.warning()
                                }
                            }
                            .font(.headline)
                        }
                    }
                }
            }
            .navigationTitle("好友盲盒投喂")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("关闭") { dismiss() } } }
        }
    }
}
