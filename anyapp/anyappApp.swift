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
    /// - `-ui-state-populated` — seed sample items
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
                let base = Date(timeIntervalSince1970: 1_700_000_000)
                for index in 0..<5 {
                    context.insert(
                        Item(timestamp: base.addingTimeInterval(TimeInterval(index) * 3_600))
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
