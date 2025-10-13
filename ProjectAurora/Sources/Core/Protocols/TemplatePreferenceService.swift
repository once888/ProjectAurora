import Foundation
import Combine

protocol TemplatePreferenceService {
    var preferencePublisher: AnyPublisher<UserTemplatePreference?, Never> { get }
    var currentPreference: UserTemplatePreference? { get }
    func save(_ preference: UserTemplatePreference)
    func clear()
}
