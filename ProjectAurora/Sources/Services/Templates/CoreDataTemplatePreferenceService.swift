import Combine
import Foundation

final class CoreDataTemplatePreferenceService: TemplatePreferenceService {
    let preferencePublisher: AnyPublisher<UserTemplatePreference?, Never>
    var currentPreference: UserTemplatePreference? {
        Self.normalizePreference(repository.currentPreference(), repository: repository)
    }

    private let repository: TemplatePreferenceRepository

    init(repository: TemplatePreferenceRepository = CoreDataTemplatePreferenceRepository()) {
        self.repository = repository
        let upstream = repository.preferencePublisher()
        self.preferencePublisher = upstream
            .map { preference in
                Self.normalizePreference(preference, repository: repository)
            }
            .eraseToAnyPublisher()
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

    private static func normalizePreference(
        _ preference: UserTemplatePreference?,
        repository: TemplatePreferenceRepository
    ) -> UserTemplatePreference? {
        guard let preference else { return nil }
        guard preference.selectedTemplate != .journal else { return preference }

        let migrated = AppExperience.defaultTemplatePreference()
        Task {
            try? await repository.save(migrated)
        }
        return migrated
    }
}
