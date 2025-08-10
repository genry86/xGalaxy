//
//  ChainRowView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Individual chain row view
struct ChainRowView: View {
    
    // MARK: - Properties
    
    /// Chain to display
    let chain: Chain
    
    /// Whether this chain is selected
    let isSelected: Bool
    
    /// Action when chain is selected
    let onSelect: () -> Void
    
    /// Action when chain is edited
    let onEdit: () -> Void
    
    /// Action when chain is deleted
    let onDelete: () -> Void
    
    /// Action when favorite is toggled
    let onToggleFavorite: () -> Void
    
    // MARK: - State
    
    /// Hover state for showing action buttons
    @State private var isHovered = false
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 12) {
            // Chain icon or placeholder
            iconSection
            
            // Chain content
            VStack(alignment: .leading, spacing: 4) {
                // Name and note count
                HStack {
                    Text(chain.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    // Note count
                    Text("\(chain.noteCount)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(.tertiaryLabelColor).opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                
                // Description
                if !chain.chainDescription.isEmpty {
                    Text(chain.chainDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                // Tags
                if !chain.tags.isEmpty {
                    tagsView
                }
                
                // Age information
                Text(DateUtility.contentAgeDescription(createdAt: chain.createdAt, updatedAt: chain.lastActivity))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            
            // Action buttons (shown on hover)
            if isHovered || chain.isFavorite {
                actionButtons
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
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
    
    // MARK: - Icon Section
    
    @ViewBuilder
    private var iconSection: some View {
        if let icon = chain.icon {
            icon
                .font(.system(size: 20))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 24)
        } else {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(.tertiaryLabelColor).opacity(0.3))
                .frame(width: 24, height: 24)
        }
    }
    
    // MARK: - Tags View
    
    @ViewBuilder
    private var tagsView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(chain.tags.prefix(3), id: \.id) { tag in
                    HStack(spacing: 2) {
                        Circle()
                            .fill(tag.color)
                            .frame(width: 6, height: 6)
                        
                        Text(tag.name)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color(.quaternaryLabelColor).opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                
                if chain.tags.count > 3 {
                    Text("+\(chain.tags.count - 3)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
    
    // MARK: - Action Buttons
    
    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 4) {
            // Favorite button
            ListRowFavoriteButton(
                isFavorite: .constant(chain.isFavorite),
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
    
    // MARK: - Context Menu
    
    @ViewBuilder
    private var contextMenuContent: some View {
        Button("Edit Chain") {
            onEdit()
        }
        
        Button(chain.isFavorite ? "Remove from Favorites" : "Add to Favorites") {
            onToggleFavorite()
        }
        
        Divider()
        
        Button("Delete Chain", role: .destructive) {
            onDelete()
        }
    }
}
