import SwiftUI

/// Text editor component for note content
struct TextEditorView: View {
    
    // MARK: - Properties
    
    /// Content binding
    @Binding var content: String
    
    /// Note type for styling
    let noteType: Constants.NoteType
    
    /// Focus state
    @FocusState.Binding var isContentFieldFocused: Bool
    
    // MARK: - Body
    
    var body: some View {
        TextEditor(text: $content)
            .font(noteType == .code ? .system(.body, design: .monospaced) : .body)
            .scrollContentBackground(.hidden)
            .background(Color(.textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(.separatorColor), lineWidth: 1)
            )
            .frame(minHeight: 200, maxHeight: 300)
            .focused($isContentFieldFocused)
    }
}

// MARK: - Preview

#Preview("Text Editor") {
    @FocusState var focused: Bool
    
    return TextEditorView(
        content: .constant("Sample text content..."),
        noteType: .text,
        isContentFieldFocused: $focused
    )
    .padding()
    .frame(width: 400, height: 300)
}

#Preview("Code Editor") {
    @FocusState var focused: Bool
    
    return TextEditorView(
        content: .constant("func example() {\n    print(\"Hello, World!\")\n}"),
        noteType: .code,
        isContentFieldFocused: $focused
    )
    .padding()
    .frame(width: 400, height: 300)
}
