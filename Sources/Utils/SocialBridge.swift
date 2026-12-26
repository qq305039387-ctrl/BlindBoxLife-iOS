import UIKit

enum SocialBridge {
    static func openWeChat(copyText: String? = nil) -> Bool {
        if let text = copyText, !text.isEmpty {
            UIPasteboard.general.string = text
        }
        if let url = URL(string: "weixin://"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            return true
        }
        return false
    }

    static func openDouyin(copyCaption: String? = nil) -> Bool {
        if let caption = copyCaption, !caption.isEmpty {
            UIPasteboard.general.string = caption
        }
        if let url = URL(string: "snssdk1128://"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            return true
        }
        return false
    }
}
