import SwiftUI
import Combine
import UniformTypeIdentifiers

/// ViewModel for managing note editor state and business logic
@MainActor
class NoteEditorViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Note content
    @Published var content: String = ""
    
    /// Note metadata
    @Published var metadata: [String: Any] = [:] {
        didSet {
            objectWillChange.send()
        }
    }
    
    /// Show file picker
    @Published var showFilePicker = false
    
    /// Loading state for URL caching
    @Published var isLoadingURL = false
    
    /// Error message
    @Published var errorMessage: String?
    
    /// Focus state for content field
    @Published var isContentFieldFocused = false
    
    // MARK: - Input Properties
    
    /// Note being edited (nil for new note)
    let note: Note?
    
    /// Note type for new notes
    let noteType: Constants.NoteType
    
    /// Save callback
    let onSave: (String, [String: Any]?) -> Void
    
    /// Cancel callback
    let onCancel: () -> Void
    
    // MARK: - Private Properties
    
    /// App session reference
    private let appSession: AppSession
    
    /// Cancellable subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    
    /// Whether we're creating a new note
    var isCreating: Bool {
        note == nil
    }
    
    /// Form title
    var title: String {
        if isCreating {
            return "New \(noteType.displayName) Note"
        } else {
            return "Edit \(note?.type.displayName ?? "") Note"
        }
    }
    
    /// The actual note type to use for editor logic
    var actualNoteType: Constants.NoteType {
        // When editing, use the note's actual type; when creating, use the passed noteType
        return note?.type ?? noteType
    }
    
    /// Whether form is valid
    var isFormValid: Bool {
        switch actualNoteType {
        case .text, .code:
            return content.isNotEmptyTrimmed
        case .url:
            return content.isValidURL
        case .image, .audio, .video:
            return !content.isEmpty || !metadata.isEmpty
        }
    }
    
    /// Content field label
    var contentFieldLabel: String {
        switch actualNoteType {
        case .text:
            return "Text Content"
        case .code:
            return "Code Content"
        case .url:
            return "URL"
        case .image, .audio, .video:
            return "File"
        }
    }
    
    /// Allowed file types for file picker
    var allowedFileTypes: [UTType] {
        switch actualNoteType {
        case .image:
            return [.image]
        case .audio:
            return [.audio]
        case .video:
            return [.movie]
        default:
            return [.data]
        }
    }
    
    // MARK: - Initialization
    
    /// Initialize note editor view model
    /// - Parameters:
    ///   - note: Note being edited (nil for new note)
    ///   - noteType: Note type for new notes
    ///   - onSave: Save callback
    ///   - onCancel: Cancel callback
    ///   - appSession: App session instance
    init(
        note: Note?,
        noteType: Constants.NoteType,
        onSave: @escaping (String, [String: Any]?) -> Void,
        onCancel: @escaping () -> Void,
        appSession: AppSession = AppSession.shared
    ) {
        self.note = note
        self.noteType = noteType
        self.onSave = onSave
        self.onCancel = onCancel
        self.appSession = appSession
        
        setupBindings()
        setupInitialValues()
    }
    
    // MARK: - Public Methods
    
    /// Open file picker for file selection
    func openFilePicker() {
        showFilePicker = true
    }
    
    /// Load URL preview
    func loadURLPreview() {
        guard !content.isEmpty, !isLoadingURL else { return }
        
        // Validate and fix URL format
        var urlString = content.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Add protocol if missing
        if !urlString.hasPrefix("http://") && !urlString.hasPrefix("https://") {
            urlString = "https://" + urlString
        }
        
        guard let url = URL(string: urlString) else {
            errorMessage = "Please enter a valid URL (e.g., https://example.com)"
            return
        }
        
        print("🔍 Loading URL: \(urlString)")
        isLoadingURL = true
        
        Task {
            await performURLLoad(url: url, urlString: urlString)
        }
    }
    
    /// Test simple URL for debugging
    func testSimpleURL() {
        print("🧪 Testing simple URL load...")
        
        Task {
            do {
                let testURL = URL(string: "https://httpbin.org/status/200")!
                let (data, response) = try await URLSession.shared.data(from: testURL)
                
                print("✅ Network test successful!")
                print("📊 Response: \(response)")
                print("📄 Data: \(data.count) bytes")
                
                metadata["networkTest"] = "✅ Network is working"
                
            } catch {
                print("❌ Network test failed: \(error)")
                errorMessage = "Network test failed: \(error.localizedDescription)"
            }
        }
    }
    
    /// Test URL in browser
    func testURLInBrowser() {
        var urlString = content.trimmingCharacters(in: .whitespacesAndNewlines)
        if !urlString.hasPrefix("http://") && !urlString.hasPrefix("https://") {
            urlString = "https://" + urlString
        }
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
    
    /// Handle file selection from file picker
    /// - Parameter result: File picker result
    func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            
            // Start accessing the security-scoped resource
            let accessing = url.startAccessingSecurityScopedResource()
            defer {
                if accessing {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            
            processSelectedFile(url)
        case .failure(let error):
            errorMessage = "File selection failed: \(error.localizedDescription)"
        }
    }
    
    /// Open file in external viewer
    /// - Parameter filePath: Path to file
    func openFileExternally(_ filePath: String) {
        let fileURL = URL(fileURLWithPath: filePath)
        NSWorkspace.shared.open(fileURL)
    }
    
    /// Remove current file
    func removeCurrentFile() {
        content = ""
        metadata.removeAll()
    }
    
    /// Save the note
    func saveNote() {
        guard isFormValid else { return }
        
        let finalMetadata = metadata.isEmpty ? nil : metadata
        onSave(content, finalMetadata)
    }
    
    /// Cancel editing
    func cancelEditing() {
        onCancel()
    }
    
    /// Check if metadata key should be displayed
    /// - Parameter key: Metadata key
    /// - Returns: True if should be displayed
    func shouldDisplayMetadata(key: String) -> Bool {
        !["caption"].contains(key) // Hide caption as it's edited separately
    }
    
    /// Get caption text binding
    var captionBinding: Binding<String> {
        Binding(
            get: { self.metadata["caption"] as? String ?? "" },
            set: { self.metadata["caption"] = $0 }
        )
    }
    
    // MARK: - Private Methods
    
    /// Setup reactive bindings for property changes
    private func setupBindings() {
        // Auto-focus content field for new notes
        if isCreating {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.isContentFieldFocused = true
            }
        }
        
        // Auto-load URL preview on content change (with debounce)
        $content
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] newContent in
                guard let self = self else { return }
                if self.actualNoteType == .url && 
                   !newContent.isEmpty && 
                   newContent.isValidURL &&
                   self.appSession.enableURLCaching &&
                   !self.isLoadingURL {
                    // Auto-load preview for valid URLs
                    self.loadURLPreview()
                }
            }
            .store(in: &cancellables)
    }
    
    /// Setup initial values from existing note
    private func setupInitialValues() {
        if let note = note {
            content = note.content
            metadata = note.metadataDict
        }
    }
    
    /// Perform URL loading operation
    /// - Parameters:
    ///   - url: URL to load
    ///   - urlString: Formatted URL string
    private func performURLLoad(url: URL, urlString: String) async {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            print("📡 Response received: \(response)")
            
            // Check response status
            if let httpResponse = response as? HTTPURLResponse {
                print("📊 HTTP Status: \(httpResponse.statusCode)")
                guard httpResponse.statusCode >= 200 && httpResponse.statusCode < 300 else {
                    errorMessage = "HTTP Error: \(httpResponse.statusCode) - Server responded with an error"
                    isLoadingURL = false
                    return
                }
            }
            
            print("📄 Data size: \(data.count) bytes")
            
            guard let htmlString = String(data: data, encoding: .utf8) else {
                errorMessage = "Could not decode webpage content as text"
                isLoadingURL = false
                return
            }
            
            print("✅ HTML loaded successfully, length: \(htmlString.count)")
            
            // Update the content with the properly formatted URL
            content = urlString
            
            // Extract title from HTML
            let title = extractTitleFromHTML(htmlString)
            print("📝 Extracted title: \(title ?? "No title found")")
            
            // Store metadata
            metadata["title"] = title ?? "Untitled Page"
            metadata["cachedAt"] = DateUtility.iso8601String(from: Date())
            metadata["contentLength"] = data.count
            
            isLoadingURL = false
            
            // Clear any previous errors
            errorMessage = nil
            
            print("✅ Preview loaded successfully")
            
        } catch let nsError as NSError {
            print("❌ Network error: \(nsError.localizedDescription)")
            print("❌ Error domain: \(nsError.domain)")
            print("❌ Error code: \(nsError.code)")
            
            var errorMessage = "Failed to load URL"
            
            // Check specific error codes
            if nsError.domain == NSURLErrorDomain {
                switch nsError.code {
                case NSURLErrorNotConnectedToInternet:
                    errorMessage = "No internet connection. Please check your network settings."
                case NSURLErrorCannotFindHost:
                    errorMessage = "Cannot find the website. Please check the URL: \(urlString)"
                case NSURLErrorTimedOut:
                    errorMessage = "Request timed out. The website might be slow or unavailable."
                case NSURLErrorCannotConnectToHost:
                    errorMessage = "Cannot connect to the website. It might be down or blocking requests."
                case NSURLErrorUnsupportedURL:
                    errorMessage = "Invalid URL format: \(urlString)"
                case NSURLErrorBadServerResponse:
                    errorMessage = "The website returned an invalid response."
                default:
                    errorMessage = "Network error (\(nsError.code)): \(nsError.localizedDescription)"
                }
            } else {
                errorMessage = "Error: \(nsError.localizedDescription)"
            }
            
            self.errorMessage = errorMessage
            isLoadingURL = false
            
        } catch {
            print("❌ Unknown error: \(error)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
            isLoadingURL = false
        }
    }
    
    /// Process selected file from file picker
    /// - Parameter selectedURL: Selected file URL
    private func processSelectedFile(_ selectedURL: URL) {
        do {
            // Copy file to app's documents directory
            let destinationURL = try FileUtility.copyFileToAppDirectory(selectedURL, subdirectory: actualNoteType.rawValue)
            
            // Set content to the copied file path (app can access this)
            content = destinationURL.path
            metadata["filename"] = selectedURL.lastPathComponent
            metadata["originalPath"] = selectedURL.path
            
            if let fileSize = FileUtility.getFileSize(at: destinationURL) {
                metadata["fileSize"] = Int(fileSize)
            }
            
            // Add media-specific metadata
            switch actualNoteType {
            case .image:
                metadata["imagePath"] = destinationURL.path
            case .audio:
                metadata["audioPath"] = destinationURL.path
                metadata["duration"] = 0.0
            case .video:
                metadata["videoPath"] = destinationURL.path
                metadata["duration"] = 0.0
            default:
                break
            }
            
        } catch {
            errorMessage = "Failed to import file: \(error.localizedDescription)"
        }
    }
    
    /// Extract title from HTML content
    /// - Parameter html: HTML string
    /// - Returns: Extracted title or nil
    private func extractTitleFromHTML(_ html: String) -> String? {
        let titlePattern = #"<title[^>]*>(.*?)</title>"#
        let regex = try? NSRegularExpression(pattern: titlePattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        
        if let match = regex?.firstMatch(in: html, range: range),
           let titleRange = Range(match.range(at: 1), in: html) {
            let title = String(html[titleRange])
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\n", with: " ")
            return title.isEmpty ? nil : title
        }
        
        return nil
    }
}
