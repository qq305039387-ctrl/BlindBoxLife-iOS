import SwiftUI

struct CustomPoolSheet: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss

    @State private var category: BoxCategory = .eat
    @State private var title = ""
    @State private var detail = ""
    @State private var penalty = "请好友喝一杯奶茶"

    var body: some View {
        NavigationStack {
            Form {
                Section("添加我的专属盲盒") {
                    Picker("分类", selection: $category) {
                        ForEach(BoxCategory.allCases) { cat in
                            Text(cat.shortTitle).tag(cat)
                        }
                    }
                    .pickerStyle(.segmented)

                    TextField("盲盒标题（如：楼下老字号牛腩粉）", text: $title)
                    TextField("行动指令（可选）", text: $detail)
                    TextField("违约惩罚（可选）", text: $penalty)

                    Button("加入自建盲盒池") {
                        store.addCustomItem(category: category, title: title, detail: detail, penalty: penalty)
                        Haptics.success()
                        title = ""
                        detail = ""
                    }
                    .font(.headline)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section {
                    Toggle("优先只抽我的自建池", isOn: $store.useCustomPoolOnly)
                } footer: {
                    Text("关闭时，自建盲盒会自动与内置 88 款混装进 6 联端盒；开启后将优先抽取你的专属心愿池。")
                }

                Section("已添加的专属盲盒（\(store.customItems.count)）") {
                    if store.customItems.isEmpty {
                        Text("还没有自建盲盒，把公司楼下常纠结的店或周末心愿清单塞进来吧！")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(store.customItems) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(item.category.shortTitle)
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(item.category.accentColor.opacity(0.18))
                                            .foregroundStyle(item.category.accentColor)
                                            .clipShape(Capsule())
                                        Text(item.title).font(.subheadline.bold())
                                    }
                                    Text(item.detail).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer()
                                Button(role: .destructive) {
                                    store.deleteCustomItem(id: item.id)
                                } label: {
                                    Image(systemName: "trash").font(.caption)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("自建盲盒池")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
        }
    }
}
