import SwiftUI

struct TemplateWizardView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: TemplateWizardViewModel
    let onComplete: (UserTemplatePreference) -> Void

    init(templateRepository: TemplatePackRepository, onComplete: @escaping (UserTemplatePreference) -> Void) {
        _viewModel = StateObject(wrappedValue: TemplateWizardViewModel(templateRepository: templateRepository))
        self.onComplete = onComplete
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                progressStepper
                content
                footerButtons
            }
            .padding(.horizontal, Theme.Spacing.xlarge)
            .padding(.top, Theme.Spacing.large)
            .padding(.bottom, Theme.Spacing.large)
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationTitle(viewModel.currentStep.title)
        }
        .interactiveDismissDisabled()
    }

    private var progressStepper: some View {
        HStack(spacing: 12) {
            ForEach(TemplateWizardViewModel.Step.allCases, id: \.self) { step in
                VStack(spacing: 6) {
                    Circle()
                        .fill(step == viewModel.currentStep ? Theme.Colors.accentColor : Theme.Colors.accentColor.opacity(0.2))
                        .frame(width: 10, height: 10)
                    Text(step.title)
                        .font(.system(size: 13, weight: step == viewModel.currentStep ? .semibold : .regular, design: .rounded))
                        .foregroundStyle(step == viewModel.currentStep ? Theme.Colors.primaryText : Theme.Colors.secondaryText)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(12)
        .background(Theme.Colors.surface.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.currentStep {
        case .chooseTemplate:
            templateSelection
        case .configure:
            configurationSection
        case .review:
            reviewSection
        }
    }

    private var templateSelection: some View {
        ScrollView {
            LazyVStack(spacing: 18) {
                ForEach(viewModel.templates) { template in
                    TemplateCard(
                        template: template,
                        isSelected: viewModel.selectedTemplate == template.type
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                            viewModel.selectedTemplate = template.type
                            viewModel.updateDefaultVariant(for: template.type)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
    }

    @ViewBuilder
    private var configurationSection: some View {
        switch viewModel.selectedTemplate {
        case .some(.todo):
            TodoConfigurationView(
                draft: $viewModel.todoDraft,
                pricing: $viewModel.pricingDraft,
                template: template(for: .todo)
            )
        case .some(.finance):
            FinanceConfigurationView(
                draft: $viewModel.financeDraft,
                pricing: $viewModel.pricingDraft,
                template: template(for: .finance)
            )
        case .some(.journal):
            JournalConfigurationView(
                draft: $viewModel.journalDraft,
                pricing: $viewModel.pricingDraft,
                template: template(for: .journal)
            )
        case .none:
            Text("请选择一个模板")
                .foregroundStyle(Theme.Colors.secondaryText)
        }
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let templateType = viewModel.selectedTemplate, let template = template(for: templateType) {
                HStack(alignment: .top, spacing: 16) {
                    Image(systemName: icon(for: templateType))
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(Theme.Colors.accent)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(template.type.marketingTitle)
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                        Text(template.type.marketingSubtitle)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.Colors.secondaryText)
                    }
                }

                Divider()
                    .overlay(Theme.Colors.surface.opacity(0.4))

                VStack(alignment: .leading, spacing: 12) {
                    Text("核心功能")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    ForEach(template.insightCards) { highlight in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: highlight.systemImageName)
                                .foregroundStyle(Theme.Colors.accent)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(highlight.title)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                Text(highlight.subtitle)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundStyle(Theme.Colors.secondaryText)
                            }
                        }
                    }
                }

                Divider()
                    .overlay(Theme.Colors.surface.opacity(0.4))

                VStack(alignment: .leading, spacing: 8) {
                    Text("你的选择")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    ForEach(summaryLines(for: templateType), id: \.self) { line in
                        Label(line, systemImage: "checkmark")
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(Theme.Colors.primaryText)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(Theme.Colors.surface.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var footerButtons: some View {
        HStack(spacing: 16) {
            if viewModel.currentStep != .chooseTemplate {
                Button(action: { withAnimation { viewModel.goBack() } }) {
                    Text("上一步")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Theme.Colors.surface.opacity(0.5))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }

            Spacer()

            let primaryLabel: String = {
                switch viewModel.currentStep {
                case .chooseTemplate: return "下一步"
                case .configure: return "预览设置"
                case .review: return "生成模板"
                }
            }()

            Button(action: primaryAction) {
                if viewModel.currentStep == .review {
                    Label(primaryLabel, systemImage: "sparkles")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Theme.Colors.accent)
                        .foregroundStyle(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    Text(primaryLabel)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            Group {
                                if viewModel.canAdvance() {
                                    Theme.Colors.accent
                                } else {
                                    Theme.Colors.accentColor.opacity(0.3)
                                }
                            }
                        )
                        .foregroundStyle(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .disabled(viewModel.currentStep != .review && !viewModel.canAdvance())
        }
    }

    private func primaryAction() {
        switch viewModel.currentStep {
        case .chooseTemplate, .configure:
            withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                viewModel.advance()
            }
        case .review:
            guard let preference = viewModel.buildPreference() else { return }
            onComplete(preference)
            dismiss()
        }
    }

    private func template(for type: TemplateType) -> TemplatePack? {
        viewModel.templates.first(where: { $0.type == type })
    }

    private func icon(for type: TemplateType) -> String {
        switch type {
        case .todo: return "checkmark.circle.fill"
        case .finance: return "creditcard.fill"
        case .journal: return "book.closed.fill"
        }
    }

    private func summaryLines(for type: TemplateType) -> [String] {
        switch type {
        case .todo:
            [
                "选择模式：" + (viewModel.todoDraft.variantID ?? "-"),
                "默认分组：" + viewModel.todoDraft.defaultGroup.displayName,
                viewModel.todoDraft.enablePomodoro ? "已开启番茄钟" : "未开启番茄钟",
                "提醒时间：" + timeString(from: viewModel.todoDraft.reminderTime),
                pricingSummary()
            ]
        case .finance:
            [
                "记账方式：" + (viewModel.financeDraft.variantID ?? "-"),
                "默认币种：" + viewModel.financeDraft.currency.displayName + " (" + viewModel.financeDraft.currency.symbol + ")",
                "预算周期：" + viewModel.financeDraft.budgetCycle.displayName,
                viewModel.financeDraft.enableAutoExchange ? "自动汇率已开启" : "自动汇率已关闭",
                pricingSummary()
            ]
        case .journal:
            [
                "记录形式：" + viewModel.journalDraft.entryMode.displayName,
                "隐私模式：" + viewModel.journalDraft.privacyMode.displayName,
                "主题风格：" + viewModel.journalDraft.theme.displayName,
                "提醒时间：" + timeString(from: viewModel.journalDraft.reminderTime),
                pricingSummary()
            ]
        }
    }

    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    private func pricingSummary() -> String {
        let activePlans = viewModel.pricingDraft.activePlans
        guard !activePlans.isEmpty else {
            return "高级功能：未配置定价"
        }

        let defaultCycle = viewModel.pricingDraft.resolvedDefaultCycle
        let primaryPlan = activePlans.first(where: { $0.cycle == defaultCycle }) ?? activePlans[0]
        let symbol = viewModel.pricingDraft.currency.symbol
        let primaryText = "\(primaryPlan.cycle.displayName) • \(symbol)\(formattedAmount(primaryPlan.amount))（默认）"

        let otherPlans = activePlans.filter { $0.cycle != primaryPlan.cycle }
        guard !otherPlans.isEmpty else {
            return "高级功能：\(primaryText)"
        }

        let otherText = otherPlans
            .map { plan in "\(plan.cycle.displayName) \(symbol)\(formattedAmount(plan.amount))" }
            .joined(separator: " / ")

        return "高级功能：\(primaryText)｜其他：\(otherText)"
    }

    private func formattedAmount(_ amount: Double) -> String {
        String(format: "%.2f", amount)
    }
}

private struct TemplateCard: View {
    let template: TemplatePack
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(Theme.Colors.accent)
                VStack(alignment: .leading, spacing: 8) {
                    Text(template.type.marketingTitle)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                    Text(template.type.marketingSubtitle)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
                Spacer()
            }

            HStack {
                ForEach(template.featureFlags, id: \.self) { flag in
                    Text(tagLabel(for: flag))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.surface.opacity(0.65))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(isSelected ? Theme.Colors.accentColor.opacity(0.15) : Theme.Colors.surface.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(borderShapeStyle, lineWidth: isSelected ? 2 : 1)
                )
        )
        .animation(.linear(duration: 0.15), value: isSelected)
    }

    private var borderShapeStyle: AnyShapeStyle {
        if isSelected {
            return AnyShapeStyle(Theme.Colors.accent)
        } else {
            return AnyShapeStyle(Theme.Colors.surface.opacity(0.4))
        }
    }

    private var icon: String {
        switch template.type {
        case .todo: return "checkmark.circle"
        case .finance: return "creditcard"
        case .journal: return "book.closed"
        }
    }

    private func tagLabel(for flag: String) -> String {
        switch flag {
        case "kanban": return "看板视图"
        case "pomodoro": return "番茄钟"
        case "habit": return "习惯追踪"
        case "budget": return "预算管理"
        case "multi-currency": return "多币种"
        case "reports": return "报表导出"
        case "mood": return "情绪分析"
        case "media": return "多媒体"
        case "insights": return "智能洞察"
        default: return flag
        }
    }
}
private struct TodoConfigurationView: View {
    @Binding var draft: TemplateWizardViewModel.TodoDraft
    @Binding var pricing: TemplateWizardViewModel.PricingDraft
    let template: TemplatePack?

    var body: some View {
        Form {
            Section(header: Text("工作流")) {
                Picker("模式", selection: $draft.variantID) {
                    Text("系统推荐").tag(Optional<String>.none)
                    if let variants = template?.variants {
                        ForEach(variants) { variant in
                            Text(variant.title).tag(Optional(variant.id))
                        }
                    }
                }
                .pickerStyle(.segmented)
            }

            Section(header: Text("默认设置")) {
                Picker("默认分组", selection: $draft.defaultGroup) {
                    ForEach(TemplateWizardViewModel.TodoDraft.DefaultGroup.allCases) { group in
                        Text(group.displayName).tag(group)
                    }
                }
                Toggle("启用番茄钟", isOn: $draft.enablePomodoro)
                DatePicker("提醒时间", selection: $draft.reminderTime, displayedComponents: .hourAndMinute)
            }

            PricingConfigurationSection(pricing: $pricing)
        }
        .scrollContentBackground(.hidden)
    }
}

private struct FinanceConfigurationView: View {
    @Binding var draft: TemplateWizardViewModel.FinanceDraft
    @Binding var pricing: TemplateWizardViewModel.PricingDraft
    let template: TemplatePack?

    var body: some View {
        Form {
            Section(header: Text("记账方式")) {
                Picker("版本", selection: $draft.variantID) {
                    Text("系统推荐").tag(Optional<String>.none)
                    if let variants = template?.variants {
                        ForEach(variants) { variant in
                            Text(variant.title).tag(Optional(variant.id))
                        }
                    }
                }
                .pickerStyle(.segmented)
            }

            Section(header: Text("货币与预算")) {
                Picker("默认币种", selection: $draft.currency) {
                    ForEach(TemplateWizardViewModel.FinanceDraft.Currency.allCases) { currency in
                        Text("\(currency.displayName) \(currency.symbol)").tag(currency)
                    }
                }
                Picker("预算周期", selection: $draft.budgetCycle) {
                    ForEach(TemplateWizardViewModel.FinanceDraft.BudgetCycle.allCases) { cycle in
                        Text(cycle.displayName).tag(cycle)
                    }
                }
                Toggle("自动更新汇率", isOn: $draft.enableAutoExchange)
            }

            PricingConfigurationSection(pricing: $pricing)
        }
        .scrollContentBackground(.hidden)
    }
}

private struct JournalConfigurationView: View {
    @Binding var draft: TemplateWizardViewModel.JournalDraft
    @Binding var pricing: TemplateWizardViewModel.PricingDraft
    let template: TemplatePack?

    var body: some View {
        Form {
            Section(header: Text("记录形式")) {
                Picker("模式", selection: $draft.entryMode) {
                    ForEach(TemplateWizardViewModel.JournalDraft.EntryMode.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Picker("模板风格", selection: $draft.variantID) {
                    Text("系统推荐").tag(Optional<String>.none)
                    if let variants = template?.variants {
                        ForEach(variants) { variant in
                            Text(variant.title).tag(Optional(variant.id))
                        }
                    }
                }
            }

            Section(header: Text("隐私与提醒")) {
                Picker("隐私模式", selection: $draft.privacyMode) {
                    ForEach(TemplateWizardViewModel.JournalDraft.PrivacyMode.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                Picker("主题风格", selection: $draft.theme) {
                    ForEach(TemplateWizardViewModel.JournalDraft.ThemeOption.allCases) { theme in
                        Text(theme.displayName).tag(theme)
                    }
                }
                DatePicker("晚间提醒", selection: $draft.reminderTime, displayedComponents: .hourAndMinute)
            }

            PricingConfigurationSection(pricing: $pricing)
        }
        .scrollContentBackground(.hidden)
    }
}

private struct PricingConfigurationSection: View {
    @Binding var pricing: TemplateWizardViewModel.PricingDraft

    private var amountFormat: FloatingPointFormatStyle<Double> {
        FloatingPointFormatStyle<Double>().precision(.fractionLength(0...2))
    }

    var body: some View {
        Section(header: Text("付费方案"), footer: footerText) {
            Picker("币种", selection: $pricing.currency) {
                ForEach(TemplatePricingCurrency.allCases) { currency in
                    Text("\(currency.displayName) \(currency.symbol)").tag(currency)
                }
            }

            let resolvedDefault = pricing.resolvedDefaultCycle

            ForEach($pricing.plans) { $plan in
                PricingPlanRow(
                    plan: $plan,
                    currency: pricing.currency,
                    isDefault: resolvedDefault == plan.cycle,
                    onSelectDefault: { pricing.defaultCycle = plan.cycle },
                    onDisableDefault: { disabledCycle in
                        if let fallback = pricing.activePlans.first(where: { $0.cycle != disabledCycle })?.cycle {
                            pricing.defaultCycle = fallback
                        }
                    }
                )
            }

            if !pricing.activePlans.isEmpty {
                Picker("默认展示方案", selection: Binding(
                    get: {
                        pricing.resolvedDefaultCycle ?? pricing.activePlans.first!.cycle
                    },
                    set: { pricing.defaultCycle = $0 }
                )) {
                    ForEach(pricing.activePlans.map { $0.cycle }, id: \.self) { cycle in
                        Text(cycle.displayName).tag(cycle)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    @ViewBuilder
    private var footerText: some View {
        if pricing.activePlans.isEmpty {
            Text("请至少启用一个收费方案，并设置有效金额。")
                .font(.footnote)
                .foregroundStyle(Theme.Colors.secondaryText)
        } else {
            let symbol = pricing.currency.symbol
            let defaultCycle = pricing.resolvedDefaultCycle ?? pricing.activePlans.first!.cycle
            let defaultPlan = pricing.activePlans.first(where: { $0.cycle == defaultCycle }) ?? pricing.activePlans.first!
            let defaultText = "\(defaultPlan.cycle.displayName) · \(symbol)\(String(format: "%.2f", defaultPlan.amount))"
            let others = pricing.activePlans.filter { $0.cycle != defaultCycle }

            if others.isEmpty {
                Text("默认展示方案：\(defaultText)")
                    .font(.footnote)
                    .foregroundStyle(Theme.Colors.secondaryText)
            } else {
                let otherText = others
                    .map { plan in "\(plan.cycle.displayName) \(symbol)\(String(format: "%.2f", plan.amount))" }
                    .joined(separator: " / ")
                Text("默认展示方案：\(defaultText)｜其他：\(otherText)")
                    .font(.footnote)
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
        }
    }
}

private struct PricingPlanRow: View {
    @Binding var plan: TemplateWizardViewModel.PricingDraft.Plan
    let currency: TemplatePricingCurrency
    let isDefault: Bool
    let onSelectDefault: () -> Void
    let onDisableDefault: (TemplatePricingBillingCycle) -> Void

    private var amountFormat: FloatingPointFormatStyle<Double> {
        FloatingPointFormatStyle<Double>().precision(.fractionLength(0...2))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $plan.isEnabled) {
                HStack(spacing: 8) {
                    Text(plan.cycle.displayName)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                    if isDefault {
                        Label("默认", systemImage: "star.fill")
                            .labelStyle(.titleAndIcon)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.Colors.accent)
                    }
                }
            }
            .toggleStyle(.switch)
            .onChange(of: plan.isEnabled) { enabled in
                if !enabled && isDefault {
                    onDisableDefault(plan.cycle)
                }
            }

            if plan.isEnabled {
                HStack(spacing: 12) {
                    Text("价格")
                    Spacer()
                    HStack(spacing: 4) {
                        Text(currency.symbol)
                            .foregroundStyle(Theme.Colors.secondaryText)
                        TextField("金额", value: $plan.amount, format: amountFormat)
                            .multilineTextAlignment(.trailing)
#if os(iOS) || os(tvOS)
                            .keyboardType(.decimalPad)
#endif
                    }
                    .frame(maxWidth: 160)
                }
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.Colors.primaryText)
                .onChange(of: plan.amount) { newValue in
                    if newValue < 0 {
                        plan.amount = 0
                    }
                }

                Button(action: onSelectDefault) {
                    HStack(spacing: 8) {
                        Image(systemName: isDefault ? "checkmark.circle.fill" : "circle")
                        Text(isDefault ? "当前默认展示" : "设为默认展示")
                    }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                }
                .buttonStyle(.borderless)
                .foregroundStyle(isDefault ? AnyShapeStyle(Theme.Colors.accent) : AnyShapeStyle(Theme.Colors.secondaryText))
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    TemplateWizardView(templateRepository: StaticTemplatePackRepository()) { _ in }
}
