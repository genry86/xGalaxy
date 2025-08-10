import SwiftUI
import Combine

/// ViewModel for managing notes in the detail panel
@MainActor
class NotesDetailViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Array of notes to display
    @Published var notes: [Note] = []
    
    /// Search query for filtering notes
    @Published var searchQuery = ""
    
    /// Show only favorite notes
    @Published var showOnlyFavorites = false
    
    /// Currently selected chain
    @Published var selectedChain: Chain?
    
    /// Loading state
    @Published var isLoading = false
    
    /// Error message if any
    @Published var errorMessage: String?
    
    /// Show note editor sheet
    @Published var showNoteEditor = false
    
    /// Note being edited (nil for new note)
    @Published var editingNote: Note?
    
    /// Note type for new note creation
    @Published var newNoteType: Constants.NoteType = .text
    
    /// Insert position for new note
    @Published var insertPosition: Int?
    
    /// Show note type picker
    @Published var showNoteTypePicker = false
    
    /// Position for note type picker
    @Published var noteTypePickerPosition: Int?
    
    // MARK: - Private Properties
    
    /// Database manager reference
    private let databaseManager: DatabaseManager
    
    /// App session reference
    private let appSession: AppSession
    
    /// URL cache manager reference
    private let urlCacheManager: URLCacheManager
    
    /// Cancellable subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    /// Initialize notes view model
    /// - Parameters:
    ///   - databaseManager: Database manager instance
    ///   - appSession: App session instance
    ///   - urlCacheManager: URL cache manager instance
    init(databaseManager: DatabaseManager, appSession: AppSession, urlCacheManager: URLCacheManager) {
        self.databaseManager = databaseManager
        self.appSession = appSession
        self.urlCacheManager = urlCacheManager
        setupBindings()
    }
    convenience init() {
        self.init(databaseManager: DatabaseManager.shared, appSession: AppSession.shared, urlCacheManager: URLCacheManager.shared)
    }
    
    
    // MARK: - Public Methods
    
    /// Refresh notes from database
    func refreshNotes() {
        loadNotes()
    }
    
    /// Create a new note of specified type
    /// - Parameters:
    ///   - type: Note type
    ///   - atPosition: Optional position to insert at
    func createNewNote(type: Constants.NoteType, atPosition position: Int? = nil) {
        guard selectedChain != nil else { return }
        
        newNoteType = type
        insertPosition = position
        editingNote = nil
        showNoteEditor = true
    }
    
    /// Edit an existing note
    /// - Parameter note: Note to edit
    func editNote(_ note: Note) {
        editingNote = note
        newNoteType = note.type  // Set the note type for proper editor display
        showNoteEditor = true
    }
    
    /// Save note (create or update)
    /// - Parameters:
    ///   - content: Note content
    ///   - metadata: Optional metadata
    func saveNote(content: String, metadata: [String: Any]? = nil) {
        guard let selectedChain = selectedChain else {
            errorMessage = "No chain selected"
            return
        }
        
        Task(priority: .background) {
            do {
                if let editingNote = editingNote {
                    // Update existing note
                    editingNote.updateContent(content)
                    if let metadata = metadata {
                        editingNote.updateMetadata(metadata)
                    }
                } else {
                    // Create new note
                    let newNote = try await databaseManager.createNote(
                        type: newNoteType,
                        content: content,
                        metadata: metadata,
                        in: selectedChain,
                        at: insertPosition
                    )
                    
                    // If it's a URL note, cache the content
                    if newNoteType == .url && appSession.enableURLCaching {
                        await cacheURLContent(for: newNote, urlString: content)
                    }
                }
                
                await MainActor.run {
                    self.showNoteEditor = false
                    self.editingNote = nil
                    self.insertPosition = nil
                    self.loadNotes()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to save note: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Delete a note
    /// - Parameter note: Note to delete
    func deleteNote(_ note: Note) {
        print("🗑️ NotesDetailViewModel: Attempting to delete note '\(note.displayTitle)' with ID: \(note.id)")
        
        Task {
            do {
                try await databaseManager.deleteNote(note)
                print("✅ NotesDetailViewModel: Successfully deleted note '\(note.displayTitle)'")
                
                await MainActor.run {
                    // Force refresh the notes list
                    print("🔄 NotesDetailViewModel: Refreshing notes list after deletion...")
                    
                    // First remove the note from current list immediately for better UX
                    if let index = self.notes.firstIndex(where: { $0.id == note.id }) {
                        self.notes.remove(at: index)
                        print("🔄 NotesDetailViewModel: Removed note from local list at index \(index)")
                    }
                    
                    // Then reload from database to ensure consistency
                    self.loadNotes()
                }
            } catch {
                print("❌ NotesDetailViewModel: Failed to delete note '\(note.displayTitle)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to delete note: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Toggle favorite status of a note
    /// - Parameter note: Note to toggle
    func toggleNoteFavorite(_ note: Note) {
        print("⭐ NotesDetailViewModel: Toggling favorite for note '\(note.displayTitle)' to \(!note.isFavorite)")
        
        Task {
            do {
                try await databaseManager.toggleNoteFavorite(note)
                print("✅ NotesDetailViewModel: Successfully toggled favorite for note '\(note.displayTitle)'")
                
                await MainActor.run {
                    self.loadNotes()
                }
            } catch {
                print("❌ NotesDetailViewModel: Failed to toggle favorite for note '\(note.displayTitle)': \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to update note favorite status: \(error.localizedDescription)"
                }
            }
        }
    }
    
    /// Show note type picker at position
    /// - Parameter position: Position to insert new note
    func showNoteTypePickerAt(_ position: Int) {
        noteTypePickerPosition = position
        showNoteTypePicker = true
    }
    
    /// Hide note type picker
    func hideNoteTypePicker() {
        showNoteTypePicker = false
    }
    
    /// Reorder notes
    /// - Parameters:
    ///   - fromIndex: Source index
    ///   - toIndex: Destination index
    func reorderNote(from fromIndex: Int, to toIndex: Int) {
        guard let selectedChain = selectedChain,
              fromIndex != toIndex,
              fromIndex >= 0, fromIndex < notes.count,
              toIndex >= 0, toIndex <= notes.count else { return }
        
        var reorderedNotes = notes
        let movedNote = reorderedNotes.remove(at: fromIndex)
        let adjustedToIndex = toIndex > fromIndex ? toIndex - 1 : toIndex
        reorderedNotes.insert(movedNote, at: adjustedToIndex)
        
        selectedChain.reorderNotes(reorderedNotes)
        loadNotes()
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
                self?.loadNotes()
            }
            .store(in: &cancellables)
        
        // Observe favorites filter changes
        $showOnlyFavorites
            .sink { [weak self] _ in
                self?.loadNotes()
            }
            .store(in: &cancellables)
        
        // Observe app session changes
        appSession.$selectedChain
            .sink { [weak self] selectedChain in
                self?.selectedChain = selectedChain
                self?.loadNotes()
            }
            .store(in: &cancellables)
        
        appSession.$showOnlyFavorites
            .sink { [weak self] showFavorites in
                if self?.showOnlyFavorites != showFavorites {
                    self?.showOnlyFavorites = showFavorites
                }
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
    
    /// Load notes from database with current filters
    private func loadNotes() {
        guard let selectedChain = selectedChain else {
            notes = []
            return
        }
        
        print("📋 NotesDetailViewModel: Loading notes for chain '\(selectedChain.name)'...")
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedNotes = try await databaseManager.fetchNotes(
                    for: selectedChain,
                    searchQuery: searchQuery,
                    showOnlyFavorites: showOnlyFavorites
                )
                
                print("📋 NotesDetailViewModel: Fetched \(fetchedNotes.count) notes: \(fetchedNotes.map { "\($0.displayTitle) (ID: \($0.id))" }.joined(separator: ", "))")
                
                await MainActor.run {
                    let oldCount = self.notes.count
                    self.notes = fetchedNotes
                    self.isLoading = false
                    print("📋 NotesDetailViewModel: Updated notes list from \(oldCount) to \(self.notes.count) notes")
                }
            } catch {
                print("❌ NotesDetailViewModel: Failed to load notes: \(error)")
                await MainActor.run {
                    self.errorMessage = "Failed to load notes: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    /// Cache URL content for a note
    /// - Parameters:
    ///   - note: Note to cache content for
    ///   - urlString: URL string to cache
    private func cacheURLContent(for note: Note, urlString: String) async {
        urlCacheManager.cacheURL(urlString, for: note)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        Task { @MainActor in
                            // Could show a warning, but don't block the note creation
                            print("Failed to cache URL: \(error.localizedDescription)")
                        }
                    }
                },
                receiveValue: { _ in
                    // Successfully cached
                }
            )
            .store(in: &cancellables)
    }
}
