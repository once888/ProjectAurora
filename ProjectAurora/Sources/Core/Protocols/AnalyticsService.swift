import Foundation

protocol AnalyticsService {
    func track(event: String, parameters: [String: AnyHashable])
}
