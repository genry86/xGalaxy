//
//  Untitled.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Video note content view
struct VideoNoteView: View {
    let note: Note
    @State private var isPlaying = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "video")
                    .font(.system(size: 24))
                    .foregroundStyle(.red)
                
                VStack(alignment: .leading) {
                    Text(note.getMetadataValue(forKey: "filename", type: String.self) ?? "Video")
                        .font(.subheadline)
                    
                    HStack {
                        if let duration = note.getMetadataValue(forKey: "duration", type: Double.self) {
                            Text(DateUtility.timeIntervalDescription(duration))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        if let fileSize = note.getMetadataValue(forKey: "fileSize", type: Int.self) {
                            Text("• \(FileUtility.formatFileSize(Int64(fileSize)))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Play button
                Button(action: playVideo) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .disabled(videoFilePath == nil)
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            if !note.content.isEmpty {
                Text(note.content)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var videoFilePath: String? {
        if !note.content.isEmpty && FileUtility.fileExists(at: URL(fileURLWithPath: note.content)) {
            return note.content
        }
        return note.getMetadataValue(forKey: "videoPath", type: String.self)
    }
    
    // MARK: - Private Methods
    
    private func playVideo() {
        guard let videoPath = videoFilePath else { return }
        
        let videoURL = URL(fileURLWithPath: videoPath)
        
        // Open video with default app (QuickTime, VLC, etc.)
        NSWorkspace.shared.open(videoURL)
        
        isPlaying = true
        
        // Auto-reset after a delay (simulated)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            isPlaying = false
        }
    }
}
