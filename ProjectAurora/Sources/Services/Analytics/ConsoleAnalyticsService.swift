import Foundation

final class ConsoleAnalyticsService: AnalyticsService {
    func track(event: String, parameters: [String: AnyHashable]) {
        let payload = parameters.map { key, value in
            "\(key)=\(value)"
        }
        .joined(separator: ", ")
        print("📊 Analytics -> \(event): \(payload)")
    }
}
