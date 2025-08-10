import SwiftUI
import SwiftData

/// Tag model for categorizing and filtering chains
@Model
class Tag {
    
    // MARK: - Properties
    
    /// Unique identifier for the tag
    var id: UUID
    
    /// Display name of the tag
    var name: String
    
    /// Optional color for visual identification
    var colorData: Data?
    
    /// Flag indicating if tag is marked as favorite
    var isFavorite: Bool
    
    /// Creation timestamp
    var createdAt: Date
    
    /// Last update timestamp
    var updatedAt: Date
    
    /// Chains associated with this tag (many-to-many relationship)
    @Relationship(deleteRule: .nullify, inverse: \Chain.tags)
    var chains: [Chain]
    
    // MARK: - Computed Properties
    
    /// Color representation from stored data
    var color: Color {
        get {
            guard let colorData = colorData,
                  let nsColor = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSColor.self, from: colorData) else {
                return Constants.Colors.defaultTagColor
            }
            return Color(nsColor)
        }
        set {
            let nsColor = NSColor(newValue)
            colorData = try? NSKeyedArchiver.archivedData(withRootObject: nsColor, requiringSecureCoding: false)
            updateTimestamp()
        }
    }
    
    /// Number of associated chains
    var chainCount: Int {
        chains.count
    }
    
    // MARK: - Initialization
    
    /// Initialize a new tag
    /// - Parameters:
    ///   - name: Display name for the tag
    ///   - color: Optional color for the tag
    ///   - isFavorite: Whether the tag is marked as favorite
    init(name: String, color: Color? = nil, isFavorite: Bool = false) {
        self.id = UUID()
        self.name = name
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.updatedAt = Date()
        self.chains = []
        
        if let color = color {
            let nsColor = NSColor(color)
            self.colorData = try? NSKeyedArchiver.archivedData(withRootObject: nsColor, requiringSecureCoding: false)
        }
    }
    
    // MARK: - Public Methods
    
    /// Update the tag's name
    /// - Parameter newName: New name for the tag
    func updateName(_ newName: String) {
        name = newName
        updateTimestamp()
    }
    
    /// Toggle favorite status
    func toggleFavorite() {
        isFavorite.toggle()
        updateTimestamp()
    }
    
    /// Add a chain to this tag
    /// - Parameter chain: Chain to associate with this tag
    func addChain(_ chain: Chain) {
        if !chains.contains(where: { $0.id == chain.id }) {
            chains.append(chain)
            updateTimestamp()
        }
    }
    
    /// Remove a chain from this tag
    /// - Parameter chain: Chain to remove from this tag
    func removeChain(_ chain: Chain) {
        chains.removeAll { $0.id == chain.id }
        updateTimestamp()
    }
    
    // MARK: - Private Methods
    
    /// Update the last modified timestamp
    private func updateTimestamp() {
        updatedAt = Date()
    }
}
