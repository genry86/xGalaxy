import SwiftUI
import SwiftData
import Combine

/// Manager class handling all database operations for SwiftData persistence on MainActor
@MainActor
class DatabaseManager: ObservableObject {
    
    // MARK: - Properties
    
    /// Thread-safe database actor handling core operations
    private let databaseActor: DatabaseActor
    
    // MARK: - Singleton
    
    static let shared = DatabaseManager()
    
    // MARK: - Initialization
    
    private init() {
        do {
            self.databaseActor = try DatabaseActor.create()
        } catch {
            fatalError("Failed to initialize database: \(error)")
        }
    }
    
    // MARK: - Container Access
    
    /// Get the model container for SwiftUI environment
    /// - Returns: ModelContainer instance
    func getContainer()  -> ModelContainer {
        return databaseActor.getContainer()
    }
    
    // MARK: - Generic CRUD Operations
    
    /// Insert a new model object
    /// - Parameter object: Object to insert
    /// - Throws: Database save error
    func insert<T: PersistentModel>(_ object: T) async throws {
        try await databaseActor.insert(object)
    }
    
    /// Delete a model object
    /// - Parameter object: Object to delete
    /// - Throws: Database save error
    func delete<T: PersistentModel>(_ object: T) async throws {
        try await databaseActor.delete(object)
    }
    
    /// Fetch objects with optional predicate and sort descriptors
    /// - Parameters:
    ///   - predicate: Optional predicate for filtering
    ///   - sortBy: Sort descriptors for ordering
    /// - Returns: Array of fetched objects
    /// - Throws: Database fetch error
    func fetch<T: PersistentModel>(
        _ type: T.Type,
        predicate: Predicate<T>? = nil,
        sortBy: [SortDescriptor<T>] = []
    ) async throws -> [T] {
        return try await databaseActor.fetch(type, predicate: predicate, sortBy: sortBy)
    }
    
    // MARK: - Tag Operations
    
    /// Create a new tag
    /// - Parameters:
    ///   - name: Tag name
    ///   - color: Optional tag color
    ///   - isFavorite: Whether tag is marked as favorite
    /// - Returns: Created tag
    /// - Throws: Database save error
    func createTag(name: String, color: Color? = nil, isFavorite: Bool = false) async throws -> Tag {
        return try await databaseActor.createTag(name: name, color: color, isFavorite: isFavorite)
    }
    
    /// Fetch all tags with optional filtering and sorting
    /// - Parameters:
    ///   - searchQuery: Optional search query for tag names
    ///   - showOnlyFavorites: Whether to show only favorite tags
    ///   - sortOrder: Sort order preference
    /// - Returns: Array of filtered and sorted tags
    /// - Throws: Database fetch error
    func fetchTags(
        searchQuery: String = "",
        showOnlyFavorites: Bool = false,
        sortOrder: Constants.SortOrder = .updatedDateDescending
    ) async throws -> [Tag] {
        return try await databaseActor.fetchTags(
            searchQuery: searchQuery,
            showOnlyFavorites: showOnlyFavorites,
            sortOrder: sortOrder
        )
    }
    
    /// Toggle favorite status of a tag
    /// - Parameter tag: Tag to toggle favorite status
    /// - Throws: Database save error
    func toggleTagFavorite(_ tag: Tag) async throws {
        try await databaseActor.toggleTagFavorite(tag)
    }
    
    /// Delete a tag and remove its associations
    /// - Parameter tag: Tag to delete
    /// - Throws: Database save error
    func deleteTag(_ tag: Tag) async throws {
        try await databaseActor.deleteTag(tag)
    }
    
    // MARK: - Chain Operations
    
    /// Create a new chain
    /// - Parameters:
    ///   - name: Chain name
    ///   - description: Chain description
    ///   - iconName: Optional icon name
    ///   - isFavorite: Whether chain is marked as favorite
    /// - Returns: Created chain
    /// - Throws: Database save error
    func createChain(name: String, description: String = "", iconName: String? = nil, isFavorite: Bool = false) async throws -> Chain {
        return try await databaseActor.createChain(name: name, description: description, iconName: iconName, isFavorite: isFavorite)
    }
    
