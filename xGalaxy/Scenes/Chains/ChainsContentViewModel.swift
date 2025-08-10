import SwiftUI
import Combine

/// ViewModel for managing chains in the content panel
@MainActor
class ChainsContentViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Array of chains to display
    @Published var chains: [Chain] = []
    
    /// Search query for filtering chains
    @Published var searchQuery = ""
    
    /// Show only favorite chains
    @Published var showOnlyFavorites = false
    
    /// Currently selected chain
    @Published var selectedChain: Chain?
    
    /// Currently selected tag filter
    @Published var selectedTag: Tag?
    
    /// Loading state
    @Published var isLoading = false
    
    /// Error message if any
    @Published var errorMessage: String?
    
    /// Show chain manager sheet
    @Published var showChainManager = false
    
    /// Chain being edited (nil for new chain)
    @Published var editingChain: Chain?
    
    // MARK: - Private Properties
    
    /// Database manager reference
    private let databaseManager: DatabaseManager
    
    /// App session reference
    private let appSession: AppSession
    
    /// Cancellable subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    /// Initialize chains view model
    /// - Parameters:
    ///   - databaseManager: Database manager instance
    ///   - appSession: App session instance
    init(databaseManager: DatabaseManager, appSession: AppSession) {
        self.databaseManager = databaseManager
        self.appSession = appSession
        setupBindings()
        loadChains()
    }
    convenience init() {
        self.init(databaseManager: DatabaseManager.shared, appSession: AppSession.shared)
    }
    
    // MARK: - Public Methods
    
    /// Refresh chains from database
    func refreshChains() {
        loadChains()
    }
    
    /// Select a chain
    /// - Parameter chain: Chain to select (nil to deselect)
    func selectChain(_ chain: Chain?) {
        selectedChain = chain
        appSession.selectChain(chain)
    }
    
    /// Create a new chain
    func createNewChain() {
        editingChain = nil
        showChainManager = true
    }
    
    /// Edit an existing chain
    /// - Parameter chain: Chain to edit
    func editChain(_ chain: Chain) {
        editingChain = chain
        showChainManager = true
    }
    
    /// Save chain (create or update)
    /// - Parameters:
    ///   - name: Chain name
    ///   - description: Chain description
    ///   - iconName: Optional icon name
    ///   - tags: Associated tags
    ///   - isFavorite: Whether chain is favorite
    func saveChain(name: String, description: String, iconName: String?, tags: [Tag], isFavorite: Bool) {
        guard name.isNotEmptyTrimmed else {
            errorMessage = "Chain name cannot be empty"
            return
        }
        
        print("💾 ChainsContentViewModel: Saving chain '\(name)' with \(tags.count) tags: \(tags.map { $0.name }.joined(separator: ", "))")
        
        Task {
            do {
                if let editingChain = editingChain {
                    // Update existing chain using thread-safe method
                    try await databaseManager.updateChain(
                        editingChain,
                        name: name,
                        description: description,
                        iconName: iconName,
                        tags: tags,
                        isFavorite: isFavorite
                    )
                    print("✅ ChainsContentViewModel: Successfully updated chain '\(name)'")
                } else {
                    // Create new chain
                    let newChain = try await databaseManager.createChain(
                        name: name,
                        description: description,
                        iconName: iconName,
                        isFavorite: isFavorite
                    )
                    
                    // Add tags using thread-safe method
                    if !tags.isEmpty {
                        try await databaseManager.addTagsToChain(newChain, tags: tags)
                    }
                    print("✅ ChainsContentViewModel: Successfully created chain '\(name)' with tags")
                }
                
                await MainActor.run {
                    self.showChainManager = false
                    self.editingChain = nil
                    self.loadChains()
                }
            } catch {
                print("❌ ChainsContentViewModel: Failed to save chain '\(name)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to save chain: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Delete a chain
    /// - Parameter chain: Chain to delete
    func deleteChain(_ chain: Chain) {
        print("🗑️ ChainsContentViewModel: Attempting to delete chain '\(chain.name)' with ID: \(chain.id)")
        
        Task {
            do {
                try await databaseManager.deleteChain(chain)
                print("✅ ChainsContentViewModel: Successfully deleted chain '\(chain.name)'")
                
                await MainActor.run {
                    // Deselect if this was the selected chain
                    if selectedChain?.id == chain.id {
                        self.selectChain(nil)
                    }
                    self.loadChains()
                }
            } catch {
                print("❌ ChainsContentViewModel: Failed to delete chain '\(chain.name)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to delete chain '\(chain.name)': \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Toggle favorite status of a chain
    /// - Parameter chain: Chain to toggle
    func toggleChainFavorite(_ chain: Chain) {
        print("⭐ ChainsContentViewModel: Toggling favorite for chain '\(chain.name)' to \(!chain.isFavorite)")
        
        Task {
            do {
                try await databaseManager.toggleChainFavorite(chain)
                print("✅ ChainsContentViewModel: Successfully toggled favorite for chain '\(chain.name)'")
                
                await MainActor.run {
                    self.loadChains()
                }
            } catch {
                print("❌ ChainsContentViewModel: Failed to toggle favorite for chain '\(chain.name)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to update chain favorite status: \(error.localizedDescription)"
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
                self?.loadChains()
            }
            .store(in: &cancellables)
        
        // Observe favorites filter changes
        $showOnlyFavorites
            .sink { [weak self] _ in
                self?.loadChains()
            }
            .store(in: &cancellables)
        
        // Observe app session changes
        appSession.$selectedTag
            .sink { [weak self] selectedTag in
                self?.selectedTag = selectedTag
                self?.loadChains()
            }
            .store(in: &cancellables)
        
        appSession.$selectedChain
            .sink { [weak self] selectedChain in
                if self?.selectedChain?.id != selectedChain?.id {
                    self?.selectedChain = selectedChain
                }
            }
            .store(in: &cancellables)
        
        appSession.$showOnlyFavorites
            .sink { [weak self] showFavorites in
                if self?.showOnlyFavorites != showFavorites {
                    self?.showOnlyFavorites = showFavorites
                }
            }
            .store(in: &cancellables)
        
        appSession.$sortOrder
            .sink { [weak self] _ in
                self?.loadChains()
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
    
    /// Load chains from database with current filters
    private func loadChains() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedChains = try await databaseManager.fetchChains(
                    searchQuery: searchQuery,
                    selectedTag: selectedTag,
                    showOnlyFavorites: showOnlyFavorites,
                    sortOrder: appSession.sortOrder
                )
                
                await MainActor.run {
                    self.chains = fetchedChains
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to load chains: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}
