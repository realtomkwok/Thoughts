//
//  ThoughtsApp.swift
//  Thoughts
//
//  Created by Tom Kwok on 1/4/2026.
//

import SwiftUI
import SwiftData

@main
struct ThoughtsApp: App {

	// TODO: Support schema migration in case model changed
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            ThoughtRecord.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(sharedModelContainer)
    }
}
