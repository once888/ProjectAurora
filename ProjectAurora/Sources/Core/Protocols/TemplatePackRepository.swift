import Foundation

protocol TemplatePackRepository {
    func availableTemplates() -> [TemplatePack]
    func template(for type: TemplateType) -> TemplatePack?
}
