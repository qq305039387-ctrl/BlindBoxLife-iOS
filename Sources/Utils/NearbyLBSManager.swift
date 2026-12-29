import Foundation
import CoreLocation
import MapKit
import SwiftUI

final class NearbyLBSManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var lastLocation: CLLocation?
    @Published var isSearching = false
    @Published var statusMessage: String = ""

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorizationStatus = manager.authorizationStatus
    }

    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            DispatchQueue.main.async {
                self.statusMessage = "请在系统设置中开启定位权限以抽取周边 3km 真店"
            }
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.authorizationStatus = manager.authorizationStatus
        }
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.last {
            DispatchQueue.main.async {
                self.lastLocation = loc
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.statusMessage = "定位获取中，请稍后重试"
        }
    }

    @MainActor
    func searchNearbyBlindBoxes(for category: BoxCategory) async -> [BlindBoxItem] {
        guard category == .eat || category == .play else { return [] }
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
            statusMessage = "请先允许定位权限，再点击刷新周边盲盒"
            return []
        }
        guard manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways else {
            statusMessage = "未开启定位权限，已自动使用内置盲盒池"
            return []
        }

        if lastLocation == nil {
            manager.requestLocation()
            try? await Task.sleep(nanoseconds: 900_000_000)
        }

        guard let loc = lastLocation ?? manager.location else {
            statusMessage = "暂未获取到当前位置，请稍后再试"
            return []
        }

        isSearching = true
        statusMessage = "正在搜索周边 3 公里真实好店..."
        defer { isSearching = false }

        let queries = category == .eat ? ["美食", "餐厅", "咖啡", "小吃"] : ["公园", "咖啡馆", "书店", "景点"]
        let query = queries.randomElement() ?? "美食"

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: loc.coordinate,
            latitudinalMeters: 3000,
            longitudinalMeters: 3000
        )

        do {
            let search = MKLocalSearch(request: request)
            let response = try await search.start()
            let mapped: [BlindBoxItem] = response.mapItems.prefix(12).compactMap { mapItem in
                guard let name = mapItem.name, !name.isEmpty else { return nil }
                let coord = mapItem.placemark.coordinate
                let dist = Int(loc.distance(from: CLLocation(latitude: coord.latitude, longitude: coord.longitude)))
                let distText = dist >= 1000 ? String(format: "%.1fkm", Double(dist) / 1000.0) : "\(dist)m"
                let addr = [mapItem.placemark.thoroughfare, mapItem.placemark.subThoroughfare].compactMap { $0 }.joined()
                let addressLine = addr.isEmpty ? "距你约 \(distText)" : "\(addr) · 距你 \(distText)"

                return BlindBoxItem(
                    id: "lbs_\(abs(name.hashValue))_\(dist)",
                    category: category,
                    title: name,
                    detail: "周边 3km 实景探店盲盒：\(addressLine)。拆开即刻出发，到店用后置拍立得定格今日份真实生活！",
                    clue: "距你约 \(distText) 的真实地点，导航直达不踩雷。",
                    quote: "把选择权交给盲盒和地图，治好选择困难症！",
                    rarity: dist < 800 ? .superRare : .rare,
                    budget: .any,
                    durationMinutes: 120,
                    penaltySuggestion: "放鸽子就请监督好友喝一杯奶茶",
                    badgeSymbol: category == .eat ? "mappin.and.ellipse" : "safari.fill",
                    latitude: coord.latitude,
                    longitude: coord.longitude,
                    addressHint: addressLine,
                    isCustomUserItem: false
                )
            }
            statusMessage = mapped.isEmpty ? "周边 3km 暂无搜索结果，已切回内置盲盒" : "已锁定周边 3km 共 \(mapped.count) 家真实好去处"
            return mapped.shuffled()
        } catch {
            statusMessage = "周边搜索超时，已自动使用内置盲盒"
            return []
        }
    }

    static func openInAppleMaps(item: BlindBoxItem) {
        guard let lat = item.latitude, let lon = item.longitude else { return }
        let placemark = MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon))
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = item.title
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
}
