//
//  anyappApp.swift
//  anyapp
//

import SwiftUI
import SwiftData

@main
struct anyappApp: App {
    private let modelContainer: ModelContainer

    init() {
        self.modelContainer = Self.makeModelContainer()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }

    // MARK: - UITest-friendly container

    /// Launch arguments (set by UITests):
    /// - `-ui-testing` — in-memory store; enables deterministic UI runs
    /// - `-ui-state-empty` — no seed items (default under `-ui-testing`)
    /// - `-ui-state-populated` — seed sample todos
    private static func makeModelContainer() -> ModelContainer {
        let args = ProcessInfo.processInfo.arguments
        let uiTesting = args.contains("-ui-testing")
        let schema = Schema([Item.self])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: uiTesting
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])

            if uiTesting, args.contains("-ui-state-populated") {
                let context = ModelContext(container)
                let samples = [
                    "장보기",
                    "운동하기",
                    "이메일 확인",
                    "책 읽기",
                    "물 마시기"
                ]
                for (index, title) in samples.enumerated() {
                    context.insert(
                        Item(
                            title: title,
                            isDone: index == 0,
                            createdAt: Date().addingTimeInterval(TimeInterval(-index * 60))
                        )
                    )
                }
                try context.save()
            }

            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
