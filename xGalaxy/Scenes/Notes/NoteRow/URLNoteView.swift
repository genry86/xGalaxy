//
//  URLNoteView.swift
//  xGalaxy
//
//  Created by Genry on 08.08.2025.
//

import SwiftUI

/// URL note content view
struct URLNoteView: View {
    let note: Note
    @EnvironmentObject private var appSession: AppSession
    @State private var showingPreview = false
    @State private var cachedContent: CachedContent?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // URL header
            HStack {
                Image(systemName: "link")
                    .font(.system(size: 16))
                    .foregroundStyle(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    if let title = note.getMetadataValue(forKey: "title", type: String.self) {
                        Text(title)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .lineLimit(2)
                    } else {
                        Text("URL")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                    }
                    
                    Text(note.content)
                        .font(.caption)
                        .foregroundStyle(.blue)
                        .lineLimit(1)
                }
                
                Spacer()
                
                // Preview button (if cached content available)
                if cachedContent != nil {
                    Button(action: { showingPreview.toggle() }) {
                        Image(systemName: showingPreview ? "eye.slash" : "eye")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Toggle Preview")
                }
                
                // Open in browser button
                Button(action: openURL) {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 16))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Open in Browser")
            }
            
            // Cached content indicator
            if let cachedAt = note.getMetadataValue(forKey: "cachedAt", type: String.self),
               let cachedDate = DateUtility.dateFromISO8601String(cachedAt) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.green)
                    
                    Text("Cached \(DateUtility.relativeTimeString(from: cachedDate))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    if let contentLength = note.getMetadataValue(forKey: "contentLength", type: Int.self) {
                        Text(FileUtility.formatFileSize(Int64(contentLength)))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            
            // Content preview
            if showingPreview, let cachedContent = cachedContent {
                contentPreviewView(cachedContent)
            }
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .onAppear {
            loadCachedContent()
        }
    }
    
    // MARK: - Content Preview
    
    @ViewBuilder
    private func contentPreviewView(_ content: CachedContent) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Preview")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Button("Hide") {
                    showingPreview = false
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            
            if let htmlContent = content.htmlContent {
                ScrollView {
                    // Simple HTML content display
                    // In a real app, you'd use WKWebView for proper rendering
                    Text(extractTextFromHTML(htmlContent))
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 200)
                .padding(8)
                .background(Color(.textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(.separatorColor), lineWidth: 0.5)
                )
            } else {
                Text("No cached content available")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Private Methods
    
    private func openURL() {
        if let url = URL(string: note.content) {
            NSWorkspace.shared.open(url)
        }
    }
    
    private func loadCachedContent() {
        cachedContent = URLCacheManager.shared.getCachedContent(for: note.content)
    }
    
    /// Extract readable text from HTML (simple implementation)
    /// - Parameter html: HTML string
    /// - Returns: Plain text content
    private func extractTextFromHTML(_ html: String) -> String {
        // Remove HTML tags and decode entities (basic implementation)
        var text = html
        
        // Remove script and style tags with their content
        text = text.replacingOccurrences(of: "<script[^>]*>[\\s\\S]*?</script>", with: "", options: .regularExpression)
        text = text.replacingOccurrences(of: "<style[^>]*>[\\s\\S]*?</style>", with: "", options: .regularExpression)
        
        // Remove HTML tags
        text = text.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        
        // Decode basic HTML entities
        text = text.replacingOccurrences(of: "&nbsp;", with: " ")
        text = text.replacingOccurrences(of: "&lt;", with: "<")
        text = text.replacingOccurrences(of: "&gt;", with: ">")
        text = text.replacingOccurrences(of: "&amp;", with: "&")
        text = text.replacingOccurrences(of: "&quot;", with: "\"")
        
        // Clean up whitespace
        text = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Limit length for preview
        if text.count > 500 {
            text = String(text.prefix(500)) + "..."
        }
        
        return text.isEmpty ? "No readable content available" : text
    }
}
