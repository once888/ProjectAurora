import Combine
import Foundation

final class CoreDataTemplatePreferenceService: TemplatePreferenceService {
    let preferencePublisher: AnyPublisher<UserTemplatePreference?, Never>
    var currentPreference: UserTemplatePreference? { repository.currentPreference() }

    private let repository: TemplatePreferenceRepository

    init(repository: TemplatePreferenceRepository = CoreDataTemplatePreferenceRepository()) {
        self.repository = repository
        self.preferencePublisher = repository.preferencePublisher()
    }

    func save(_ preference: UserTemplatePreference) {
        Task {
            try? await repository.save(preference)
        }
    }

    func clear() {
        Task {
            try? await repository.clear()
        }
    }
}
