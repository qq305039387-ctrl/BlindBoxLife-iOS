import SwiftUI

struct CabinetView: View {
    @EnvironmentObject var store: BlindBoxStore
    @State private var subTab = 0 // 0: 88款图鉴, 1: 皮肤工坊, 2: 历史战绩
    @State private var dexCategory: BoxCategory = .eat
    @State private var selectedRecord: ContractRecord?
    @State private var showNameAlert = false
    @State private var tempName = ""
    @State private var skinToast = ""

    private var theme: AppThemeMode { store.themeMode }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // 玩家段位与 7 日连胜里程碑
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(store.userNickname).font(.title3.bold()).foregroundStyle(theme.primaryText)
                                Text("段位：\(store.playerRankTitle)").font(.caption.bold()).foregroundStyle(dexCategory.accentColor)
                            }
                            Spacer()
                            Button("改名") {
                                tempName = store.userNickname
                                showNameAlert = true
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(theme.bgColor)
                            .foregroundStyle(theme.primaryText)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        }

                        // 7 日契约连胜进度条
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("7日绝不反悔里程碑（当前连胜 \(store.streakCount)/7）")
                                    .font(.caption2.bold())
                                    .foregroundStyle(theme.secondaryText)
                                Spacer()
                                Text(store.streakCount >= 3 ? "已解锁黑金皮肤" : "3连胜解锁黑金皮肤")
                                    .font(.caption2.bold())
                                    .foregroundStyle(dexCategory.accentColor)
                            }
                            HStack(spacing: 6) {
                                ForEach(1...7, id: \.self) { day in
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(day <= store.streakCount ? dexCategory.accentColor : theme.hairlineBorder)
                                        .frame(height: 7)
                                }
                            }
                        }

                        HStack(spacing: 0) {
                            statItem(value: "\(store.unlockedItemIDs.count)/\(BlindBoxData.allItems.count)", label: "88款图鉴")
                            Divider().frame(height: 26)
                            statItem(value: store.completionRateText, label: "履约率")
                            Divider().frame(height: 26)
                            statItem(value: "\(store.coins)", label: "盲盒币")
                        }
                    }
                    .padding(18)
                    .background(theme.surfaceColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(theme.hairlineBorder, lineWidth: 1))
                    .padding(.horizontal)

                    Picker("视图", selection: $subTab) {
                        Text("88款图鉴").tag(0)
                        Text("皮肤工坊").tag(1)
                        Text("历史战绩").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    if subTab == 0 {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(BoxCategory.allCases) { cat in
                                    let catItems = BlindBoxData.allItems.filter { $0.category == cat }
                                    let unlockedCount = catItems.filter { store.unlockedItemIDs.contains($0.id) }.count
                                    Button {
                                        dexCategory = cat
                                        Haptics.selection()
                                    } label: {
                                        Text("\(cat.shortTitle) \(unlockedCount)/\(catItems.count)")
                                            .font(.caption.bold())
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(dexCategory == cat ? cat.accentColor : theme.surfaceColor)
                                            .foregroundStyle(dexCategory == cat ? .white : theme.primaryText)
                                            .clipShape(Capsule())
                                            .overlay(Capsule().stroke(dexCategory == cat ? Color.clear : theme.hairlineBorder, lineWidth: 1))
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }

                        let filtered = BlindBoxData.allItems.filter { $0.category == dexCategory }
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filtered) { item in
                                dexTile(item: item, unlocked: store.unlockedItemIDs.contains(item.id))
                            }
                        }
                        .padding(.horizontal)
                    } else if subTab == 1 {
                        // 皮肤工坊
                        VStack(spacing: 12) {
                            if !skinToast.isEmpty {
                                Text(skinToast).font(.caption.bold()).foregroundStyle(dexCategory.accentColor)
                            }
                            ForEach(ReceiptSkin.allCases) { skin in
                                skinWorkshopRow(skin)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        if store.records.isEmpty {
                            Text("还没有拆过盲盒，快去拆盒台试试手气吧")
                                .font(.caption)
                                .foregroundStyle(theme.secondaryText)
                                .padding(.top, 40)
                        } else {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(store.records) { record in
                                    historyTile(record)
                                        .onTapGesture {
                                            if record.status != .active { selectedRecord = record }
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(theme.bgColor.ignoresSafeArea())
            .navigationTitle("潮玩展柜")
            .sheet(item: $selectedRecord) { record in PosterShareView(record: record) }
            .alert("修改玩家昵称", isPresented: $showNameAlert) {
                TextField("输入昵称", text: $tempName)
                Button("取消", role: .cancel) {}
                Button("保存") { store.updateNickname(tempName) }
            }
        }
    }

    private func skinWorkshopRow(_ skin: ReceiptSkin) -> some View {
        let unlocked = store.isSkinUnlocked(skin)
        let isSelected = store.selectedSkin == skin

        return HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(skin.paperBackground)
                .frame(width: 52, height: 64)
                .overlay(
                    VStack(spacing: 4) {
                        Rectangle().fill(skin.inkPrimary).frame(width: 26, height: 2)
                        Rectangle().fill(skin.inkSecondary).frame(width: 20, height: 2)
                        Rectangle().fill(skin.inkPrimary.opacity(0.3)).frame(width: 26, height: 18)
                    }
                )
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(theme.hairlineBorder, lineWidth: 1))

            VStack(alignment: .leading, spacing: 4) {
                Text(skin.rawValue).font(.headline).foregroundStyle(theme.primaryText)
                Text(unlocked ? "已解锁 · 可用于《人生小票》打印" : skin.unlockRequirementText)
                    .font(.caption2)
                    .foregroundStyle(theme.secondaryText)
            }

            Spacer()

            Button {
                if unlocked {
                    store.selectedSkin = skin
                    Haptics.selection()
                    skinToast = "已将默认小票皮肤切换为「\(skin.rawValue)」"
                } else if store.unlockSkinWithCoins(skin) {
                    Haptics.success()
                    skinToast = "兑换成功！已启用「\(skin.rawValue)」"
                } else {
                    Haptics.warning()
                    skinToast = "盲盒币不足，去黄金时段打卡赚双倍币吧！"
                }
            } label: {
                Text(isSelected ? "使用中" : (unlocked ? "使用" : "\(skin.unlockCoinCost)币解锁"))
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(isSelected ? dexCategory.accentColor : theme.primaryText)
                    .foregroundStyle(isSelected ? .white : theme.bgColor)
                    .clipShape(Capsule())
            }
        }
        .padding(14)
        .background(theme.surfaceColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(isSelected ? dexCategory.accentColor : theme.hairlineBorder, lineWidth: 1))
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.headline.bold().monospaced()).foregroundStyle(theme.primaryText)
            Text(label).font(.caption2).foregroundStyle(theme.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }

    private func dexTile(item: BlindBoxItem, unlocked: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: unlocked ? item.badgeSymbol : "questionmark.circle")
                    .font(.title3)
                    .foregroundStyle(unlocked ? item.rarity.color : theme.secondaryText.opacity(0.4))
                Spacer()
                Text(item.rarity.rawValue)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(unlocked ? item.rarity.color.opacity(0.18) : theme.hairlineBorder)
                    .foregroundStyle(unlocked ? item.rarity.color : theme.secondaryText)
                    .clipShape(Capsule())
            }
            Text(unlocked ? item.title : "？？？神秘盲盒")
                .font(.subheadline.bold())
                .lineLimit(2)
                .foregroundStyle(unlocked ? theme.primaryText : theme.secondaryText)
            Spacer(minLength: 2)
            Text(unlocked ? "已点亮" : "待探索解锁")
                .font(.caption2)
                .foregroundStyle(unlocked ? .green : theme.secondaryText.opacity(0.6))
        }
        .padding(14)
        .frame(height: 118)
        .background(theme.surfaceColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(unlocked ? item.rarity.color.opacity(0.45) : theme.hairlineBorder, lineWidth: 1))
    }

    private func historyTile(_ record: ContractRecord) -> some View {
        let isAbandoned = record.status == .abandoned
        let isActive = record.status == .active
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: record.item.badgeSymbol).foregroundStyle(isAbandoned ? .gray : record.item.rarity.color)
                Spacer()
                Text(record.item.rarity.rawValue).font(.system(size: 9, weight: .black)).foregroundStyle(isAbandoned ? .gray : record.item.rarity.color)
            }
            Text(record.item.title).font(.subheadline.bold()).lineLimit(2).foregroundStyle(isAbandoned ? theme.secondaryText : theme.primaryText)
            Spacer(minLength: 2)
            Text(isActive ? "执行中" : (isAbandoned ? "我鸽了 · 点看通缉令" : "已核销 · 点看小票"))
                .font(.caption2.bold())
                .foregroundStyle(isActive ? .blue : (isAbandoned ? .red : .green))
        }
        .padding(14)
        .frame(height: 118)
        .background(theme.surfaceColor)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(theme.hairlineBorder, lineWidth: 1))
    }
}
