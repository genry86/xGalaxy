import SwiftUI
import SwiftData

/// Chain model representing a collection of notes
@Model
class Chain {
    
    // MARK: - Properties
    
    /// Unique identifier for the chain
    var id: UUID
    
    /// Display name of the chain
    var name: String
    
    /// Optional description of the chain
    var chainDescription: String
    
    /// Optional icon name for visual representation
    var iconName: String?
    
    /// Flag indicating if chain is marked as favorite
    var isFavorite: Bool
    
    /// Creation timestamp
    var createdAt: Date
    
    /// Last update timestamp
    var updatedAt: Date
    
    /// Notes contained in this chain (one-to-many relationship)
    @Relationship(deleteRule: .cascade, inverse: \Note.chain)
    var notes: [Note]
    
    /// Tags associated with this chain (many-to-many relationship)
    @Relationship(deleteRule: .nullify)
    var tags: [Tag]
    
    // MARK: - Computed Properties
    
    /// Number of notes in this chain
    var noteCount: Int {
        notes.count
    }
    
    /// Icon representation for UI display
    var icon: Image? {
        guard let iconName = iconName else { return nil }
        return Image(systemName: iconName)
    }
    
    /// Most recent update date considering notes
    var lastActivity: Date {
        let noteUpdates = notes.map { $0.updatedAt }
        let allDates = [updatedAt] + noteUpdates
        return allDates.max() ?? updatedAt
    }
    
    // MARK: - Initialization
    
    /// Initialize a new chain
    /// - Parameters:
    ///   - name: Display name for the chain
    ///   - description: Optional description of the chain
    ///   - iconName: Optional system icon name
    ///   - isFavorite: Whether the chain is marked as favorite
    init(name: String, description: String = "", iconName: String? = nil, isFavorite: Bool = false) {
        self.id = UUID()
        self.name = name
        self.chainDescription = description
        self.iconName = iconName
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.updatedAt = Date()
        self.notes = []
        self.tags = []
    }
    
    // MARK: - Public Methods
    
    /// Update chain information
    /// - Parameters:
    ///   - name: New name for the chain
    ///   - description: New description for the chain
    ///   - iconName: New icon name for the chain
    func updateInfo(name: String? = nil, description: String? = nil, iconName: String? = nil) {
        if let name = name {
            self.name = name
        }
        if let description = description {
            self.chainDescription = description
        }
        if let iconName = iconName {
            self.iconName = iconName
        }
        updateTimestamp()
    }
    
    /// Toggle favorite status
    func toggleFavorite() {
        isFavorite.toggle()
        updateTimestamp()
    }
    
    /// Add a note to this chain
    /// - Parameter note: Note to add to the chain
    func addNote(_ note: Note) {
        if !notes.contains(where: { $0.id == note.id }) {
            notes.append(note)
            note.chain = self
            updateTimestamp()
        }
    }
    
    /// Remove a note from this chain
    /// - Parameter note: Note to remove from the chain
    func removeNote(_ note: Note) {
        notes.removeAll { $0.id == note.id }
        updateTimestamp()
    }
    
    /// Add a tag to this chain
    /// - Parameter tag: Tag to associate with this chain
    func addTag(_ tag: Tag) {
        if !tags.contains(where: { $0.id == tag.id }) {
            tags.append(tag)
            tag.addChain(self)
            updateTimestamp()
        }
    }
    
    /// Remove a tag from this chain
    /// - Parameter tag: Tag to remove from this chain
    func removeTag(_ tag: Tag) {
        tags.removeAll { $0.id == tag.id }
        tag.removeChain(self)
        updateTimestamp()
    }
    
    /// Clear all tags from this chain
    func clearTags() {
        for tag in tags {
            tag.removeChain(self)
        }
        tags.removeAll()
        updateTimestamp()
    }
    
    /// Reorder notes in the chain
    /// - Parameter orderedNotes: New order of notes
    func reorderNotes(_ orderedNotes: [Note]) {
        notes = orderedNotes
        for (index, note) in orderedNotes.enumerated() {
            note.orderIndex = index
        }
        updateTimestamp()
    }
    
    // MARK: - Private Methods
    
    /// Update the last modified timestamp
    private func updateTimestamp() {
        updatedAt = Date()
    }
}
