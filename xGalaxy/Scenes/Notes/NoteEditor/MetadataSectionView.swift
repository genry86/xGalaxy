import SwiftUI

/// Metadata section component for displaying additional note information
struct MetadataSectionView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: NoteEditorViewModel
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Additional Information")
                .font(.subheadline)
                .fontWeight(.medium)
            
            // Display existing metadata
            ForEach(Array(viewModel.metadata.keys).sorted(), id: \.self) { key in
                if let value = viewModel.metadata[key], viewModel.shouldDisplayMetadata(key: key) {
                    MetadataRowView(key: key, value: value)
                }
            }
        }
        .padding()
        .background(Color(.textBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Metadata Row Component

/// Individual metadata row component
struct MetadataRowView: View {
    
    // MARK: - Properties
    
    let key: String
    let value: Any
    
    // MARK: - Body
    
    var body: some View {
        HStack {
            Text("\(key.capitalized):")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text("\(value)")
                .font(.caption)
                .foregroundStyle(.primary)
            
            Spacer()
        }
    }
}

// MARK: - Preview

#Preview("Metadata Section") {
    let viewModel = NoteEditorViewModel(
        note: nil,
        noteType: .url,
        onSave: { _, _ in },
        onCancel: {}
    )
    
    // Add some sample metadata
    viewModel.metadata["title"] = "Example Website"
    viewModel.metadata["cachedAt"] = "2024-01-15T10:30:00Z"
    viewModel.metadata["contentLength"] = 1024
    
    return MetadataSectionView(viewModel: viewModel)
        .padding()
        .frame(width: 400)
}
