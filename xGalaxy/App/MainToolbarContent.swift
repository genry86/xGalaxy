//
//  MainToolbarContent.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Toolbar content for the main window
struct MainToolbarContent: ToolbarContent {
    
    // MARK: - Environment
    
    /// Shared app session
    @EnvironmentObject private var appSession: AppSession
    
    // MARK: - State
    
    /// Show settings sheet
    @State private var showSettings = false
    
    // MARK: - Body
    
    var body: some ToolbarContent {
        // Leading toolbar items
        ToolbarItemGroup(placement: .navigation) {
            // Sidebar toggle
            Button(action: toggleSidebar) {
                Image(systemName: "sidebar.leading")
            }
            .help("Toggle Sidebar")
        }
        
        // Principal toolbar items
        ToolbarItemGroup(placement: .principal) {
            // Global search
            SearchBar(
                searchText: $appSession.globalSearchQuery,
                placeholder: "Search everywhere..."
            )
            .frame(maxWidth: 300)
        }
        
        // Trailing toolbar items
        ToolbarItemGroup(placement: .primaryAction) {
            // Favorites filter
            Button(action: appSession.toggleFavoriteFilter) {
                Image(systemName: appSession.showOnlyFavorites ? "heart.fill" : "heart")
                    .foregroundStyle(appSession.showOnlyFavorites ? Constants.Colors.favoriteColor : .secondary)
            }
            .help("Show Only Favorites")
            
            // Sort order menu
            Menu {
                Picker("Sort Order", selection: $appSession.sortOrder) {
                    ForEach(Constants.SortOrder.allCases) { sortOrder in
                        Text(sortOrder.displayName)
                            .tag(sortOrder)
                    }
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
            }
            .help("Sort Order")
            
            // Settings
            Button(action: openSettings) {
                Image(systemName: "gearshape")
            }
            .help("Settings")
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(appSession)
                    .onAppear {
                        print("SettingsView appeared successfully")
                    }
                    .onDisappear {
                        print("SettingsView disappeared")
                    }
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// Toggle sidebar visibility
    private func toggleSidebar() {
        NSApp.keyWindow?.firstResponder?.tryToPerform(#selector(NSSplitViewController.toggleSidebar(_:)), with: nil)
    }
    
    /// Open settings window
    private func openSettings() {
        print("Opening settings...")
        showSettings = true
        print("showSettings set to: \(showSettings)")
    }
}
