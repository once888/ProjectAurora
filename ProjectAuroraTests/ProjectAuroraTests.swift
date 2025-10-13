//
//  ProjectAuroraTests.swift
//  ProjectAuroraTests
//
//  Created by once on 2025/8/12.
//

import Testing
@testable import ProjectAurora

struct ProjectAuroraTests {

    @Test func templateWizardBuildsTodoPreference() async throws {
        let repository = StaticTemplatePackRepository()
        let viewModel = TemplateWizardViewModel(templateRepository: repository, now: { Date(timeIntervalSince1970: 0) })

        viewModel.selectedTemplate = .todo
        viewModel.todoDraft.defaultGroup = .work
        viewModel.todoDraft.enablePomodoro = false

        let preference = viewModel.buildPreference()

        #expect(preference?.selectedTemplate == .todo)
        #expect(preference?.extraSettings["defaultGroup"]?.stringValue == "work")
        #expect(preference?.extraSettings["brandTheme"]?.stringValue == BrandThemeProvider.defaultTheme(for: .todo).id)
    }

    @Test func homeViewModelUpdatesWithTemplate() async throws {
        let repository = StaticTemplatePackRepository()
        let pack = repository.template(for: .finance)
        var preference = UserTemplatePreference(
            selectedTemplate: .finance,
            selectedVariantID: "finance.manual",
            reminderTimeComponents: nil,
            extraSettings: [
                "currency": AnyCodable(.string("usd")),
                "brandTheme": AnyCodable(.string(BrandThemeProvider.defaultTheme(for: .finance).id))
            ],
            createdAt: Date(),
            updatedAt: Date()
        )
        preference.extraSettings["brandTheme"] = AnyCodable(.string(BrandThemeProvider.defaultTheme(for: .finance).id))

        let viewModel = HomeViewModel()
        viewModel.update(templatePack: pack, preference: preference)

        #expect(viewModel.heroTitle == TemplateType.finance.marketingTitle)
        #expect(viewModel.sections.count == 3)
        #expect(viewModel.activeTheme.template == .finance)
    }

}
