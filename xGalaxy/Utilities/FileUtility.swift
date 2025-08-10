import Foundation
import UniformTypeIdentifiers

/// Utility class for file operations and management
struct FileUtility {
    
    // MARK: - File Size Formatting
    
    /// Format file size in human-readable format
    /// - Parameter bytes: Size in bytes
    /// - Returns: Formatted size string (e.g., "1.2 MB")
    static func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useKB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
    
    /// Get file size for given URL
    /// - Parameter url: File URL
    /// - Returns: File size in bytes or nil if unable to determine
    static func getFileSize(at url: URL) -> Int64? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.size] as? Int64
        } catch {
            return nil
        }
    }
    
    // MARK: - File Type Detection
    
    /// Get file type from URL
    /// - Parameter url: File URL
    /// - Returns: UTType for the file
    static func getFileType(from url: URL) -> UTType {
        return UTType(filenameExtension: url.pathExtension) ?? .data
    }
    
    /// Check if file is an image
    /// - Parameter url: File URL
    /// - Returns: True if file is an image type
    static func isImageFile(_ url: URL) -> Bool {
        let fileType = getFileType(from: url)
        return fileType.conforms(to: .image)
    }
    
    /// Check if file is a video
    /// - Parameter url: File URL
    /// - Returns: True if file is a video type
    static func isVideoFile(_ url: URL) -> Bool {
        let fileType = getFileType(from: url)
        return fileType.conforms(to: .movie)
    }
    
    /// Check if file is an audio file
    /// - Parameter url: File URL
    /// - Returns: True if file is an audio type
    static func isAudioFile(_ url: URL) -> Bool {
        let fileType = getFileType(from: url)
        return fileType.conforms(to: .audio)
    }
    
    /// Get appropriate note type for file
    /// - Parameter url: File URL
    /// - Returns: Suggested note type based on file
    static func suggestedNoteType(for url: URL) -> Constants.NoteType {
        if isImageFile(url) {
            return .image
        } else if isVideoFile(url) {
            return .video
        } else if isAudioFile(url) {
            return .audio
        } else {
            return .text
        }
    }
    
    // MARK: - File Name Operations
    
    /// Generate safe filename from string
    /// - Parameter string: Input string
    /// - Returns: Safe filename string
    static func safeFilename(from string: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: ":/\\?%*|\"<>")
        return string.components(separatedBy: invalidCharacters).joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Generate unique filename if file already exists
    /// - Parameters:
    ///   - url: Desired file URL
    ///   - increment: Starting increment number
    /// - Returns: Unique file URL
    static func uniqueFileURL(_ url: URL, increment: Int = 1) -> URL {
        if !FileManager.default.fileExists(atPath: url.path) {
            return url
        }
        
        let directory = url.deletingLastPathComponent()
        let filename = url.deletingPathExtension().lastPathComponent
        let fileExtension = url.pathExtension
        
        let newFilename = "\(filename)_\(increment)"
        let newURL = directory.appendingPathComponent(newFilename).appendingPathExtension(fileExtension)
        
        return uniqueFileURL(newURL, increment: increment + 1)
    }
    
    // MARK: - Directory Operations
    
    /// Get documents directory URL
    /// - Returns: Documents directory URL
    static func documentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    /// Get temporary directory URL
    /// - Returns: Temporary directory URL
    static func temporaryDirectory() -> URL {
        return FileManager.default.temporaryDirectory
    }
    
    /// Create directory if it doesn't exist
    /// - Parameter url: Directory URL to create
    /// - Throws: File system error
    static func createDirectoryIfNeeded(at url: URL) throws {
        if !FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
    
    /// Get app-specific directory for storing files
    /// - Parameter subdirectory: Optional subdirectory name
    /// - Returns: App directory URL
    static func appDirectory(subdirectory: String? = nil) -> URL {
        let baseDirectory = documentsDirectory().appendingPathComponent("xGalaxy")
        
        if let subdirectory = subdirectory {
            return baseDirectory.appendingPathComponent(subdirectory)
        }
        
        return baseDirectory
    }
    
    // MARK: - File Content Operations
    
    /// Read text content from file
    /// - Parameter url: File URL
    /// - Returns: Text content or nil if unable to read
    static func readTextContent(from url: URL) -> String? {
        return try? String(contentsOf: url, encoding: .utf8)
    }
    
    /// Write text content to file
    /// - Parameters:
    ///   - content: Text content to write
    ///   - url: Destination file URL
    /// - Throws: File system error
    static func writeTextContent(_ content: String, to url: URL) throws {
        try createDirectoryIfNeeded(at: url.deletingLastPathComponent())
        try content.write(to: url, atomically: true, encoding: .utf8)
    }
    
    /// Copy file to app directory
    /// - Parameters:
    ///   - sourceURL: Source file URL
    ///   - subdirectory: Optional subdirectory within app directory
    /// - Returns: Destination URL of copied file
    /// - Throws: File system error
    static func copyFileToAppDirectory(_ sourceURL: URL, subdirectory: String? = nil) throws -> URL {
        let appDir = appDirectory(subdirectory: subdirectory)
        try createDirectoryIfNeeded(at: appDir)
        
        let destinationURL = uniqueFileURL(appDir.appendingPathComponent(sourceURL.lastPathComponent))
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
        
        return destinationURL
    }
    
    /// Delete file if it exists
    /// - Parameter url: File URL to delete
    /// - Returns: True if file was deleted or didn't exist
    static func deleteFileIfExists(at url: URL) -> Bool {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return true
        }
        
        do {
            try FileManager.default.removeItem(at: url)
            return true
        } catch {
            return false
        }
    }
    
    // MARK: - File Validation
    
    /// Check if file exists at URL
    /// - Parameter url: File URL
    /// - Returns: True if file exists
    static func fileExists(at url: URL) -> Bool {
        return FileManager.default.fileExists(atPath: url.path)
    }
    
    /// Validate file accessibility
    /// - Parameter url: File URL
    /// - Returns: True if file is accessible for reading
    static func isFileAccessible(_ url: URL) -> Bool {
        return FileManager.default.isReadableFile(atPath: url.path)
    }
    
    /// Get file creation date
    /// - Parameter url: File URL
    /// - Returns: File creation date or nil
    static func getFileCreationDate(at url: URL) -> Date? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.creationDate] as? Date
        } catch {
            return nil
        }
    }
    
    /// Get file modification date
    /// - Parameter url: File URL
    /// - Returns: File modification date or nil
    static func getFileModificationDate(at url: URL) -> Date? {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.modificationDate] as? Date
        } catch {
            return nil
        }
    }
}
