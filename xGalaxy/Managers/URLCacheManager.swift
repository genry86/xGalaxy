import Foundation
import Combine
import WebKit

/// Manager class for caching URL content for offline access
@MainActor
class URLCacheManager: ObservableObject {
    
    // MARK: - Properties
    
    /// Cache directory for storing URL content
    private let cacheDirectory: URL
    
    /// URLSession for network requests
    private let urlSession: URLSession
    
    /// WebView for rendering and caching web pages
    private var webView: WKWebView?
    
    /// Active cache operations
    private var activeCacheOperations: Set<UUID> = []
    
    /// Cancellable subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Singleton
    
    static let shared = URLCacheManager()
    
    // MARK: - Initialization
    
    private init() {
        // Setup cache directory
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.cacheDirectory = documentsPath.appendingPathComponent("URLCache", isDirectory: true)
        
        // Create cache directory if it doesn't exist
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        
        // Configure URLSession
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = 30
        self.urlSession = URLSession(configuration: config)
        
        setupWebView()
    }
    
    // MARK: - Public Methods
    
    /// Cache URL content for offline access
    /// - Parameters:
    ///   - urlString: URL to cache
    ///   - note: Note to associate cached content with
    /// - Returns: Publisher with cache result
    func cacheURL(_ urlString: String, for note: Note) -> AnyPublisher<CacheResult, Error> {
        guard let url = URL(string: urlString) else {
            return Fail(error: URLCacheError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        let operationId = UUID()
        activeCacheOperations.insert(operationId)
        
        return Future { [weak self] promise in
            Task { [weak self] in
                do {
                    let result = try await self?.performCacheOperation(url: url, note: note)
                    await MainActor.run {
                        self?.activeCacheOperations.remove(operationId)
                        promise(.success(result ?? CacheResult.failed))
                    }
                } catch {
                    await MainActor.run {
                        self?.activeCacheOperations.remove(operationId)
                        promise(.failure(error))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Get cached content for a URL
    /// - Parameter urlString: URL to retrieve cached content for
    /// - Returns: Cached content result
    func getCachedContent(for urlString: String) -> CachedContent? {
        guard let url = URL(string: urlString) else { return nil }
        
        let cacheKey = generateCacheKey(for: url)
        let metadataPath = cacheDirectory.appendingPathComponent("\(cacheKey)_metadata.json")
        
        guard let metadataData = try? Data(contentsOf: metadataPath),
              let metadata = try? JSONDecoder().decode(URLMetadata.self, from: metadataData) else {
            return nil
        }
        
        let contentPath = cacheDirectory.appendingPathComponent("\(cacheKey)_content.html")
        let htmlContent = try? String(contentsOf: contentPath)
        
        return CachedContent(
            url: urlString,
            title: metadata.title,
            htmlContent: htmlContent,
            cachedAt: metadata.cachedAt,
            contentLength: metadata.contentLength
        )
    }
    
    /// Check if URL is currently being cached
    /// - Parameter urlString: URL to check
    /// - Returns: True if caching is in progress
    func isCaching(_ urlString: String) -> Bool {
        return !activeCacheOperations.isEmpty
    }
    
    /// Clear cached content for a specific URL
    /// - Parameter urlString: URL to clear cache for
    func clearCache(for urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        let cacheKey = generateCacheKey(for: url)
        let metadataPath = cacheDirectory.appendingPathComponent("\(cacheKey)_metadata.json")
        let contentPath = cacheDirectory.appendingPathComponent("\(cacheKey)_content.html")
        
        try? FileManager.default.removeItem(at: metadataPath)
        try? FileManager.default.removeItem(at: contentPath)
    }
    
    /// Clear all cached content
    func clearAllCache() {
        try? FileManager.default.removeItem(at: cacheDirectory)
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    /// Get total cache size
    /// - Returns: Size in bytes
    func getCacheSize() -> Int64 {
        guard let enumerator = FileManager.default.enumerator(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        var totalSize: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let fileSize = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                totalSize += Int64(fileSize)
            }
        }
        
        return totalSize
    }
    
    // MARK: - Private Methods
    
    /// Setup WebView for page rendering
    private func setupWebView() {
        let config = WKWebViewConfiguration()
        config.processPool = WKProcessPool()
        
        webView = WKWebView(frame: .zero, configuration: config)
    }
    
    /// Perform the actual cache operation
    /// - Parameters:
    ///   - url: URL to cache
    ///   - note: Associated note
    /// - Returns: Cache result
    private func performCacheOperation(url: URL, note: Note) async throws -> CacheResult {
        // First try to fetch basic metadata
        let (data, response) = try await urlSession.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLCacheError.requestFailed
        }
        
        // Extract basic content
        let htmlString = String(data: data, encoding: .utf8) ?? ""
        let title = extractTitle(from: htmlString) ?? url.lastPathComponent
        
        // Create cache key and paths
        let cacheKey = generateCacheKey(for: url)
        let metadataPath = cacheDirectory.appendingPathComponent("\(cacheKey)_metadata.json")
        let contentPath = cacheDirectory.appendingPathComponent("\(cacheKey)_content.html")
        
        // Save content
        try htmlString.write(to: contentPath, atomically: true, encoding: .utf8)
        
        // Create and save metadata
        let metadata = URLMetadata(
            url: url.absoluteString,
            title: title,
            cachedAt: Date(),
            contentLength: data.count
        )
        
        let metadataData = try JSONEncoder().encode(metadata)
        try metadataData.write(to: metadataPath)
        
        // Update note metadata
        var noteMetadata = note.metadataDict
        noteMetadata["title"] = title
        noteMetadata["cachedAt"] = ISO8601DateFormatter().string(from: Date())
        noteMetadata["contentLength"] = data.count
        note.updateMetadata(noteMetadata)
        
        return .success(title: title, contentLength: data.count)
    }
    
    /// Generate cache key for URL
    /// - Parameter url: URL to generate key for
    /// - Returns: Cache key string
    private func generateCacheKey(for url: URL) -> String {
        return url.absoluteString.data(using: .utf8)?.base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-") ?? UUID().uuidString
    }
    
    /// Extract title from HTML content
    /// - Parameter html: HTML string
    /// - Returns: Extracted title or nil
    private func extractTitle(from html: String) -> String? {
        let titlePattern = #"<title[^>]*>(.*?)</title>"#
        let regex = try? NSRegularExpression(pattern: titlePattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        
        if let match = regex?.firstMatch(in: html, range: range),
           let titleRange = Range(match.range(at: 1), in: html) {
            let title = String(html[titleRange])
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\n", with: " ")
                .replacingOccurrences(of: "  ", with: " ")
            return title.isEmpty ? nil : title
        }
        
        return nil
    }
}

// MARK: - Supporting Types

/// URL cache operation result
enum CacheResult {
    case success(title: String, contentLength: Int)
    case failed
}

/// Cached content structure
struct CachedContent {
    let url: String
    let title: String
    let htmlContent: String?
    let cachedAt: Date
    let contentLength: Int
}

/// URL metadata for caching
struct URLMetadata: Codable {
    let url: String
    let title: String
    let cachedAt: Date
    let contentLength: Int
}

/// URL cache errors
enum URLCacheError: Error, LocalizedError {
    case invalidURL
    case requestFailed
    case cacheWriteFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL provided"
        case .requestFailed:
            return "Failed to fetch URL content"
        case .cacheWriteFailed:
            return "Failed to write cached content"
        }
    }
}
