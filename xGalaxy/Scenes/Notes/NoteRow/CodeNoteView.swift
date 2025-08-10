//
//  CodeNoteView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Code note content view
struct CodeNoteView: View {
    let note: Note
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Text(note.content.isEmpty ? "Empty code note" : note.content)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(note.content.isEmpty ? .tertiary : .primary)
                .textSelection(.enabled)
                .padding(8)
                .background(Color(.controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }
    }
}
