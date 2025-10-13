//
//  ProjectAuroraTests.swift
//  ProjectAuroraTests
//
//  Created by once on 2025/8/12.
//

import Testing
@testable import ProjectAurora

struct ProjectAuroraTests {

    @Test func templateWizardBuildsJournalPreference() async throws {
        let repository = StaticTemplatePackRepository()
        let viewModel = TemplateWizardViewModel(templateRepository: repository, now: { Date(timeIntervalSince1970: 0) })

        viewModel.selectedTemplate = .journal
        viewModel.journalDraft.entryMode = .mixed
        viewModel.journalDraft.theme = .dawn

        let preference = viewModel.buildPreference()

        #expect(preference?.selectedTemplate == .journal)
        #expect(preference?.extraSettings["entryMode"]?.stringValue == "mixed")
        #expect(preference?.extraSettings["brandTheme"]?.stringValue == BrandThemeProvider.defaultTheme(for: .journal).id)
    }

    @Test func homeViewModelUpdatesWithTemplate() async throws {
        let repository = StaticTemplatePackRepository()
        let pack = repository.template(for: .journal)
        var preference = UserTemplatePreference(
            selectedTemplate: .journal,
            selectedVariantID: "journal.structured",
            reminderTimeComponents: nil,
            extraSettings: [
                "entryMode": AnyCodable(.string("structured")),
                "brandTheme": AnyCodable(.string(BrandThemeProvider.defaultTheme(for: .journal).id))
            ],
            createdAt: Date(),
            updatedAt: Date()
        )
        preference.extraSettings["brandTheme"] = AnyCodable(.string(BrandThemeProvider.defaultTheme(for: .journal).id))

        let viewModel = HomeViewModel()
        viewModel.applyTemplateContext(templatePack: pack, preference: preference)
        viewModel.refresh(with: JournalEntry.sampleData)

        #expect(viewModel.heroTitle.contains("今日"))
        #expect(viewModel.sections.count == 3)
        #expect(viewModel.activeTheme.template == .journal)
    }

}
