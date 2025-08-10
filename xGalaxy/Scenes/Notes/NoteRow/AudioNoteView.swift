//
//  AudioNoteView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// Audio note content view
struct AudioNoteView: View {
    let note: Note
    @State private var isPlaying = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "waveform")
                    .font(.system(size: 24))
                    .foregroundStyle(.orange)
                
                VStack(alignment: .leading) {
                    Text(note.getMetadataValue(forKey: "filename", type: String.self) ?? "Audio Recording")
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
                
                // Play/Pause button
                Button(action: togglePlayback) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .disabled(audioFilePath == nil)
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
    
    private var audioFilePath: String? {
        if !note.content.isEmpty && FileUtility.fileExists(at: URL(fileURLWithPath: note.content)) {
            return note.content
        }
        return note.getMetadataValue(forKey: "audioPath", type: String.self)
    }
    
    // MARK: - Private Methods
    
    private func togglePlayback() {
        guard let audioPath = audioFilePath else { return }
        
        let audioURL = URL(fileURLWithPath: audioPath)
        
        if isPlaying {
            // Stop audio playback
            // In a real app, you'd use AVAudioPlayer or similar
            NSWorkspace.shared.selectFile(audioPath, inFileViewerRootedAtPath: "")
            isPlaying = false
        } else {
            // Start audio playback
            // For now, open with default app
            NSWorkspace.shared.open(audioURL)
            isPlaying = true
            
            // Auto-reset after a delay (simulated)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                isPlaying = false
            }
        }
    }
}
