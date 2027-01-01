import Foundation

final class KidsRulesStore: ObservableObject {
    private let defaults = UserDefaults.standard

    @Published var isPaired: Bool
    @Published var deviceId: String
    @Published var childId: String
    @Published var deviceToken: String
    @Published var mode: String
    @Published var dailyLimitMin: Int
    @Published var bedtimeStart: String
    @Published var bedtimeEnd: String
    @Published var safeSearch: Bool

    init() {
        let tok = defaults.string(forKey: "kids_device_token") ?? ""
        self.deviceToken = tok
        self.isPaired = !tok.isEmpty
        self.deviceId = defaults.string(forKey: "kids_device_id") ?? ""
        self.childId = defaults.string(forKey: "kids_child_id") ?? ""
        self.mode = defaults.string(forKey: "kids_mode") ?? "normal"
        let lim = defaults.integer(forKey: "kids_daily_limit")
        self.dailyLimitMin = lim > 0 ? lim : 120
        self.bedtimeStart = defaults.string(forKey: "kids_bed_start") ?? "21:30"
        self.bedtimeEnd = defaults.string(forKey: "kids_bed_end") ?? "07:00"
        self.safeSearch = defaults.object(forKey: "kids_safe_search") as? Bool ?? true
    }

    func savePairing(deviceId: String, childId: String, token: String) {
        defaults.set(deviceId, forKey: "kids_device_id")
        defaults.set(childId, forKey: "kids_child_id")
        defaults.set(token, forKey: "kids_device_token")
        DispatchQueue.main.async {
            self.deviceId = deviceId
            self.childId = childId
            self.deviceToken = token
            self.isPaired = !token.isEmpty
        }
    }

    func saveRules(_ rules: [String: Any]) {
        let m = rules["mode"] as? String ?? "normal"
        let lim = rules["daily_limit_min"] as? Int ?? 120
        let bs = rules["bedtime_start"] as? String ?? "21:30"
        let be = rules["bedtime_end"] as? String ?? "07:00"
        let ss = rules["safe_search"] as? Bool ?? true

        defaults.set(m, forKey: "kids_mode")
        defaults.set(lim, forKey: "kids_daily_limit")
        defaults.set(bs, forKey: "kids_bed_start")
        defaults.set(be, forKey: "kids_bed_end")
        defaults.set(ss, forKey: "kids_safe_search")

        DispatchQueue.main.async {
            self.mode = m
            self.dailyLimitMin = lim
            self.bedtimeStart = bs
            self.bedtimeEnd = be
            self.safeSearch = ss
        }
    }
}

