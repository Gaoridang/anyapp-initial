//
//  ContentView.swift
//  anyapp
//
//  Minimal todo list: add, toggle done, delete.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.createdAt, order: .reverse) private var items: [Item]

    @State private var draft = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Add row
                HStack(spacing: 10) {
                    TextField("할 일 입력", text: $draft)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.done)
                        .onSubmit(addItem)
                        .accessibilityIdentifier("home.input")

                    Button(action: addItem) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel("Add Item")
                    .accessibilityIdentifier("home.addButton")
                }
                .padding()

                if items.isEmpty {
                    ContentUnavailableView(
                        "할 일이 없습니다",
                        systemImage: "checklist",
                        description: Text("위에서 새 할 일을 추가하세요")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityIdentifier("home.empty")
                } else {
                    List {
                        ForEach(items) { item in
                            TodoRow(item: item)
                                .accessibilityIdentifier("home.row")
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .listStyle(.plain)
                    .accessibilityIdentifier("home.list")
                }
            }
            .navigationTitle("Todo")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                        .accessibilityIdentifier("home.editButton")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.root")
    }

    private func addItem() {
        let title = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        withAnimation {
            modelContext.insert(Item(title: title))
            draft = ""
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

// MARK: - Row

private struct TodoRow: View {
    @Bindable var item: Item

    var body: some View {
        HStack(spacing: 12) {
            Button {
                item.isDone.toggle()
            } label: {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isDone ? .green : .secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.isDone ? "완료 취소" : "완료")
            .accessibilityIdentifier("home.toggle")

            Text(item.title)
                .strikethrough(item.isDone)
                .foregroundStyle(item.isDone ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("home.detail")
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
