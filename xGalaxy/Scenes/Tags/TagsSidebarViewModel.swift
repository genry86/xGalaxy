import SwiftUI
import Combine

/// ViewModel for managing tags in the sidebar
@MainActor
class TagsSidebarViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Array of tags to display
    @Published var tags: [Tag] = []
    
    /// Search query for filtering tags
    @Published var searchQuery = ""
    
    /// Show only favorite tags
    @Published var showOnlyFavorites = false
    
    /// Currently selected tag
    @Published var selectedTag: Tag?
    
    /// Loading state
    @Published var isLoading = false
    
    /// Error message if any
    @Published var errorMessage: String?
    
    /// Show tag manager sheet
    @Published var showTagManager = false
    
    /// Tag being edited (nil for new tag)
    @Published var editingTag: Tag?
    
    // MARK: - Private Properties
    
    /// Database manager reference
    private let databaseManager: DatabaseManager
    
    /// App session reference
    private let appSession: AppSession
    
    /// Cancellable subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    /// Initialize tags view model
    /// - Parameters:
    ///   - databaseManager: Database manager instance
    ///   - appSession: App session instance
    init(databaseManager: DatabaseManager, appSession: AppSession) {
        self.databaseManager = databaseManager
        self.appSession = appSession
        setupBindings()
        loadTags()
    }
    convenience init() {
        self.init(databaseManager: DatabaseManager.shared, appSession: AppSession.shared)
    }
    
    // MARK: - Public Methods
    
    /// Refresh tags from database
    func refreshTags() {
        loadTags()
    }
    
    /// Select a tag
    /// - Parameter tag: Tag to select (nil to deselect)
    func selectTag(_ tag: Tag?) {
        selectedTag = tag
        appSession.selectTag(tag)
    }
    
    /// Create a new tag
    func createNewTag() {
        editingTag = nil
        showTagManager = true
    }
    
    /// Edit an existing tag
    /// - Parameter tag: Tag to edit
    func editTag(_ tag: Tag) {
        editingTag = tag
        showTagManager = true
    }
    
    /// Save tag (create or update)
    /// - Parameters:
    ///   - name: Tag name
    ///   - color: Tag color
    ///   - isFavorite: Whether tag is favorite
    func saveTag(name: String, color: Color, isFavorite: Bool) {
        guard name.isNotEmptyTrimmed else {
            errorMessage = "Tag name cannot be empty"
            return
        }
        
        Task {
            do {
                if let editingTag = editingTag {
                    // Update existing tag
                    editingTag.updateName(name)
                    editingTag.color = color
                    if editingTag.isFavorite != isFavorite {
                        editingTag.toggleFavorite()
                    }
                } else {
                    // Create new tag
                    _ = try await databaseManager.createTag(name: name, color: color, isFavorite: isFavorite)
                }
                
                await MainActor.run {
                    self.showTagManager = false
                    self.editingTag = nil
                    self.loadTags()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to save tag: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Delete a tag
    /// - Parameter tag: Tag to delete
    func deleteTag(_ tag: Tag) {
        print("🗑️ TagsSidebarViewModel: Attempting to delete tag '\(tag.name)' with ID: \(tag.id)")
        
        Task {
            do {
                try await databaseManager.deleteTag(tag)
                print("✅ TagsSidebarViewModel: Successfully deleted tag '\(tag.name)'")
                
                await MainActor.run {
                    // Deselect if this was the selected tag
                    if selectedTag?.id == tag.id {
                        self.selectTag(nil)
                    }
                    self.loadTags()
                }
            } catch {
                print("❌ TagsSidebarViewModel: Failed to delete tag '\(tag.name)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to delete tag '\(tag.name)': \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Toggle favorite status of a tag
    /// - Parameter tag: Tag to toggle
    func toggleTagFavorite(_ tag: Tag) {
        print("⭐ TagsSidebarViewModel: Toggling favorite for tag '\(tag.name)' to \(!tag.isFavorite)")
        
        Task {
            do {
                try await databaseManager.toggleTagFavorite(tag)
                print("✅ TagsSidebarViewModel: Successfully toggled favorite for tag '\(tag.name)'")
                
                await MainActor.run {
                    self.loadTags()
                }
            } catch {
                print("❌ TagsSidebarViewModel: Failed to toggle favorite for tag '\(tag.name)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to update tag favorite status: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Clear error message
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    /// Setup reactive bindings
    private func setupBindings() {
        // Observe search query changes
        $searchQuery
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.loadTags()
            }
            .store(in: &cancellables)
        
        // Observe favorites filter changes
        $showOnlyFavorites
            .sink { [weak self] _ in
                self?.loadTags()
            }
            .store(in: &cancellables)
        
        // Observe app session changes
        appSession.$showOnlyFavorites
            .sink { [weak self] showFavorites in
                if self?.showOnlyFavorites != showFavorites {
                    self?.showOnlyFavorites = showFavorites
                }
            }
            .store(in: &cancellables)
        
        appSession.$sortOrder
            .sink { [weak self] _ in
                self?.loadTags()
            }
            .store(in: &cancellables)
        
        appSession.$globalSearchQuery
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] globalQuery in
                if !globalQuery.isEmpty && self?.searchQuery != globalQuery {
                    self?.searchQuery = globalQuery
                }
            }
            .store(in: &cancellables)
    }
    
    /// Load tags from database with current filters
    private func loadTags() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedTags = try await databaseManager.fetchTags(
                    searchQuery: searchQuery,
                    showOnlyFavorites: showOnlyFavorites,
                    sortOrder: appSession.sortOrder
                )
                
                await MainActor.run {
                    self.tags = fetchedTags
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to load tags: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}
