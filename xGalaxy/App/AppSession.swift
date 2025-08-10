import SwiftUI
import Combine

/// Global app session managing shared state across the application
@MainActor
class AppSession: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Currently selected tag for filtering chains
    @Published var selectedTag: Tag?
    
    /// Currently selected chain for displaying notes
    @Published var selectedChain: Chain?
    
    /// Global search query across all sections
    @Published var globalSearchQuery = ""
    
    /// Current sort order preference
    @Published var sortOrder: Constants.SortOrder = .updatedDateDescending
    
    /// Show only favorite items flag
    @Published var showOnlyFavorites = false
    
    /// Image preview enabled in notes
    @Published var enableImagePreview = true
    
    /// URL content caching enabled
    @Published var enableURLCaching = true
    
    /// Auto-refresh URL content
    @Published var autoRefreshURLContent = false
    
    // MARK: - Private Properties
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Singleton
    
    static let shared = AppSession()
    
    private init() {
        setupBindings()
        loadSettings()
    }
    
    // MARK: - Public Methods
    
    /// Select a tag and clear current chain selection
    /// - Parameter tag: Tag to select, nil to clear selection
    func selectTag(_ tag: Tag?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.selectedTag = tag
            self.selectedChain = nil
        }
    }
    
    /// Select a chain for viewing notes
    /// - Parameter chain: Chain to select, nil to clear selection
    func selectChain(_ chain: Chain?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.selectedChain = chain
        }
    }
    
    /// Clear all selections
    func clearSelections() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.selectedTag = nil
            self.selectedChain = nil
        }
    }
    
    /// Toggle favorite filter
    func toggleFavoriteFilter() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.showOnlyFavorites.toggle()
        }
    }
    
    /// Update sort order
    /// - Parameter sortOrder: New sort order
    func updateSortOrder(_ sortOrder: Constants.SortOrder) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.sortOrder = sortOrder
            self.saveSettings()
        }
    }
    
    /// Reset all settings to defaults
    func resetSettings() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.sortOrder = .updatedDateDescending
            self.showOnlyFavorites = false
            self.enableURLCaching = true
            self.enableImagePreview = true
            self.autoRefreshURLContent = false
            self.saveSettings()
        }
    }
    
    // MARK: - Private Methods
    
    /// Setup reactive bindings for property changes
    private func setupBindings() {
        // Save settings when preferences change
        Publishers.CombineLatest4(
            $enableURLCaching,
            $enableImagePreview,
            $autoRefreshURLContent,
            $sortOrder
        )
        .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.saveSettings()
        }
        .store(in: &cancellables)
    }
    
    /// Load settings from UserDefaults
    private func loadSettings() {
        let defaults = UserDefaults.standard
        
        if let sortOrderRaw = defaults.object(forKey: "AppSession.sortOrder") as? String,
           let sortOrder = Constants.SortOrder(rawValue: sortOrderRaw) {
            self.sortOrder = sortOrder
        }
        
        self.showOnlyFavorites = defaults.bool(forKey: "AppSession.showOnlyFavorites")
        self.enableURLCaching = defaults.object(forKey: "AppSession.enableURLCaching") as? Bool ?? true
        self.enableImagePreview = defaults.object(forKey: "AppSession.enableImagePreview") as? Bool ?? true
        self.autoRefreshURLContent = defaults.bool(forKey: "AppSession.autoRefreshURLContent")
    }
    
    /// Save settings to UserDefaults
    private func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(sortOrder.rawValue, forKey: "AppSession.sortOrder")
        defaults.set(showOnlyFavorites, forKey: "AppSession.showOnlyFavorites")
        defaults.set(enableURLCaching, forKey: "AppSession.enableURLCaching")
        defaults.set(enableImagePreview, forKey: "AppSession.enableImagePreview")
        defaults.set(autoRefreshURLContent, forKey: "AppSession.autoRefreshURLContent")
    }
}
