import SwiftUI

struct JournalEntryEditorView: View {
    @Binding var entry: JournalEntry
    let onDelete: () -> Void
    let onClose: () -> Void

    @FocusState private var focusedField: Field?
    @State private var tagsText: String = ""

    private enum Field {
        case title
        case body
    }

    var body: some View {
        Form {
            Section(header: Text("标题")) {
                TextField("例如：调试 GraphQL 订阅异常", text: $entry.title)
                    .focused($focusedField, equals: .title)
            }

            Section(header: Text("内容")) {
                TextEditor(text: $entry.body)
                    .frame(minHeight: 220)
                    .focused($focusedField, equals: .body)
            }

            Section(header: Text("情绪标记")) {
                Picker("Mood", selection: Binding(
                    get: { entry.mood ?? .neutral },
                    set: { newValue in
                        entry.mood = newValue
                    }
                )) {
                    ForEach(JournalEntry.Mood.allCases, id: \.self) { mood in
                        Label(mood.displayName, systemImage: mood.symbolName)
                            .tag(mood)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section(header: Text("标签")) {
                TextField("以空格分隔，例如：deploy flomo", text: $tagsText)
                    .onSubmit(updateTags)
                    .onChange(of: tagsText) { _ in
                        updateTags()
                    }
                    .onAppear {
                        tagsText = entry.tags.joined(separator: " ")
                    }
            }

            Section {
                Toggle("置顶显示", isOn: Binding(
                    get: { entry.isPinned },
                    set: { entry.isPinned = $0 }
                ))
            }
        }
        .navigationTitle("编辑日记")
        .toolbar {
#if os(iOS) || os(tvOS)
            ToolbarItem(placement: .cancellationAction) {
                Button("完成") { onClose() }
            }
            ToolbarItem(placement: .destructiveAction) {
                Button("删除") { onDelete() }
            }
#else
            ToolbarItem(placement: .automatic) {
                Button("完成") { onClose() }
            }
            ToolbarItem(placement: .automatic) {
                Button("删除") { onDelete() }
            }
#endif
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if entry.title.isEmpty {
                    focusedField = .title
                } else {
                    focusedField = .body
                }
            }
        }
    }

    private func updateTags() {
        let split = tagsText
            .split { $0.isWhitespace || $0 == "," }
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if split != entry.tags {
            entry.tags = split
        }
    }
}

struct JournalEntryEditorView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            JournalEntryEditorView(
                entry: .constant(JournalEntry.sampleData[0]),
                onDelete: {},
                onClose: {}
            )
        }
    }
}
