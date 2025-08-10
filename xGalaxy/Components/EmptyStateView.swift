import SwiftUI

/// Reusable empty state view for displaying when lists are empty
struct EmptyStateView: View {
    
    // MARK: - Properties
    
    /// System icon name to display
    let iconName: String
    
    /// Primary message to display
    let message: String
    
    /// Optional secondary description
    let description: String?
    
    /// Optional action button configuration
    let actionButton: ActionButtonConfig?
    
    // MARK: - Initialization
    
    /// Initialize empty state view
    /// - Parameters:
    ///   - iconName: System icon name
    ///   - message: Primary message
    ///   - description: Optional secondary description
    ///   - actionButton: Optional action button configuration
    init(
        iconName: String,
        message: String,
        description: String? = nil,
        actionButton: ActionButtonConfig? = nil
    ) {
        self.iconName = iconName
        self.message = message
        self.description = description
        self.actionButton = actionButton
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 16) {
            // Icon
            Image(systemName: iconName)
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            
            VStack(spacing: 8) {
                // Primary message
                Text(message)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                
                // Secondary description
                if let description = description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Action button
            if let actionButton = actionButton {
                Button(action: actionButton.action) {
                    HStack {
                        if let buttonIcon = actionButton.iconName {
                            Image(systemName: buttonIcon)
                                .font(.system(size: 12))
                        }
                        Text(actionButton.title)
                            .font(.subheadline)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Action button configuration for empty state view
struct ActionButtonConfig {
    let title: String
    let iconName: String?
    let action: () -> Void
    
    /// Initialize action button configuration
    /// - Parameters:
    ///   - title: Button title
    ///   - iconName: Optional system icon name
    ///   - action: Action to perform when tapped
    init(title: String, iconName: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.iconName = iconName
        self.action = action
    }
}

/// Predefined empty states for common scenarios
extension EmptyStateView {
    
    /// Empty state for when no tags exist
    /// - Parameter onCreateTag: Action to create new tag
    /// - Returns: Configured empty state view
    static func noTags(onCreateTag: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            iconName: "tag",
            message: "No Tags",
            description: "Create your first tag to organize your chains",
            actionButton: ActionButtonConfig(
                title: "Create Tag",
                iconName: "plus",
                action: onCreateTag
            )
        )
    }
    
    /// Empty state for when no chains exist
    /// - Parameter onCreateChain: Action to create new chain
    /// - Returns: Configured empty state view
    static func noChains(onCreateChain: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            iconName: "link",
            message: "No Chains",
            description: "Create your first chain to start organizing your notes",
            actionButton: ActionButtonConfig(
                title: "Create Chain",
                iconName: "plus",
                action: onCreateChain
            )
        )
    }
    
    /// Empty state for when no notes exist in a chain
    /// - Parameter onCreateNote: Action to create new note
    /// - Returns: Configured empty state view
    static func noNotes(onCreateNote: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            iconName: "doc",
            message: "No Notes",
            description: "Add your first note to this chain",
            actionButton: ActionButtonConfig(
                title: "Add Note",
                iconName: "plus",
                action: onCreateNote
            )
        )
    }
    
    /// Empty state for when search returns no results
    /// - Parameter searchQuery: The search query that returned no results
    /// - Returns: Configured empty state view
    static func noSearchResults(for searchQuery: String) -> EmptyStateView {
        EmptyStateView(
            iconName: "magnifyingglass",
            message: "No Results",
            description: "No items found for \"\(searchQuery)\""
        )
    }
    
    /// Empty state for when favorites filter returns no results
    /// - Returns: Configured empty state view
    static func noFavorites() -> EmptyStateView {
        EmptyStateView(
            iconName: "heart",
            message: "No Favorites",
            description: "Mark items as favorites to see them here"
        )
    }
    
    /// Empty state for when a chain is selected but has no content
    /// - Returns: Configured empty state view
    static func selectChain() -> EmptyStateView {
        EmptyStateView(
            iconName: "sidebar.leading",
            message: "Select a Chain",
            description: "Choose a chain from the list to view its notes"
        )
    }
    
    /// Empty state for loading content
    /// - Returns: Configured empty state view
    static func loading() -> EmptyStateView {
        EmptyStateView(
            iconName: "hourglass",
            message: "Loading...",
            description: "Please wait while content is being loaded"
        )
    }
    
    /// Empty state for error situations
    /// - Parameters:
    ///   - message: Error message
    ///   - onRetry: Optional retry action
    /// - Returns: Configured empty state view
    static func error(message: String, onRetry: (() -> Void)? = nil) -> EmptyStateView {
        EmptyStateView(
            iconName: "exclamationmark.triangle",
            message: "Error",
            description: message,
            actionButton: onRetry.map { retry in
                ActionButtonConfig(
                    title: "Try Again",
                    iconName: "arrow.clockwise",
                    action: retry
                )
            }
        )
    }
}

// MARK: - Preview

#Preview("Empty State Views") {
    VStack(spacing: 20) {
        EmptyStateView.noTags(onCreateTag: {})
            .frame(height: 200)
        
        Divider()
        
        EmptyStateView.noSearchResults(for: "test query")
            .frame(height: 200)
        
        Divider()
        
        EmptyStateView.error(message: "Failed to load data", onRetry: {})
            .frame(height: 200)
    }
    .padding()
}
