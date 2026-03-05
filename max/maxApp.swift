//
//  maxApp.swift
//  max
//
//  Created by shafeek macbook pro on 05/03/2026.
//

import SwiftUI
import SwiftData

@main
struct maxApp: App {
    // SwiftData model container — this IS the local database
    let container: ModelContainer = {
        let schema = Schema([User.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @State private var auth = AuthManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(auth)
                .modelContainer(container)
        }
    }
}
