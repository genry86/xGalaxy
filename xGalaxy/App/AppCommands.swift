//
//  AppCommands.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// App-level commands for menu bar
struct AppCommands: Commands {
    
    var body: some Commands {
        // File menu commands
        CommandGroup(after: .newItem) {
            Button("New Tag") {
                // TODO: Implement new tag command
            }
            .keyboardShortcut("t", modifiers: [.command, .shift])
            
            Button("New Chain") {
                // TODO: Implement new chain command
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
            
            Divider()
        }
        
        // Edit menu commands
        CommandGroup(after: .pasteboard) {
            Button("Find") {
                // TODO: Implement find command
            }
            .keyboardShortcut("f", modifiers: [.command])
            
            Divider()
        }
        
        // View menu commands
        CommandGroup(after: .toolbar) {
            Button("Toggle Sidebar") {
                NSApp.keyWindow?.firstResponder?.tryToPerform(#selector(NSSplitViewController.toggleSidebar(_:)), with: nil)
            }
            .keyboardShortcut("s", modifiers: [.command, .control])
            
            Button("Show Only Favorites") {
                AppSession.shared.toggleFavoriteFilter()
            }
            .keyboardShortcut("l", modifiers: [.command, .shift])
            
            Divider()
        }
    }
}
