//
//  NoteTypePickerView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Note type picker overlay
struct NoteTypePickerView: View {
    
    let onSelectType: (Constants.NoteType) -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Choose Note Type")
                .font(.headline)
                .foregroundStyle(.primary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(Constants.NoteType.allCases) { noteType in
                    Button(action: { onSelectType(noteType) }) {
                        VStack(spacing: 8) {
                            Image(systemName: noteType.icon)
                                .font(.system(size: 24))
                                .foregroundStyle(Color.noteTypeColor(noteType))
                            
                            Text(noteType.displayName)
                                .font(.caption)
                                .foregroundStyle(.primary)
                        }
                        .frame(width: 80, height: 60)
                        .background(Color(.controlBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(.separatorColor), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(20)
        .background(Color(.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 10)
    }
}
