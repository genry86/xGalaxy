//
//  TagRowView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Individual tag row view
struct TagRowView: View {
    
    // MARK: - Properties
    
    /// Tag to display
    let tag: Tag
    
    /// Whether this tag is selected
    let isSelected: Bool
    
    /// Action when tag is selected
    let onSelect: () -> Void
    
    /// Action when tag is edited
    let onEdit: () -> Void
    
    /// Action when tag is deleted
    let onDelete: () -> Void
    
    /// Action when favorite is toggled
    let onToggleFavorite: () -> Void
    
    // MARK: - State
    
    /// Hover state for showing action buttons
    @State private var isHovered = false
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 8) {
            // Tag color indicator
            Circle()
                .fill(tag.color)
                .frame(width: 12, height: 12)
            
            // Tag content
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(tag.name)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    // Chain count
                    Text("\(tag.chainCount)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(.tertiaryLabelColor).opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                
                // Age information
                Text(DateUtility.contentAgeDescription(createdAt: tag.createdAt, updatedAt: tag.updatedAt))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            
            // Action buttons (shown on hover)
            if isHovered || tag.isFavorite {
                HStack(spacing: 4) {
                    // Favorite button
                    ListRowFavoriteButton(
                        isFavorite: .constant(tag.isFavorite),
                        action: onToggleFavorite
                    )
                    
                    // Edit button
                    if isHovered {
                        Button(action: onEdit) {
                            Image(systemName: "pencil")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // Delete button
                    if isHovered {
                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.system(size: 10))
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isSelected ? Color(.selectedControlColor) : Color.clear)
        )
        .onTapGesture {
            onSelect()
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .contextMenu {
            contextMenuContent
        }
    }
    
    // MARK: - Context Menu
    
    @ViewBuilder
    private var contextMenuContent: some View {
        Button("Edit Tag") {
            onEdit()
        }
        
        Button(tag.isFavorite ? "Remove from Favorites" : "Add to Favorites") {
            onToggleFavorite()
        }
        
        Divider()
        
        Button("Delete Tag", role: .destructive) {
            onDelete()
        }
    }
}
