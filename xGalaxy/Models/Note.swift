import SwiftUI
import SwiftData

/// Note model representing different types of content within a chain
@Model
class Note {
    
    // MARK: - Properties
    
    /// Unique identifier for the note
    var id: UUID
    
    /// Type of the note content
    var noteType: String
    
    /// Main content of the note
    var content: String
    
    /// Additional metadata as JSON string
    var metadata: String?
    
    /// Flag indicating if note is marked as favorite
    var isFavorite: Bool
    
    /// Order index within the chain
    var orderIndex: Int
    
    /// Creation timestamp
    var createdAt: Date
    
    /// Last update timestamp
    var updatedAt: Date
    
    /// Parent chain (many-to-one relationship)
    var chain: Chain?
    
    // MARK: - Computed Properties
    
    /// Note type as enum
    var type: Constants.NoteType {
        get {
            Constants.NoteType(rawValue: noteType) ?? .text
        }
        set {
            noteType = newValue.rawValue
            updateTimestamp()
        }
    }
    
    /// Parsed metadata dictionary
    var metadataDict: [String: Any] {
        get {
            guard let metadata = metadata,
                  let data = metadata.data(using: .utf8),
                  let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return [:]
            }
            return dict
        }
        set {
            if let data = try? JSONSerialization.data(withJSONObject: newValue),
               let jsonString = String(data: data, encoding: .utf8) {
                metadata = jsonString
                updateTimestamp()
            }
        }
    }
    
    /// Display title based on content type
    var displayTitle: String {
        switch type {
        case .text:
            return content.prefix(50).trimmingCharacters(in: .whitespacesAndNewlines)
        case .code:
            let firstLine = content.components(separatedBy: .newlines).first ?? ""
            return firstLine.prefix(50).trimmingCharacters(in: .whitespacesAndNewlines)
        case .image:
            return metadataDict["filename"] as? String ?? "Image"
        case .audio:
            return metadataDict["filename"] as? String ?? "Audio Recording"
        case .video:
            return metadataDict["filename"] as? String ?? "Video"
        case .url:
            return metadataDict["title"] as? String ?? content
        }
    }
    
    // MARK: - Initialization
    
    /// Initialize a new note
    /// - Parameters:
    ///   - type: Type of the note content
    ///   - content: Main content of the note
    ///   - metadata: Optional metadata dictionary
    ///   - orderIndex: Position within the chain
    ///   - isFavorite: Whether the note is marked as favorite
    init(type: Constants.NoteType, content: String = "", metadata: [String: Any]? = nil, orderIndex: Int = 0, isFavorite: Bool = false) {
        self.id = UUID()
        self.noteType = type.rawValue
        self.content = content
        self.isFavorite = isFavorite
        self.orderIndex = orderIndex
        self.createdAt = Date()
        self.updatedAt = Date()
        
        if let metadata = metadata,
           let data = try? JSONSerialization.data(withJSONObject: metadata),
           let jsonString = String(data: data, encoding: .utf8) {
            self.metadata = jsonString
        }
    }
    
    // MARK: - Public Methods
    
    /// Update note content
    /// - Parameter newContent: New content for the note
    func updateContent(_ newContent: String) {
        content = newContent
        updateTimestamp()
    }
    
    /// Update note metadata
    /// - Parameter newMetadata: New metadata dictionary
    func updateMetadata(_ newMetadata: [String: Any]) {
        metadataDict = newMetadata
    }
    
    /// Toggle favorite status
    func toggleFavorite() {
        isFavorite.toggle()
        updateTimestamp()
    }
    
    /// Update order index
    /// - Parameter newIndex: New order position
    func updateOrderIndex(_ newIndex: Int) {
        orderIndex = newIndex
        updateTimestamp()
    }
    
    /// Set specific metadata value
    /// - Parameters:
    ///   - key: Metadata key
    ///   - value: Value to store
    func setMetadataValue<T>(_ value: T, forKey key: String) {
        var currentMetadata = metadataDict
        currentMetadata[key] = value
        metadataDict = currentMetadata
    }
    
    /// Get specific metadata value
    /// - Parameter key: Metadata key
    /// - Returns: Value for the key if exists
    func getMetadataValue<T>(forKey key: String, type: T.Type) -> T? {
        return metadataDict[key] as? T
    }
    
    /// Copy note content for duplication
    /// - Returns: New note with same content but different ID
    func copy() -> Note {
        let newNote = Note(
            type: type,
            content: content,
            metadata: metadataDict,
            orderIndex: orderIndex,
            isFavorite: isFavorite
        )
        return newNote
    }
    
    // MARK: - Private Methods
    
    /// Update the last modified timestamp
    private func updateTimestamp() {
        updatedAt = Date()
    }
}
