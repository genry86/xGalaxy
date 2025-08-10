import SwiftUI
import SwiftData
import Combine

/// Database-specific error types
enum DatabaseError: LocalizedError {
    case objectNotFound(String)
    case invalidOperation(String)
    
    var errorDescription: String? {
        switch self {
        case .objectNotFound(let message):
            return "Object not found: \(message)"
        case .invalidOperation(let message):
            return "Invalid operation: \(message)"
        }
    }
}

/// Thread-safe actor handling all database operations for SwiftData persistence
actor DatabaseActor {
    
    // MARK: - Properties
    
    /// SwiftData model container
    private let container: ModelContainer
    
    // MARK: - Initialization
    
    /// Initialize database actor with container
    /// - Parameter container: SwiftData model container
    init(container: ModelContainer) {
        self.container = container
    }
    
    /// Create database actor with default configuration
    /// - Throws: Database initialization error
    static func create() throws -> DatabaseActor {
        let schema = Schema([Tag.self, Chain.self, Note.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return DatabaseActor(container: container)
    }
    
    // MARK: - Container Access
    
    /// Get the model container for SwiftUI environment
    /// - Returns: ModelContainer instance
    nonisolated func getContainer() -> ModelContainer {
        return container
    }
    
    // MARK: - Generic CRUD Operations
    
    /// Insert a new model object
    /// - Parameter object: Object to insert
    /// - Throws: Database save error
    func insert<T: PersistentModel>(_ object: T) throws {
        let context = ModelContext(container)
        context.insert(object)
        try context.save()
    }
    
    /// Delete a model object
    /// - Parameter object: Object to delete
    /// - Throws: Database save error
    func delete<T: PersistentModel>(_ object: T) throws {
        let context = ModelContext(container)
        context.delete(object)
        try context.save()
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
    ) throws -> [T] {
        let context = ModelContext(container)
        let descriptor = FetchDescriptor<T>(predicate: predicate, sortBy: sortBy)
        return try context.fetch(descriptor)
    }
    
    /// Update an object with a closure
    /// - Parameters:
    ///   - object: Object to update
    ///   - updates: Closure to perform updates
    /// - Throws: Database save error
    func update<T: PersistentModel>(_ object: T, updates: (T) -> Void) throws {
        let context = ModelContext(container)
        updates(object)
        try context.save()
    }
    
    // MARK: - Tag Operations
    
    /// Create a new tag
    /// - Parameters:
    ///   - name: Tag name
    ///   - color: Optional tag color
    ///   - isFavorite: Whether tag is marked as favorite
    /// - Returns: Created tag
    /// - Throws: Database save error
    func createTag(name: String, color: Color? = nil, isFavorite: Bool = false) throws -> Tag {
        let context = ModelContext(container)
        let tag = Tag(name: name, color: color, isFavorite: isFavorite)
        context.insert(tag)
        try context.save()
        return tag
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
    ) throws -> [Tag] {
        let context = ModelContext(container)
        
        // Fetch all tags first, then filter in memory since SwiftData predicates are limited
        let sortDescriptors = createTagSortDescriptors(for: sortOrder)
        let descriptor = FetchDescriptor<Tag>(sortBy: sortDescriptors)
        let allTags = try context.fetch(descriptor)
        
        var filteredTags = allTags
        
        // Apply search filter
        if !searchQuery.isEmpty {
            let query = searchQuery.lowercased()
            filteredTags = filteredTags.filter { tag in
                tag.name.lowercased().contains(query)
            }
        }
        
        // Apply favorite filter
        if showOnlyFavorites {
            filteredTags = filteredTags.filter { tag in
                tag.isFavorite
            }
        }
        
        return filteredTags
    }
    
    /// Toggle favorite status of a tag
    /// - Parameter tag: Tag to toggle favorite status
    /// - Throws: Database save error
    func toggleTagFavorite(_ tag: Tag) throws {
        let context = ModelContext(container)
        
        // Fetch the tag in this context
        let tagId = tag.id
        let tagDescriptor = FetchDescriptor<Tag>(predicate: #Predicate<Tag> { t in t.id == tagId })
        guard let contextTag = try context.fetch(tagDescriptor).first else {
            throw DatabaseError.objectNotFound("Tag not found in context")
        }
        
        // Toggle favorite status
        contextTag.toggleFavorite()
        try context.save()
    }
    
    /// Delete a tag and remove its associations
    /// - Parameter tag: Tag to delete
    /// - Throws: Database save error
    func deleteTag(_ tag: Tag) throws {
        let context = ModelContext(container)
        
        // Fetch the tag in this context to ensure we can modify relationships
        let tagId = tag.id
        let tagDescriptor = FetchDescriptor<Tag>(predicate: #Predicate<Tag> { t in t.id == tagId })
        guard let contextTag = try context.fetch(tagDescriptor).first else {
            throw DatabaseError.objectNotFound("Tag not found in context")
        }
        
        // SwiftData will handle many-to-many relationship cleanup automatically with deleteRule: .nullify
        // Just delete the tag and let SwiftData handle the rest
        context.delete(contextTag)
        try context.save()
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
    func createChain(name: String, description: String = "", iconName: String? = nil, isFavorite: Bool = false) throws -> Chain {
        let context = ModelContext(container)
        let chain = Chain(name: name, description: description, iconName: iconName, isFavorite: isFavorite)
        context.insert(chain)
        try context.save()
        return chain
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
    ) throws -> [Chain] {
        let context = ModelContext(container)
        
        // Fetch all chains first, then filter in memory since SwiftData predicates are limited
        let sortDescriptors = createChainSortDescriptors(for: sortOrder)
        let descriptor = FetchDescriptor<Chain>(sortBy: sortDescriptors)
        let allChains = try context.fetch(descriptor)
        
        var filteredChains = allChains
        
        // Apply search filter
        if !searchQuery.isEmpty {
            let query = searchQuery.lowercased()
            filteredChains = filteredChains.filter { chain in
                chain.name.lowercased().contains(query) ||
                chain.chainDescription.lowercased().contains(query)
            }
        }
        
        // Apply tag filter
        if let selectedTag = selectedTag {
            filteredChains = filteredChains.filter { chain in
                chain.tags.contains { $0.id == selectedTag.id }
            }
        }
        
        // Apply favorite filter
        if showOnlyFavorites {
            filteredChains = filteredChains.filter { chain in
                chain.isFavorite
            }
        }
        
        return filteredChains
    }
    
    /// Toggle favorite status of a chain
    /// - Parameter chain: Chain to toggle favorite status
    /// - Throws: Database save error
    func toggleChainFavorite(_ chain: Chain) throws {
        let context = ModelContext(container)
        
        // Fetch the chain in this context
        let chainId = chain.id
        let chainDescriptor = FetchDescriptor<Chain>(predicate: #Predicate<Chain> { c in c.id == chainId })
        guard let contextChain = try context.fetch(chainDescriptor).first else {
            throw DatabaseError.objectNotFound("Chain not found in context")
        }
        
        // Toggle favorite status
        contextChain.toggleFavorite()
        try context.save()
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
    func updateChain(_ chain: Chain, name: String, description: String, iconName: String?, tags: [Tag], isFavorite: Bool) throws {
        let context = ModelContext(container)
        
        // Fetch the chain in this context
        let chainId = chain.id
        let chainDescriptor = FetchDescriptor<Chain>(predicate: #Predicate<Chain> { c in c.id == chainId })
        guard let contextChain = try context.fetch(chainDescriptor).first else {
            throw DatabaseError.objectNotFound("Chain not found in context")
        }
        
        // Update basic info
        contextChain.updateInfo(name: name, description: description, iconName: iconName)
        if contextChain.isFavorite != isFavorite {
            contextChain.toggleFavorite()
        }
        
        // Clear existing tags and add new ones
        contextChain.clearTags()
        for tag in tags {
            // Fetch each tag in this context
            let tagId = tag.id
            let tagDescriptor = FetchDescriptor<Tag>(predicate: #Predicate<Tag> { t in t.id == tagId })
            if let contextTag = try context.fetch(tagDescriptor).first {
                contextChain.addTag(contextTag)
            }
        }
        
        try context.save()
    }
    
    /// Add tags to a newly created chain
    /// - Parameters:
    ///   - chain: Chain to add tags to
    ///   - tags: Tags to add
    /// - Throws: Database save error
    func addTagsToChain(_ chain: Chain, tags: [Tag]) throws {
        let context = ModelContext(container)
        
        // Fetch the chain in this context
        let chainId = chain.id
        let chainDescriptor = FetchDescriptor<Chain>(predicate: #Predicate<Chain> { c in c.id == chainId })
        guard let contextChain = try context.fetch(chainDescriptor).first else {
            throw DatabaseError.objectNotFound("Chain not found in context")
        }
        
        // Add tags
        for tag in tags {
            // Fetch each tag in this context
            let tagId = tag.id
            let tagDescriptor = FetchDescriptor<Tag>(predicate: #Predicate<Tag> { t in t.id == tagId })
            if let contextTag = try context.fetch(tagDescriptor).first {
                contextChain.addTag(contextTag)
            }
        }
        
        try context.save()
    }
    
    /// Delete a chain and all its notes
    /// - Parameter chain: Chain to delete
    /// - Throws: Database save error
    func deleteChain(_ chain: Chain) throws {
        let context = ModelContext(container)
        
        // Fetch the chain in this context to ensure we can modify relationships
        let chainId = chain.id
        let chainDescriptor = FetchDescriptor<Chain>(predicate: #Predicate<Chain> { c in c.id == chainId })
        guard let contextChain = try context.fetch(chainDescriptor).first else {
            throw DatabaseError.objectNotFound("Chain not found in context")
        }
        
        // SwiftData will handle:
        // - Notes deletion automatically with deleteRule: .cascade
        // - Tag relationship cleanup automatically with deleteRule: .nullify
        // Just delete the chain and let SwiftData handle the rest
        context.delete(contextChain)
        try context.save()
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
    ) throws -> Note {
        let context = ModelContext(container)
        
        let orderIndex = insertIndex ?? chain.notes.count
        let note = Note(type: type, content: content, metadata: metadata, orderIndex: orderIndex)
        
        context.insert(note)
        chain.addNote(note)
        
        // Reorder notes if inserted at specific index
        reorderNotesAfterInsertion(in: chain, afterNote: note)
        
        try context.save()
        return note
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
    ) throws -> [Note] {
        print("📋 DatabaseActor: Fetching notes for chain '\(chain.name)' (ID: \(chain.id))")
        let context = ModelContext(container)
        
        // Fetch fresh notes from database instead of using relationship to ensure latest state
        let chainId = chain.id
        let noteDescriptor = FetchDescriptor<Note>(
            predicate: #Predicate<Note> { note in 
                note.chain?.id == chainId 
            },
            sortBy: [SortDescriptor(\Note.orderIndex, order: .forward)]
        )
        
        let allNotes = try context.fetch(noteDescriptor)
        print("📋 DatabaseActor: Found \(allNotes.count) notes in database for chain '\(chain.name)'")
        
        var filteredNotes = allNotes
        
        // Apply search filter
        if !searchQuery.isEmpty {
            let query = searchQuery.lowercased()
            filteredNotes = filteredNotes.filter { note in
                note.content.lowercased().contains(query)
            }
            print("📋 DatabaseActor: After search filter '\(searchQuery)': \(filteredNotes.count) notes")
        }
        
        // Apply favorite filter
        if showOnlyFavorites {
            filteredNotes = filteredNotes.filter { note in
                note.isFavorite
            }
            print("📋 DatabaseActor: After favorites filter: \(filteredNotes.count) notes")
        }
        
        print("📋 DatabaseActor: Returning \(filteredNotes.count) filtered notes")
        return filteredNotes
    }
    
    /// Toggle favorite status of a note
    /// - Parameter note: Note to toggle favorite status
    /// - Throws: Database save error
    func toggleNoteFavorite(_ note: Note) throws {
        let context = ModelContext(container)
        
        // Fetch the note in this context
        let noteId = note.id
        let noteDescriptor = FetchDescriptor<Note>(predicate: #Predicate<Note> { n in n.id == noteId })
        guard let contextNote = try context.fetch(noteDescriptor).first else {
            throw DatabaseError.objectNotFound("Note not found in context")
        }
        
        // Toggle favorite status
        contextNote.toggleFavorite()
        try context.save()
    }
    
    /// Delete a note and reorder remaining notes
    /// - Parameter note: Note to delete
    /// - Throws: Database save error
    func deleteNote(_ note: Note) throws {
        print("🗑️ DatabaseActor: Deleting note with ID: \(note.id)")
        let context = ModelContext(container)
        
        // Fetch the note in this context
        let noteId = note.id
        let noteDescriptor = FetchDescriptor<Note>(predicate: #Predicate<Note> { n in n.id == noteId })
        guard let contextNote = try context.fetch(noteDescriptor).first else {
            print("❌ DatabaseActor: Note with ID \(noteId) not found in context")
            throw DatabaseError.objectNotFound("Note not found in context")
        }
        
        print("✅ DatabaseActor: Found note '\(contextNote.content.prefix(50))...' in context")
        
        // Get chain info before deletion for reordering
        var contextChain: Chain?
        let deletedIndex = contextNote.orderIndex
        if let chainId = contextNote.chain?.id {
            let chainDescriptor = FetchDescriptor<Chain>(predicate: #Predicate<Chain> { c in c.id == chainId })
            contextChain = try context.fetch(chainDescriptor).first
            print("🔗 DatabaseActor: Found chain '\(contextChain?.name ?? "Unknown")' for note reordering")
        }
        
        // Delete the note (SwiftData will handle relationship cleanup)
        context.delete(contextNote)
        print("🗑️ DatabaseActor: Note deleted from context")
        
        // Reorder remaining notes if we have a chain
        if let chain = contextChain {
            print("🔢 DatabaseActor: Reordering notes after deletion at index \(deletedIndex)")
            reorderNotesAfterDeletion(in: chain, deletedIndex: deletedIndex)
        }
        
        try context.save()
        print("✅ DatabaseActor: Successfully saved note deletion to database")
    }
    
    // MARK: - Helper Methods
    
    /// Create sort descriptors for tags based on sort order
    /// - Parameter sortOrder: Desired sort order
    /// - Returns: Array of sort descriptors
    private func createTagSortDescriptors(for sortOrder: Constants.SortOrder) -> [SortDescriptor<Tag>] {
        switch sortOrder {
        case .createdDateAscending:
            return [SortDescriptor(\.createdAt, order: .forward)]
        case .createdDateDescending:
            return [SortDescriptor(\.createdAt, order: .reverse)]
        case .updatedDateAscending:
            return [SortDescriptor(\.updatedAt, order: .forward)]
        case .updatedDateDescending:
            return [SortDescriptor(\.updatedAt, order: .reverse)]
        case .nameAscending:
            return [SortDescriptor(\.name, order: .forward)]
        case .nameDescending:
            return [SortDescriptor(\.name, order: .reverse)]
        }
    }
    
    /// Create sort descriptors for chains based on sort order
    /// - Parameter sortOrder: Desired sort order
    /// - Returns: Array of sort descriptors
    private func createChainSortDescriptors(for sortOrder: Constants.SortOrder) -> [SortDescriptor<Chain>] {
        switch sortOrder {
        case .createdDateAscending:
            return [SortDescriptor(\.createdAt, order: .forward)]
        case .createdDateDescending:
            return [SortDescriptor(\.createdAt, order: .reverse)]
        case .updatedDateAscending:
            return [SortDescriptor(\.updatedAt, order: .forward)]
        case .updatedDateDescending:
            return [SortDescriptor(\.updatedAt, order: .reverse)]
        case .nameAscending:
            return [SortDescriptor(\.name, order: .forward)]
        case .nameDescending:
            return [SortDescriptor(\.name, order: .reverse)]
        }
    }
    
    /// Reorder notes after insertion at specific index
    /// - Parameters:
    ///   - chain: Parent chain
    ///   - newNote: New inserted note
    private func reorderNotesAfterInsertion(in chain: Chain, afterNote newNote: Note) {
        let sortedNotes = chain.notes.sorted { $0.orderIndex < $1.orderIndex }
        for (index, note) in sortedNotes.enumerated() {
            // All notes before new one leave as it is
            if index < newNote.orderIndex {
                continue
            }
            // All other notes except newly created should be updated
            if index >= newNote.orderIndex && newNote.id != note.id {
                note.updateOrderIndex(index + 1)
            }
        }
    }
    
    /// Reorder notes after deletion
    /// - Parameters:
    ///   - chain: Parent chain
    ///   - deletedIndex: Index of deleted note
    private func reorderNotesAfterDeletion(in chain: Chain, deletedIndex: Int) {
        let sortedNotes = chain.notes.sorted { $0.orderIndex < $1.orderIndex }
        for (newIndex, note) in sortedNotes.enumerated() {
            note.updateOrderIndex(newIndex)
        }
    }
}
