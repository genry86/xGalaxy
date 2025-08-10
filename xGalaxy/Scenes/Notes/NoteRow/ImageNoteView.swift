//
//  ImageNoteView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Image note content view
struct ImageNoteView: View {
    let note: Note
    @EnvironmentObject private var appSession: AppSession
    @State private var showFullSize = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let imagePath = imageFilePath,
               appSession.enableImagePreview {
                // Image preview with full-size option
                VStack(alignment: .leading, spacing: 6) {
                    AsyncImage(url: URL(fileURLWithPath: imagePath)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxHeight: showFullSize ? 400 : 200)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        showFullSize.toggle()
                                    }
                                }
                                .help("Tap to \(showFullSize ? "shrink" : "expand")")
                        case .failure(_):
                            // Fallback for failed image loading
                            imageInfoDisplay
                        case .empty:
                            Rectangle()
                                .fill(Color(.controlBackgroundColor))
                                .frame(height: 100)
                                .overlay(
                                    ProgressView()
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        @unknown default:
                            imageInfoDisplay
                        }
                    }
                    
                    // Image details
                    imageDetailsView
                }
            } else {
                // Fallback display when no image preview
                imageInfoDisplay
            }
            
            // Caption text
            if let caption = note.getMetadataValue(forKey: "caption", type: String.self), !caption.isEmpty {
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            } else if !note.content.isEmpty {
                Text(note.content)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var imageFilePath: String? {
        // Check both content and metadata for image path
        if !note.content.isEmpty && FileUtility.fileExists(at: URL(fileURLWithPath: note.content)) {
            return note.content
        }
        if let imagePath = note.getMetadataValue(forKey: "imagePath", type: String.self),
           FileUtility.fileExists(at: URL(fileURLWithPath: imagePath)) {
            return imagePath
        }
        return nil
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var imageInfoDisplay: some View {
        HStack {
            Image(systemName: "photo")
                .font(.system(size: 24))
                .foregroundStyle(.secondary)
            
            VStack(alignment: .leading) {
                Text(note.getMetadataValue(forKey: "filename", type: String.self) ?? "Image")
                    .font(.subheadline)
                
                if let fileSize = note.getMetadataValue(forKey: "fileSize", type: Int.self) {
                    Text(FileUtility.formatFileSize(Int64(fileSize)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Open in external viewer button
            if let imagePath = imageFilePath {
                Button(action: { openImageExternally(imagePath) }) {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Open in external viewer")
            }
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    @ViewBuilder
    private var imageDetailsView: some View {
        HStack {
            if let filename = note.getMetadataValue(forKey: "filename", type: String.self) {
                Text(filename)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                if let fileSize = note.getMetadataValue(forKey: "fileSize", type: Int.self) {
                    Text(FileUtility.formatFileSize(Int64(fileSize)))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                
                // Expand/collapse button
                Button(action: { withAnimation { showFullSize.toggle() } }) {
                    Image(systemName: showFullSize ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help(showFullSize ? "Show smaller" : "Show larger")
                
                // Open externally button
                if let imagePath = imageFilePath {
                    Button(action: { openImageExternally(imagePath) }) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Open in external viewer")
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.controlBackgroundColor).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
    
    // MARK: - Private Methods
    
    private func openImageExternally(_ imagePath: String) {
        let imageURL = URL(fileURLWithPath: imagePath)
        NSWorkspace.shared.open(imageURL)
    }
}
