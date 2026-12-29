import SwiftUI
import UIKit

struct PosterShareView: View {
    @EnvironmentObject var store: BlindBoxStore
    @Environment(\.dismiss) private var dismiss

    let record: ContractRecord
    @State private var activeSkin: ReceiptSkin = .xuanPaper
    @State private var isDouyinVertical = false
    @State private var captionIndex = 0
    @State private var selectedSeal: String = "大吉大利"
    private let sealOptions = ["大吉大利", "本宫甚悦", "逆子实录", "今日好乖", "招财进宝", "绝不反悔"]
    @State private var savedToast = ""
    @State private var cachedPosterImage: UIImage?

    private var theme: AppThemeMode { store.themeMode }
    private var captions: [String] { SocialCopyGenerator.captions(for: record) }
    private let lunar = LunarAlmanacInfo.today()

    private var dotDateString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy.MM.dd"
        return f.string(from: record.completedAt ?? Date())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    posterContent
                        .padding(.horizontal, 18)
                        .padding(.top, 10)

                    if record.status == .completed {
                        HStack(spacing: 8) {
                            ForEach(ReceiptSkin.allCases) { skin in
                                let unlocked = store.isSkinUnlocked(skin)
                                Button {
                                    if unlocked {
                                        activeSkin = skin
                                        Haptics.selection()
                                    } else {
                                        savedToast = "「\(skin.rawValue)」需在展柜皮肤工坊解锁"
                                    }
                                } label: {
                                    HStack(spacing: 3) {
                                        if !unlocked { Image(systemName: "lock.fill").font(.caption2) }
                                        Text(skin.rawValue)
                                    }
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 11).padding(.vertical, 6)
                                    .background(activeSkin == skin ? theme.primaryText : theme.surfaceColor)
                                    .foregroundStyle(activeSkin == skin ? theme.bgColor : theme.primaryText)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                                }
                            }

                            Button {
                                isDouyinVertical.toggle()
                                Haptics.selection()
                            } label: {
                                Text(isDouyinVertical ? "9:16抖音" : "拍立得画幅")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(isDouyinVertical ? theme.cinnabar : theme.surfaceColor)
                                    .foregroundStyle(isDouyinVertical ? .white : theme.primaryText)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                            }
                        }
                    }

                    if record.status == .completed {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 7) {
                                Text("朱砂印章：").font(.caption2.bold()).foregroundStyle(theme.secondaryText)
                                ForEach(sealOptions, id: \.self) { seal in
                                    Button {
                                        selectedSeal = seal
                                        Haptics.selection()
                                    } label: {
                                        Text(seal)
                                            .font(.system(size: 10.5, weight: .bold, design: .serif))
                                            .padding(.horizontal, 10).padding(.vertical, 5)
                                            .background(selectedSeal == seal ? theme.cinnabar : theme.surfaceColor)
                                            .foregroundStyle(selectedSeal == seal ? .white : theme.cinnabar)
                                            .clipShape(Capsule())
                                            .overlay(Capsule().stroke(theme.cinnabar.opacity(0.45), lineWidth: 1))
                                    }
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("微信朋友圈 / 抖音热门配文", systemImage: "text.quote")
                                .font(.caption2.bold()).foregroundStyle(theme.secondaryText)
                            Spacer()
                            Button("换一句") {
                                captionIndex = (captionIndex + 1) % captions.count
                                Haptics.light()
                            }
                            .font(.caption2.bold()).foregroundStyle(theme.cinnabar)
                        }
                        Text(captions[captionIndex]).font(.caption).foregroundStyle(theme.primaryText).lineSpacing(3)
                    }
                    .padding(14)
                    .background(theme.surfaceColor)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(theme.hairlineBorder, lineWidth: 1))
                    .padding(.horizontal, 18)

                    HStack(spacing: 10) {
                        Button { savePosterToPhotos() } label: {
                            Label("存相册", systemImage: "square.and.arrow.down")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity).padding(.vertical, 13)
                                .background(theme.surfaceColor).foregroundStyle(theme.primaryText)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(theme.hairlineBorder, lineWidth: 1))
                        }

                        Button {
                            savePosterToPhotos()
                            let ok = SocialBridge.openWeChat(copyText: captions[captionIndex])
                            savedToast = ok ? "海报已存相册、文案已复制，正在前往微信！" : "海报与文案已备好，请打开微信发布！"
                        } label: {
                            Label("发微信", systemImage: "message.fill")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity).padding(.vertical, 13)
                                .background(Color(red: 0.14, green: 0.62, blue: 0.34)).foregroundStyle(.white)
                                .clipShape(Capsule())
                        }

                        Button {
                            savePosterToPhotos()
                            let ok = SocialBridge.openDouyin(copyCaption: captions[captionIndex])
                            savedToast = ok ? "已存高清海报并复制话题，正在前往抖音！" : "已存相册并复制抖音文案，请打开抖音发布！"
                        } label: {
                            Label("发抖音", systemImage: "play.rectangle.fill")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity).padding(.vertical, 13)
                                .background(Color.black).foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 18)

                    if let uiImage = cachedPosterImage {
                        ShareLink(item: Image(uiImage: uiImage), preview: SharePreview("我的新中式拍立得海报", image: Image(uiImage: uiImage))) {
                            Text("调用系统更多分享渠道")
                                .font(.caption2.bold())
                                .foregroundStyle(theme.secondaryText)
                        }
                    }

                    if !savedToast.isEmpty {
                        Text(savedToast).font(.caption.bold()).foregroundStyle(theme.cinnabar)
                    }
                }
                .padding(.bottom, 30)
            }
            .background(theme.bgColor.ignoresSafeArea())
            .navigationTitle(record.status == .abandoned ? "中式鸽王通缉令" : "拍立得高级感出片")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .onAppear {
                activeSkin = store.selectedSkin
                selectedSeal = (record.item.category == .pet) ? "本宫甚悦" : "大吉大利"
                updateCachedPoster()
            }
            .onChange(of: activeSkin) { _ in updateCachedPoster() }
            .onChange(of: isDouyinVertical) { _ in updateCachedPoster() }
            .onChange(of: selectedSeal) { _ in updateCachedPoster() }
        }
    }

    @ViewBuilder
    private var posterContent: some View {
        if record.status == .abandoned { pigeonWantedPoster }
        else { galleryPolaroidPoster }
    }

    // MARK: - 1:1 高级感拍立得画廊海报（宣纸底色 + 祥瑞圆章 + 实体厚白边拍立得 + 鎏金相机分隔线 + 大吉大利印章）
    private var galleryPolaroidPoster: some View {
        let bg = activeSkin.paperBackground
        let fg = activeSkin.inkPrimary
        let sub = activeSkin.inkSecondary
        let sealRed = Color(red: 0.722, green: 0.196, blue: 0.153)
        let matteGold = Color(red: 0.76, green: 0.62, blue: 0.36)

        return ZStack {
            LinearGradient(
                colors: [bg, bg.opacity(0.94)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 16) {
                // 顶部：左上「祥瑞」圆章 + 居中大标题 + 右上细金折角
                ZStack(alignment: .top) {
                    HStack {
                        VStack(spacing: 0) {
                            Text("祥")
                            Text("瑞")
                        }
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .foregroundStyle(sealRed)
                        .frame(width: 24, height: 34)
                        .overlay(Capsule().stroke(sealRed.opacity(0.85), lineWidth: 1.2))

                        Spacer()

                        // 右上极简 L 型细金角标
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: 0))
                            p.addLine(to: CGPoint(x: 24, y: 0))
                            p.addLine(to: CGPoint(x: 24, y: 24))
                        }
                        .stroke(matteGold.opacity(0.55), lineWidth: 1)
                        .frame(width: 24, height: 24)
                    }

                    VStack(spacing: 4) {
                        Text("BLIND BOX LIFE · 日常定格")
                            .font(.system(size: 16, weight: .bold, design: .serif))
                            .tracking(0.8)
                            .foregroundStyle(fg)
                        Text("CAPTURE THE MOMENT")
                            .font(.system(size: 9, weight: .medium, design: .serif))
                            .tracking(2.2)
                            .foregroundStyle(sub)
                    }
                    .padding(.top, 12)
                }

                // 中央：实体厚白边拍立得相纸（强留白 + 真实纸张阴影）
                VStack(spacing: 0) {
                    ZStack(alignment: .bottomTrailing) {
                        if let photo = store.loadImage(filename: record.photoFilename) {
                            Image(uiImage: photo)
                                .resizable()
                                .scaledToFill()
                                .frame(height: isDouyinVertical ? 300 : 242)
                                .frame(maxWidth: .infinity)
                                .clipped()
                        } else {
                            Rectangle()
                                .fill(Color(red: 0.93, green: 0.90, blue: 0.85))
                                .frame(height: isDouyinVertical ? 260 : 210)
                                .overlay(
                                    Image(store.companion.character.assetImageName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 165)
                                )
                        }

                        if record.item.isHiddenSSR {
                            Text("SSR 欧皇")
                                .font(.system(size: 9, weight: .black))
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(sealRed.opacity(0.92))
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                                .padding(10)
                        }
                    }

                    // 拍立得宽白底落款区
                    VStack(spacing: 4) {
                        Text("\(dotDateString) · \(record.item.title) | 盲盒契约")
                            .font(.system(size: 12, weight: .semibold, design: .serif))
                            .foregroundStyle(Color(red: 0.14, green: 0.13, blue: 0.12))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text(record.lunarDateStamp ?? "\(lunar.lunarYearGanZhi) · \(lunar.lunarMonthDay)")
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundStyle(Color.black.opacity(0.45))
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 0.992, green: 0.986, blue: 0.972))
                }
                .padding(.top, 12)
                .padding(.horizontal, 12)
                .background(Color(red: 0.992, green: 0.986, blue: 0.972))
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .shadow(color: .black.opacity(0.16), radius: 14, y: 8)
                .padding(.horizontal, 10)

                // 底部品牌语 + 鎏金相机分隔线 + DATE STAMP + 大吉大利印章
                VStack(spacing: 10) {
                    Text("盲盒契约 | 拍立得瞬间 · 每一天都是惊喜")
                        .font(.system(size: 11, weight: .medium, design: .serif))
                        .foregroundStyle(matteGold)

                    HStack(spacing: 12) {
                        Rectangle().fill(matteGold.opacity(0.45)).frame(height: 0.8)
                        Image(systemName: "camera")
                            .font(.system(size: 14))
                            .foregroundStyle(matteGold)
                        Rectangle().fill(matteGold.opacity(0.45)).frame(height: 0.8)
                    }
                    .padding(.horizontal, 44)

                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("DATE STAMP · \(store.userNickname)")
                                .font(.system(size: 8.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(sub)
                            Text("STREAK \(store.streakCount) · \(record.serialNumber)")
                                .font(.system(size: 8, design: .monospaced))
                                .foregroundStyle(sub.opacity(0.75))
                        }

                        Spacer()

                        // 右下角 2×2 可选朱红阳文方章
                        let chars = Array(selectedSeal.map { String($0) })
                        VStack(spacing: 1) {
                            HStack(spacing: 2) { Text(chars.count > 0 ? chars[0] : "大"); Text(chars.count > 1 ? chars[1] : "吉") }
                            HStack(spacing: 2) { Text(chars.count > 2 ? chars[2] : "大"); Text(chars.count > 3 ? chars[3] : "利") }
                        }
                        .font(.system(size: 9.5, weight: .bold, design: .serif))
                        .foregroundStyle(sealRed)
                        .padding(4)
                        .overlay(RoundedRectangle(cornerRadius: 2).stroke(sealRed.opacity(0.85), lineWidth: 1.2))
                    }
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.18), radius: 14, y: 8)
    }

    private var pigeonWantedPoster: some View {
        let gold = Color(red: 0.90, green: 0.78, blue: 0.48)
        let cinnabar = Color(red: 0.722, green: 0.196, blue: 0.153)
        return VStack(spacing: 14) {
            Text("违约海捕文书 // 今日鸽王")
                .font(.system(size: 11, weight: .black, design: .serif))
                .frame(maxWidth: .infinity).padding(.vertical, 8)
                .background(cinnabar).foregroundStyle(.white)

            Text("今日鸽王通缉令")
                .font(.system(size: 28, weight: .black, design: .serif))
                .foregroundStyle(gold)

            HStack(spacing: 16) {
                ZStack {
                    Circle().stroke(gold.opacity(0.5), lineWidth: 1.5).frame(width: 66, height: 66)
                    Image(systemName: "bird.fill").font(.title2).foregroundStyle(.white)
                    Text("我鸽了").font(.caption2.bold()).foregroundStyle(.white).padding(.horizontal, 6).padding(.vertical, 2).background(cinnabar).offset(y: 24)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("代号：\(store.userNickname)").font(.headline)
                    Text("违约记录：第 \(max(1, store.abandonedCount)) 次").font(.caption).foregroundStyle(gold)
                    Text(record.lunarDateStamp ?? "").font(.caption2).foregroundStyle(.white.opacity(0.6))
                }
                .foregroundStyle(.white)
                Spacer()
            }
            .padding(.horizontal, 18)

            VStack(alignment: .leading, spacing: 6) {
                Text("逃避盲盒指令：").font(.caption2.bold()).foregroundStyle(gold)
                Text(record.item.title).font(.headline).foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(14).background(Color.white.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 10)).padding(.horizontal, 18)

            VStack(spacing: 6) {
                Text("—— 终极受罚令 ——").font(.caption2.bold())
                Text(record.wheelPenalty ?? record.item.penaltySuggestion).font(.subheadline.bold()).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity).padding(14).background(cinnabar).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 10)).padding(.horizontal, 18).padding(.bottom, 18)
        }
        .background(Color(red: 0.09, green: 0.09, blue: 0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.45), lineWidth: 1).padding(6))
    }

    @MainActor
    private func updateCachedPoster() {
        let renderer = ImageRenderer(content: posterContent.frame(width: 360).padding(16).background(theme.bgColor))
        renderer.scale = 3.0
        cachedPosterImage = renderer.uiImage
    }

    @MainActor
    private func savePosterToPhotos() {
        if cachedPosterImage == nil { updateCachedPoster() }
        guard let image = cachedPosterImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        Haptics.success()
        savedToast = "拍立得高清海报已保存到相册！"
    }
}
