//
//  xGalaxyApp.swift
//  xGalaxy
//
//  Created by Genry on 07.08.2025.
//

import SwiftUI
import SwiftData

/// Main app entry point for xGalaxy
@main
struct xGalaxyApp: App {
    
    /// Shared app session for global state management
    @StateObject private var appSession = AppSession.shared
    
    /// Database manager for SwiftData persistence
    @StateObject private var databaseManager = DatabaseManager.shared
    
    var body: some Scene {
        WindowGroup {
            MainContentView()
                .environmentObject(appSession)
                .environmentObject(databaseManager)
                .modelContainer(databaseManager.getContainer())
        }
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unified)
        .commands {
            AppCommands()
        }
    }
}
