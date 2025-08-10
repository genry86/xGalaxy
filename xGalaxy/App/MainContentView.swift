import SwiftUI

/// Main content view with NavigationSplitView layout
struct MainContentView: View {
    
    // MARK: - Environment
    
    /// Shared app session
    @EnvironmentObject private var appSession: AppSession
    
    /// Database manager
    @EnvironmentObject private var databaseManager: DatabaseManager
    
    // MARK: - State
    
    /// Sidebar visibility for NavigationSplitView
    @State private var sidebarVisibility: NavigationSplitViewVisibility = .automatic
    
    /// Content column visibility
    @State private var contentVisibility: NavigationSplitViewVisibility = .automatic
    
    // MARK: - Body
    
    var body: some View {
        NavigationSplitView(
            columnVisibility: $sidebarVisibility
        ) {
            // Sidebar: Tags Section
            TagsSidebarView()
                .frame(minWidth: Constants.Layout.sidebarWidth)
                .navigationSplitViewColumnWidth(
                    min: Constants.Layout.sidebarWidth,
                    ideal: Constants.Layout.sidebarWidth,
                    max: Constants.Layout.sidebarWidth
                )
        } content: {
            // Content: Chains Section
            ChainsContentView()
                .frame(minWidth: Constants.Layout.contentWidth)
                .navigationSplitViewColumnWidth(
                    min: Constants.Layout.contentWidth,
                    ideal: Constants.Layout.contentWidth,
                    max: Constants.Layout.contentWidth
                )
        } detail: {
            // Detail: Notes Section
            NotesDetailView()
                .frame(minWidth: Constants.Layout.minDetailWidth)
                .navigationSplitViewColumnWidth(
                    min: Constants.Layout.minDetailWidth,
                    ideal: 600
                )
        }
        .navigationSplitViewStyle(.balanced)
        .toolbar {
            MainToolbarContent()
        }
    }
}

// MARK: - Preview

#Preview("Main Content") {
    MainContentView()
        .environmentObject(AppSession.shared)
        .environmentObject(DatabaseManager.shared)
        .modelContainer(DatabaseManager.shared.getContainer())
}
