import SwiftUI

/// URL editor component for URL note content
struct URLEditorView: View {
    
    // MARK: - Properties
    
    /// View model for note editor
    @ObservedObject var viewModel: NoteEditorViewModel
    
    /// App session for settings
    @EnvironmentObject private var appSession: AppSession
    
    /// Focus state
    @FocusState.Binding var isContentFieldFocused: Bool
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            urlInputSection
            
            if !viewModel.content.isEmpty {
                urlActionsSection
            }
            
            // URL preview if available
            if let title = viewModel.metadata["title"] as? String {
                URLPreviewView(
                    title: title,
                    url: viewModel.content,
                    metadata: viewModel.metadata,
                    isLoading: viewModel.isLoadingURL,
                    onRefresh: viewModel.loadURLPreview
                )
            }
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var urlInputSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("Enter URL (e.g., apple.com or https://apple.com)", text: $viewModel.content)
                .textFieldStyle(.roundedBorder)
                .focused($isContentFieldFocused)
                .onSubmit {
                    if !viewModel.content.isEmpty && appSession.enableURLCaching {
                        viewModel.loadURLPreview()
                    }
                }
            
            Text("You can enter a URL with or without https://")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }
    
    @ViewBuilder
    private var urlActionsSection: some View {
        HStack {
            if appSession.enableURLCaching {
                LoadingButton(
                    title: viewModel.metadata["title"] != nil ? "Refresh Preview" : "Load Preview",
                    isLoading: viewModel.isLoadingURL,
                    action: viewModel.loadURLPreview
                )
            }
            
            Button("Test in Browser") {
                viewModel.testURLInBrowser()
            }
            .buttonStyle(.bordered)
            
            // Simple test button for debugging
            Button("Quick Test") {
                viewModel.testSimpleURL()
            }
            .buttonStyle(.bordered)
            .foregroundStyle(.secondary)
            
            Spacer()
        }
    }
}

// MARK: - URL Preview Component

/// URL preview display component
struct URLPreviewView: View {
    
    // MARK: - Properties
    
    let title: String
    let url: String
    let metadata: [String: Any]
    let isLoading: Bool
    let onRefresh: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            previewHeader
            previewContent
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var previewHeader: some View {
        HStack {
            Text("Preview:")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            if let _ = metadata["cachedAt"] as? String {
                Text("Cached")
                    .font(.caption2)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.green.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
    }
    
    @ViewBuilder
    private var previewContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "link")
                    .foregroundStyle(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .lineLimit(2)
                    
                    Text(url)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Refresh preview button
                Button(action: onRefresh) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .disabled(isLoading)
            }
            
            // Show content length if available
            if let contentLength = metadata["contentLength"] as? Int {
                HStack {
                    Image(systemName: "doc.text")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                    
                    Text("Content: \(FileUtility.formatFileSize(Int64(contentLength)))")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.green.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Preview

#Preview("URL Editor") {
    @FocusState var focused: Bool
    
    let viewModel = NoteEditorViewModel(
        note: nil,
        noteType: .url,
        onSave: { _, _ in },
        onCancel: {}
    )
    
    return URLEditorView(
        viewModel: viewModel,
        isContentFieldFocused: $focused
    )
    .environmentObject(AppSession.shared)
    .padding()
    .frame(width: 500, height: 400)
}
