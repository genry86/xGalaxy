//
//  InsertNoteButtonView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Button for inserting notes between existing notes
struct InsertNoteButtonView: View {
    
    let position: Int
    let onTap: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Rectangle()
                    .fill(Color.accentColor)
                    .frame(height: 2)
                
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.white)
                    .background(Circle().fill(Color.accentColor))
                
                Rectangle()
                    .fill(Color.accentColor)
                    .frame(height: 2)
            }
        }
        .buttonStyle(.plain)
        .opacity(isHovered ? 1.0 : 0.0)
        .animation(.easeInOut(duration: 0.2), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .frame(height: 20)
    }
}
