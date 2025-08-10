import SwiftUI

/// Reusable search bar component with consistent styling and functionality
struct SearchBar: View {
    
    // MARK: - Properties
    
    /// Search query binding
    @Binding var searchText: String
    
    /// Placeholder text for the search field
    let placeholder: String
    
    /// Optional action to perform when search changes
    let onSearchChanged: ((String) -> Void)?
    
    /// Focus state for the search field
    @FocusState private var isSearchFieldFocused: Bool
    
    // MARK: - Initialization
    
    /// Initialize search bar
    /// - Parameters:
    ///   - searchText: Binding to search text
    ///   - placeholder: Placeholder text
    ///   - onSearchChanged: Optional callback for search changes
    init(
        searchText: Binding<String>,
        placeholder: String = "Search...",
        onSearchChanged: ((String) -> Void)? = nil
    ) {
        self._searchText = searchText
        self.placeholder = placeholder
        self.onSearchChanged = onSearchChanged
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack {
            // Search icon
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .font(.system(size: 14))
            
            // Search text field
            TextField(placeholder, text: $searchText)
                .textFieldStyle(.plain)
                .focused($isSearchFieldFocused)
                .font(.system(size: 13))
                .onChange(of: searchText) { _, newValue in
                    onSearchChanged?(newValue)
                }
                .onSubmit {
                    onSearchChanged?(searchText)
                }
            
            // Clear button (appears when there's text)
            if !searchText.isEmpty {
                Button(action: clearSearch) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color(.separatorColor), lineWidth: 0.5)
        )
    }
    
    // MARK: - Private Methods
    
    /// Clear search text and focus
    private func clearSearch() {
        searchText = ""
        isSearchFieldFocused = false
        onSearchChanged?("")
    }
}

/// Search bar with filtering options
struct FilterableSearchBar: View {
    
    // MARK: - Properties
    
    /// Search query binding
    @Binding var searchText: String
    
    /// Show favorites only binding
    @Binding var showOnlyFavorites: Bool
    
    /// Placeholder text for the search field
    let placeholder: String
    
    /// Optional action to perform when search changes
    let onSearchChanged: ((String) -> Void)?
    
    /// Optional action to perform when filter changes
    let onFilterChanged: ((Bool) -> Void)?
    
    // MARK: - Initialization
    
    /// Initialize filterable search bar
    /// - Parameters:
    ///   - searchText: Binding to search text
    ///   - showOnlyFavorites: Binding to favorites filter
    ///   - placeholder: Placeholder text
    ///   - onSearchChanged: Optional callback for search changes
    ///   - onFilterChanged: Optional callback for filter changes
    init(
        searchText: Binding<String>,
        showOnlyFavorites: Binding<Bool>,
        placeholder: String = "Search...",
        onSearchChanged: ((String) -> Void)? = nil,
        onFilterChanged: ((Bool) -> Void)? = nil
    ) {
        self._searchText = searchText
        self._showOnlyFavorites = showOnlyFavorites
        self.placeholder = placeholder
        self.onSearchChanged = onSearchChanged
        self.onFilterChanged = onFilterChanged
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack {
            // Main search bar
            SearchBar(
                searchText: $searchText,
                placeholder: placeholder,
                onSearchChanged: onSearchChanged
            )
            
            // Favorites filter button
            Button(action: toggleFavoritesFilter) {
                Image(systemName: showOnlyFavorites ? "heart.fill" : "heart")
                    .foregroundStyle(showOnlyFavorites ? Constants.Colors.favoriteColor : .secondary)
                    .font(.system(size: 14))
            }
            .buttonStyle(.plain)
            .help("Show only favorites")
        }
    }
    
    // MARK: - Private Methods
    
    /// Toggle favorites filter
    private func toggleFavoritesFilter() {
        showOnlyFavorites.toggle()
        onFilterChanged?(showOnlyFavorites)
    }
}

// MARK: - Preview

#Preview("Search Bar") {
    VStack(spacing: 16) {
        SearchBar(
            searchText: .constant(""),
            placeholder: "Search tags..."
        )
        
        SearchBar(
            searchText: .constant("Sample search"),
            placeholder: "Search chains..."
        )
        
        FilterableSearchBar(
            searchText: .constant(""),
            showOnlyFavorites: .constant(false),
            placeholder: "Search notes..."
        )
        
        FilterableSearchBar(
            searchText: .constant("Test query"),
            showOnlyFavorites: .constant(true),
            placeholder: "Search everything..."
        )
    }
    .padding()
    .frame(width: 300)
}
