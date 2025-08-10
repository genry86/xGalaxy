//
//  TextNoteView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Text note content view
struct TextNoteView: View {
    let note: Note
    
    var body: some View {
        Text(note.content.isEmpty ? "Empty text note" : note.content)
            .font(.body)
            .foregroundStyle(note.content.isEmpty ? .tertiary : .primary)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
