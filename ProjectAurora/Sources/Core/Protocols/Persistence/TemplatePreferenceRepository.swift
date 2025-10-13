import Combine

protocol TemplatePreferenceRepository {
    func preferencePublisher() -> AnyPublisher<UserTemplatePreference?, Never>
    func save(_ preference: UserTemplatePreference) async throws
    func clear() async throws
    func currentPreference() -> UserTemplatePreference?
}
