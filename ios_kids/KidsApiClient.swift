import Foundation
import UIKit

enum KidsApiClient {
    static let baseURL = "https://asix.asixtelecom.com.br/oren/kids_api.php"

    static func deviceInfoPayload() -> [String: Any] {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let bat = UIDevice.current.batteryLevel
        let batPct = bat >= 0 ? Int(bat * 100) : 100
        return [
            "manufacturer": "Apple",
            "model": UIDevice.current.model,
            "android_version": "iOS \(UIDevice.current.systemVersion)",
            "sdk_int": 0,
            "battery_level": batPct,
            "platform": "ios"
        ]
    }

    static func request(
        method: String,
        route: String,
        body: [String: Any]? = nil,
        token: String = "",
        completion: @escaping ([String: Any]) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)?r=\(route)") else {
            completion(["ok": false, "error": "url_invalida"])
            return
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        URLSession.shared.dataTask(with: req) { data, _, err in
            if let err = err {
                completion(["ok": false, "error": err.localizedDescription])
                return
            }
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(["ok": false, "error": "resposta_invalida"])
                return
            }
            completion(json)
        }.resume()
    }
}