    /// Fetch chains with optional filtering and sorting
    /// - Parameters:
    ///   - searchQuery: Optional search query for chain names
    ///   - selectedTag: Optional tag filter
    ///   - showOnlyFavorites: Whether to show only favorite chains
    ///   - sortOrder: Sort order preference
    /// - Returns: Array of filtered and sorted chains
    /// - Throws: Database fetch error
    func fetchChains(
        searchQuery: String = "",
        selectedTag: Tag? = nil,
        showOnlyFavorites: Bool = false,
        sortOrder: Constants.SortOrder = .updatedDateDescending
    ) async throws -> [Chain] {
        return try await databaseActor.fetchChains(
            searchQuery: searchQuery,
            selectedTag: selectedTag,
            showOnlyFavorites: showOnlyFavorites,
            sortOrder: sortOrder
        )
    }
    
    /// Toggle favorite status of a chain
    /// - Parameter chain: Chain to toggle favorite status
    /// - Throws: Database save error
    func toggleChainFavorite(_ chain: Chain) async throws {
        try await databaseActor.toggleChainFavorite(chain)
    }
    
    /// Update an existing chain with new information and tags
    /// - Parameters:
    ///   - chain: Chain to update
    ///   - name: New name
    ///   - description: New description
    ///   - iconName: New icon name
    ///   - tags: New tags to assign
    ///   - isFavorite: New favorite status
    /// - Throws: Database save error
    func updateChain(_ chain: Chain, name: String, description: String, iconName: String?, tags: [Tag], isFavorite: Bool) async throws {
        try await databaseActor.updateChain(chain, name: name, description: description, iconName: iconName, tags: tags, isFavorite: isFavorite)
    }
    
    /// Add tags to a newly created chain
    /// - Parameters:
    ///   - chain: Chain to add tags to
    ///   - tags: Tags to add
    /// - Throws: Database save error
    func addTagsToChain(_ chain: Chain, tags: [Tag]) async throws {
        try await databaseActor.addTagsToChain(chain, tags: tags)
    }
    
    /// Delete a chain and all its notes
    /// - Parameter chain: Chain to delete
    /// - Throws: Database save error
    func deleteChain(_ chain: Chain) async throws {
        try await databaseActor.deleteChain(chain)
    }
    
    // MARK: - Note Operations
    
    /// Create a new note
    /// - Parameters:
    ///   - type: Note type
    ///   - content: Note content
    ///   - metadata: Optional metadata
    ///   - chain: Parent chain
    ///   - insertIndex: Position to insert the note
    /// - Returns: Created note
    /// - Throws: Database save error
    func createNote(
        type: Constants.NoteType,
        content: String = "",
        metadata: [String: Any]? = nil,
        in chain: Chain,
        at insertIndex: Int? = nil
    ) async throws -> Note {
        return try await databaseActor.createNote(
            type: type,
            content: content,
            metadata: metadata,
            in: chain,
            at: insertIndex
        )
    }
    
    /// Fetch notes for a specific chain with optional filtering
    /// - Parameters:
    ///   - chain: Parent chain
    ///   - searchQuery: Optional search query
    ///   - showOnlyFavorites: Whether to show only favorite notes
    /// - Returns: Array of filtered and sorted notes
    /// - Throws: Database fetch error
    func fetchNotes(
        for chain: Chain,
        searchQuery: String = "",
        showOnlyFavorites: Bool = false
    ) async throws -> [Note] {
        return try await databaseActor.fetchNotes(
            for: chain,
            searchQuery: searchQuery,
            showOnlyFavorites: showOnlyFavorites
        )
    }
    
    /// Toggle favorite status of a note
    /// - Parameter note: Note to toggle favorite status
    /// - Throws: Database save error
    func toggleNoteFavorite(_ note: Note) async throws {
        try await databaseActor.toggleNoteFavorite(note)
    }
    
    /// Delete a note and reorder remaining notes
    /// - Parameter note: Note to delete
    /// - Throws: Database save error
    func deleteNote(_ note: Note) async throws {
        try await databaseActor.deleteNote(note)
    }
}
