import Foundation

/// Extensions for String type providing utility methods
extension String {
    
    // MARK: - Validation
    
    /// Check if string is not empty after trimming whitespace
    /// - Returns: True if string has meaningful content
    var isNotEmptyTrimmed: Bool {
        return !self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// Check if string is a valid URL
    /// - Returns: True if string represents a valid URL
    var isValidURL: Bool {
        let trimmed = self.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        
        // Try with the string as-is first
        if let url = URL(string: trimmed), url.scheme != nil, url.host != nil {
            return true
        }
        
        // Try adding https:// prefix if no scheme present
        let withHTTPS = trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") ? trimmed : "https://" + trimmed
        if let url = URL(string: withHTTPS), url.scheme != nil, url.host != nil {
            return true
        }
        
        return false
    }
    
    /// Check if string is a valid email address
    /// - Returns: True if string is a valid email format
    var isValidEmail: Bool {
        let emailRegex = #"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: self)
    }
    
    // MARK: - Content Processing
    
    /// Truncate string to specified length with ellipsis
    /// - Parameter length: Maximum length including ellipsis
    /// - Returns: Truncated string with "..." if needed
    func truncated(to length: Int) -> String {
        if self.count <= length {
            return self
        }
        let endIndex = self.index(self.startIndex, offsetBy: max(0, length - 3))
        return String(self[..<endIndex]) + "..."
    }
    
    /// Extract first line from multiline string
    /// - Returns: First line of the string
    var firstLine: String {
        return self.components(separatedBy: .newlines).first ?? ""
    }
    
    /// Count words in string
    /// - Returns: Number of words
    var wordCount: Int {
        let words = self.components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !$0.isEmpty }.count
    }
    
    /// Count lines in string
    /// - Returns: Number of lines
    var lineCount: Int {
        return self.components(separatedBy: .newlines).count
    }
    
    /// Remove extra whitespace and normalize line breaks
    /// - Returns: Cleaned string
    var normalized: String {
        return self.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                  .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MARK: - Search and Highlighting
    
    /// Check if string contains another string (case-insensitive)
    /// - Parameter other: String to search for
    /// - Returns: True if contains the other string
    func containsIgnoringCase(_ other: String) -> Bool {
        return self.localizedCaseInsensitiveContains(other)
    }
    
    /// Get ranges of substring occurrences
    /// - Parameter substring: Substring to find
    /// - Returns: Array of ranges where substring occurs
    func ranges(of substring: String) -> [Range<String.Index>] {
        var ranges: [Range<String.Index>] = []
        var searchStartIndex = self.startIndex
        
        while searchStartIndex < self.endIndex,
              let range = self.range(of: substring, range: searchStartIndex..<self.endIndex) {
            ranges.append(range)
            searchStartIndex = range.upperBound
        }
        
        return ranges
    }
    
    /// Highlight occurrences of substring
    /// - Parameters:
    ///   - substring: Substring to highlight
    ///   - prefix: Prefix for highlighting (e.g., "<mark>")
    ///   - suffix: Suffix for highlighting (e.g., "</mark>")
    /// - Returns: String with highlighted occurrences
    func highlighting(_ substring: String, with prefix: String = "**", and suffix: String = "**") -> String {
        guard !substring.isEmpty else { return self }
        
        return self.replacingOccurrences(
            of: substring,
            with: "\(prefix)\(substring)\(suffix)",
            options: .caseInsensitive
        )
    }
    
    // MARK: - File Operations
    
    /// Convert string to safe filename
    /// - Returns: String safe for use as filename
    var safeFilename: String {
        let invalidCharacters = CharacterSet(charactersIn: ":/\\?%*|\"<>")
        return self.components(separatedBy: invalidCharacters).joined(separator: "_")
                  .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Generate slug from string (URL-friendly)
    /// - Returns: Lowercase string with spaces replaced by dashes
    var slug: String {
        return self.lowercased()
                  .components(separatedBy: .whitespacesAndNewlines)
                  .joined(separator: "-")
                  .components(separatedBy: CharacterSet.alphanumerics.inverted)
                  .filter { !$0.isEmpty }
                  .joined(separator: "-")
    }
    
    // MARK: - Encoding/Decoding
    
    /// Convert string to Base64 encoded string
    /// - Returns: Base64 encoded string
    var base64Encoded: String? {
        return self.data(using: .utf8)?.base64EncodedString()
    }
    
    /// Decode Base64 string
    /// - Returns: Decoded string or nil if invalid
    var base64Decoded: String? {
        guard let data = Data(base64Encoded: self) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    // MARK: - JSON Operations
    
    /// Parse string as JSON and return dictionary
    /// - Returns: Dictionary representation or nil if invalid JSON
    var jsonDictionary: [String: Any]? {
        guard let data = self.data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }
    
    /// Parse string as JSON and return array
    /// - Returns: Array representation or nil if invalid JSON
    var jsonArray: [Any]? {
        guard let data = self.data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: data) as? [Any]
    }
    
    // MARK: - Code Formatting
    
    /// Detect programming language from content
    /// - Returns: Probable programming language or nil
    var detectedProgrammingLanguage: String? {
        let content = self.lowercased()
        
        // Simple heuristics for language detection
        if content.contains("import ") && content.contains("func ") {
            return "swift"
        } else if content.contains("function ") || content.contains("const ") || content.contains("let ") {
            return "javascript"
        } else if content.contains("def ") && content.contains("import ") {
            return "python"
        } else if content.contains("#include") || content.contains("int main") {
            return "c"
        } else if content.contains("class ") && content.contains("public ") {
            return "java"
        } else if content.contains("<html") || content.contains("<!doctype") {
            return "html"
        } else if content.contains("body {") || content.contains(".class") {
            return "css"
        }
        
        return nil
    }
    
    /// Format as code block with syntax highlighting
    /// - Parameter language: Programming language for syntax highlighting
    /// - Returns: Formatted code string
    func asCodeBlock(language: String? = nil) -> String {
        let lang = language ?? self.detectedProgrammingLanguage ?? ""
        return "```\(lang)\n\(self)\n```"
    }
    
    // MARK: - Text Analysis
    
    /// Calculate reading time estimate
    /// - Parameter wordsPerMinute: Average reading speed (default: 200)
    /// - Returns: Estimated reading time in minutes
    func estimatedReadingTime(wordsPerMinute: Int = 200) -> Int {
        let words = self.wordCount
        return max(1, words / wordsPerMinute)
    }
    
    /// Extract URLs from text
    /// - Returns: Array of URL strings found in text
    var extractedURLs: [String] {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let matches = detector?.matches(in: self, range: NSRange(location: 0, length: self.utf16.count))
        
        return matches?.compactMap { match in
            guard let range = Range(match.range, in: self) else { return nil }
            return String(self[range])
        } ?? []
    }
}
