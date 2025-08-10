import SwiftUI

/// Settings panel for configuring app-wide preferences
struct SettingsView: View {
    
    // MARK: - Environment
    
    /// App session containing settings
    @EnvironmentObject private var appSession: AppSession
    
    /// Dismiss action
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Settings")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(.windowBackgroundColor))
            
            Divider()
            
            // Settings Content
            VStack(alignment: .leading, spacing: 20) {
                // Display Settings
                settingsGroup("Display") {
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("Show Image Previews", isOn: $appSession.enableImagePreview)
                            .help("Display image thumbnails in note lists")
                        
                        Toggle("Show Only Favorites", isOn: $appSession.showOnlyFavorites)
                            .help("Filter to show only favorited items")
                    }
                }
                
                // URL Settings
                settingsGroup("URL Content") {
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("Enable URL Caching", isOn: $appSession.enableURLCaching)
                            .help("Cache web content for offline viewing")
                        
                        Toggle("Auto-refresh URL Content", isOn: $appSession.autoRefreshURLContent)
                            .help("Automatically refresh cached URL content")
                            .disabled(!appSession.enableURLCaching)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .frame(width: 450, height: 350)
        .onAppear {
            print("SettingsView appeared with AppSession")
        }
    }
    
    // MARK: - Helper Methods
    
    @ViewBuilder
    private func settingsGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            
            content()
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    

}

// MARK: - Preview

#Preview("Settings") {
    SettingsView()
        .environmentObject(AppSession.shared)
}
