import SwiftUI

/// Note type indicator component
struct NoteTypeIndicatorView: View {
    
    // MARK: - Properties
    
    let noteType: Constants.NoteType
    
    // MARK: - Body
    
    var body: some View {
        HStack {
            Image(systemName: noteType.icon)
                .font(.system(size: 20))
                .foregroundStyle(Color.noteTypeColor(noteType))
            
            Text("\(noteType.displayName) Note")
                .font(.headline)
            
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Preview

#Preview("Note Type Indicators") {
    VStack(spacing: 12) {
        ForEach(Constants.NoteType.allCases, id: \.self) { noteType in
            NoteTypeIndicatorView(noteType: noteType)
        }
    }
    .padding()
    .frame(width: 300)
}
