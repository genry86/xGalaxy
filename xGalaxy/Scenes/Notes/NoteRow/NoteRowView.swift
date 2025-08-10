import SwiftUI

/// Individual note row view for displaying different note types
struct NoteRowView: View {
    
    // MARK: - Properties
    
    /// Note to display
    let note: Note
    
    /// Action when note is edited
    let onEdit: () -> Void
    
    /// Action when note is deleted
    let onDelete: () -> Void
    
    /// Action when favorite is toggled
    let onToggleFavorite: () -> Void
    
    // MARK: - State
    
    /// Hover state for showing action buttons
    @State private var isHovered = false
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Note header
            noteHeader
            
            // Note content based on type
            noteContent
            
            // Note footer
            noteFooter
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: Constants.Layout.noteMinHeight)
        .background(Color(.textBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.separatorColor), lineWidth: 0.5)
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .contextMenu {
            contextMenuContent
        }
    }
    
    // MARK: - Note Header
    
    @ViewBuilder
    private var noteHeader: some View {
        HStack {
            // Note type indicator
            HStack(spacing: 4) {
                Image(systemName: note.type.icon)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.noteTypeColor(note.type))
                
                Text(note.type.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Action buttons (shown on hover)
            if isHovered || note.isFavorite {
                HStack(spacing: 6) {
                    // Favorite button
                    ListRowFavoriteButton(
                        isFavorite: .constant(note.isFavorite),
                        action: onToggleFavorite
                    )
                    
                    // Edit button
                    if isHovered {
                        Button(action: onEdit) {
                            Image(systemName: "pencil")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // Delete button
                    if isHovered {
                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.system(size: 10))
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: - Note Content
    
    @ViewBuilder
    private var noteContent: some View {
        switch note.type {
        case .text:
            TextNoteView(note: note)
        case .code:
            CodeNoteView(note: note)
        case .image:
            ImageNoteView(note: note)
        case .audio:
            AudioNoteView(note: note)
        case .video:
            VideoNoteView(note: note)
        case .url:
            URLNoteView(note: note)
        }
    }
    
    // MARK: - Note Footer
    
    @ViewBuilder
    private var noteFooter: some View {
        if isHovered || !note.metadataDict.isEmpty {
            HStack {
                // Additional metadata display
                if let wordCount = getWordCount() {
                    Text("\(wordCount) words")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                
                Spacer()
                
                // Last modified date
                Text(DateUtility.contentAgeDescription(createdAt: note.createdAt, updatedAt: note.updatedAt))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }
    
    // MARK: - Context Menu
    
    @ViewBuilder
    private var contextMenuContent: some View {
        Button("Edit Note") {
            onEdit()
        }
        
        Button(note.isFavorite ? "Remove from Favorites" : "Add to Favorites") {
            onToggleFavorite()
        }
        
        Button("Copy Content") {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(note.content, forType: .string)
        }
        
        Divider()
        
        Button("Delete Note", role: .destructive) {
            onDelete()
        }
    }
    
    // MARK: - Helper Methods
    
    /// Get word count for text-based notes
    /// - Returns: Word count or nil
    private func getWordCount() -> Int? {
        switch note.type {
        case .text, .code, .url:
            return note.content.wordCount
        default:
            return nil
        }
    }
}

// MARK: - Preview

#Preview("Note Row Views") {
    VStack(spacing: 16) {
        NoteRowView(
            note: Note(type: .text, content: "This is a sample text note with some content to demonstrate how it looks."),
            onEdit: {},
            onDelete: {},
            onToggleFavorite: {}
        )
        
        NoteRowView(
            note: Note(type: .code, content: "func hello() {\n    print(\"Hello, World!\")\n}"),
            onEdit: {},
            onDelete: {},
            onToggleFavorite: {}
        )
        
        NoteRowView(
            note: Note(type: .url, content: "https://www.apple.com", metadata: ["title": "Apple"]),
            onEdit: {},
            onDelete: {},
            onToggleFavorite: {}
        )
    }
    .padding()
    .frame(width: 600)
    .environmentObject(AppSession.shared)
}
