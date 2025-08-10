import SwiftUI

/// Action buttons component for note editor
struct ActionButtonsView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: NoteEditorViewModel
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 12) {
            // Cancel button
            Button("Cancel") {
                viewModel.cancelEditing()
            }
            .buttonStyle(.bordered)
            .keyboardShortcut(.escape)
            
            Spacer()
            
            // Save button
            LoadingButton(
                title: viewModel.isCreating ? "Create" : "Save",
                isLoading: viewModel.isLoadingURL,
                isDisabled: !viewModel.isFormValid,
                action: viewModel.saveNote
            )
            .keyboardShortcut(.return)
        }
    }
}

// MARK: - Preview

#Preview("Action Buttons") {
    let viewModel = NoteEditorViewModel(
        note: nil,
        noteType: .text,
        onSave: { _, _ in },
        onCancel: {}
    )
    
    return ActionButtonsView(viewModel: viewModel)
        .padding()
        .frame(width: 400)
}
