import SwiftUI
import UniformTypeIdentifiers

/// File editor component for image, audio, and video notes
struct FileEditorView: View {
    
    // MARK: - Properties
    
    /// View model for note editor
    @ObservedObject var viewModel: NoteEditorViewModel
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Current file display (when editing)
            if !viewModel.content.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Current File:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    FileInfoDisplayView(viewModel: viewModel)
                }
            }
            
            // File selection section
            FileSelectionView(viewModel: viewModel)
            
            // Caption/description field
            FileCaptionView(viewModel: viewModel)
        }
        .fileImporter(
            isPresented: $viewModel.showFilePicker,
            allowedContentTypes: viewModel.allowedFileTypes,
            allowsMultipleSelection: false
        ) { result in
            viewModel.handleFileSelection(result)
        }
    }
}

// MARK: - File Selection Component

/// File selection button component
struct FileSelectionView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: NoteEditorViewModel
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.content.isEmpty ? "Select File:" : "Replace File:")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Button(action: viewModel.openFilePicker) {
                HStack(spacing: 12) {
                    Image(systemName: viewModel.content.isEmpty ? "folder.badge.plus" : "arrow.triangle.2.circlepath")
                        .font(.system(size: 20))
                        .foregroundStyle(.blue)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(viewModel.content.isEmpty ? "Browse for \(viewModel.actualNoteType.displayName)" : "Choose Different \(viewModel.actualNoteType.displayName)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Text("Click to open file picker")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(.controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.separatorColor), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .help("Open macOS file picker to select a \(viewModel.actualNoteType.displayName.lowercased()) file")
        }
    }
}

// MARK: - File Caption Component

/// File caption input component
struct FileCaptionView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: NoteEditorViewModel
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Caption (Optional)")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            TextField("Add a caption or description for this \(viewModel.actualNoteType.displayName.lowercased())", text: viewModel.captionBinding)
                .textFieldStyle(.roundedBorder)
        }
    }
}

// MARK: - File Info Display Component

/// File information display component
struct FileInfoDisplayView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: NoteEditorViewModel
    
    // MARK: - Body
    
        var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Image preview for image notes
            if viewModel.actualNoteType == .image && !viewModel.content.isEmpty {
                ImagePreviewView(imagePath: viewModel.content)
            }
            
            // File information
            HStack {
                Image(systemName: viewModel.actualNoteType.icon)
                    .font(.system(size: 24))
                    .foregroundStyle(Color.noteTypeColor(viewModel.actualNoteType))
                
                VStack(alignment: .leading, spacing: 2) {
                    if let filename = viewModel.metadata["filename"] as? String {
                        Text(filename)
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                    
                    HStack {
                        if let fileSize = viewModel.metadata["fileSize"] as? Int {
                            Text(FileUtility.formatFileSize(Int64(fileSize)))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        if let duration = viewModel.metadata["duration"] as? Double {
                            Text("• \(DateUtility.timeIntervalDescription(duration))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Action buttons
                fileActionButtons
            }
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    // MARK: - Action Buttons
    
    @ViewBuilder
    private var fileActionButtons: some View {
        HStack(spacing: 8) {
            // Open in external viewer button
            if !viewModel.content.isEmpty {
                Button("Preview") {
                    viewModel.openFileExternally(viewModel.content)
                }
                .font(.caption)
                .buttonStyle(.bordered)
            }
            
            Button("Remove") {
                viewModel.removeCurrentFile()
            }
            .font(.caption)
            .foregroundStyle(.red)
        }
    }
}

// MARK: - Image Preview Component

/// Image preview component for the editor
struct ImagePreviewView: View {
    
    // MARK: - Properties
    
    let imagePath: String
    
    // MARK: - Body
    
        var body: some View {
        AsyncImage(url: URL(fileURLWithPath: imagePath)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separatorColor), lineWidth: 1)
                    )
            case .failure(_):
                Rectangle()
                    .fill(Color(.controlBackgroundColor))
                    .frame(height: 100)
                    .overlay(
                        VStack {
                            Image(systemName: "photo.badge.exclamationmark")
                                .font(.system(size: 24))
                                .foregroundStyle(.red)
                            Text("Failed to load image")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            case .empty:
                Rectangle()
                    .fill(Color(.controlBackgroundColor))
                    .frame(height: 100)
                    .overlay(
                        ProgressView()
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            @unknown default:
                EmptyView()
            }
        }

    }
}

// MARK: - Preview

#Preview("File Editor") {
    let viewModel = NoteEditorViewModel(
        note: nil,
        noteType: .image,
        onSave: { _, _ in },
        onCancel: {}
    )
    
    return FileEditorView(viewModel: viewModel)
        .padding()
        .frame(width: 500, height: 400)
}
