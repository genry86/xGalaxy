import SwiftUI
import UniformTypeIdentifiers
import Combine

/// Sheet view for creating and editing notes
struct NoteEditorView: View {
    
    // MARK: - Properties
    
    /// Note being edited (nil for new note)
    let note: Note?
    
    /// Note type for new notes
    let noteType: Constants.NoteType
    
    /// Save callback
    let onSave: (String, [String: Any]?) -> Void
    
    /// Cancel callback
    let onCancel: () -> Void
    
    // MARK: - Environment
    
    /// App session
    @EnvironmentObject private var appSession: AppSession
    
    // MARK: - State
    
    /// View model for managing note editor logic
    @StateObject private var viewModel: NoteEditorViewModel
    
    /// Focus state for content field
    @FocusState private var isContentFieldFocused: Bool
    
    /// Cancellable subscriptions
    @State private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    /// Initialize note editor view
    /// - Parameters:
    ///   - note: Note being edited (nil for new note)
    ///   - noteType: Note type for new notes
    ///   - onSave: Save callback
    ///   - onCancel: Cancel callback
    init(
        note: Note?,
        noteType: Constants.NoteType,
        onSave: @escaping (String, [String: Any]?) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.note = note
        self.noteType = noteType
        self.onSave = onSave
        self.onCancel = onCancel
        
        self._viewModel = StateObject(wrappedValue: NoteEditorViewModel(
            note: note,
            noteType: noteType,
            onSave: onSave,
            onCancel: onCancel
        ))
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Form content
                ScrollView {
                    VStack(spacing: 20) {
                        formContent
                    }
                    .padding()
                }
                
                Divider()
                
                // Action buttons
                actionButtons
                    .padding()
            }
            .navigationTitle(viewModel.title)
        }
        .frame(width: 600, height: 500)
        .onAppear {
            // The viewModel handles initialization
        }
    }
    
    // MARK: - Form Content
    
    @ViewBuilder
    private var formContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Note type indicator
            NoteTypeIndicatorView(noteType: viewModel.actualNoteType)
            
            // Content editor based on note type
            contentEditor
            
            // Additional metadata fields
            if !viewModel.metadata.isEmpty || viewModel.actualNoteType == .url {
                MetadataSectionView(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - Content Editor
    
    @ViewBuilder
    private var contentEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.contentFieldLabel)
                .font(.subheadline)
                .fontWeight(.medium)
            
            switch viewModel.actualNoteType {
            case .text, .code:
                TextEditorView(
                    content: $viewModel.content,
                    noteType: viewModel.actualNoteType,
                    isContentFieldFocused: $isContentFieldFocused
                )
            case .url:
                URLEditorView(
                    viewModel: viewModel,
                    isContentFieldFocused: $isContentFieldFocused
                )
            case .image, .audio, .video:
                FileEditorView(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - Action Buttons
    
    @ViewBuilder
    private var actionButtons: some View {
        ActionButtonsView(viewModel: viewModel)
    }
}

// MARK: - Preview

#Preview("Text Note Editor") {
    NoteEditorView(
        note: nil,
        noteType: .text,
        onSave: { _, _ in },
        onCancel: {}
    )
    .environmentObject(AppSession.shared)
}

#Preview("URL Note Editor") {
    NoteEditorView(
        note: nil,
        noteType: .url,
        onSave: { _, _ in },
        onCancel: {}
    )
    .environmentObject(AppSession.shared)
}
