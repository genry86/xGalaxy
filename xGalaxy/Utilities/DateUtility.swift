import Foundation

/// Utility class for date formatting and manipulation operations
struct DateUtility {
    
    // MARK: - Date Formatters
    
    /// Shared relative date formatter for displaying human-readable relative dates
    static let relativeDateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.dateTimeStyle = .named
        return formatter
    }()
    
    /// Shared date formatter for detailed timestamps
    static let detailedDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
    
    /// Shared date formatter for compact display
    static let compactDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
    
    /// ISO8601 formatter for data persistence
    static let iso8601Formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
    
    // MARK: - Public Methods
    
    /// Format date as relative time (e.g., "2 hours ago", "yesterday")
    /// - Parameter date: Date to format
    /// - Returns: Relative time string
    static func relativeTimeString(from date: Date) -> String {
        return relativeDateFormatter.localizedString(for: date, relativeTo: Date())
    }
    
    /// Format date with detailed timestamp
    /// - Parameter date: Date to format
    /// - Returns: Detailed date string
    static func detailedDateString(from date: Date) -> String {
        return detailedDateFormatter.string(from: date)
    }
    
    /// Format date in compact format
    /// - Parameter date: Date to format
    /// - Returns: Compact date string
    static func compactDateString(from date: Date) -> String {
        return compactDateFormatter.string(from: date)
    }
    
    /// Format date as ISO8601 string for storage
    /// - Parameter date: Date to format
    /// - Returns: ISO8601 formatted string
    static func iso8601String(from date: Date) -> String {
        return iso8601Formatter.string(from: date)
    }
    
    /// Parse ISO8601 string to date
    /// - Parameter string: ISO8601 formatted string
    /// - Returns: Parsed date or nil if invalid
    static func dateFromISO8601String(_ string: String) -> Date? {
        return iso8601Formatter.date(from: string)
    }
    
    /// Check if date is today
    /// - Parameter date: Date to check
    /// - Returns: True if date is today
    static func isToday(_ date: Date) -> Bool {
        return Calendar.current.isDateInToday(date)
    }
    
    /// Check if date is yesterday
    /// - Parameter date: Date to check
    /// - Returns: True if date is yesterday
    static func isYesterday(_ date: Date) -> Bool {
        return Calendar.current.isDateInYesterday(date)
    }
    
    /// Check if date is within the last week
    /// - Parameter date: Date to check
    /// - Returns: True if date is within last 7 days
    static func isThisWeek(_ date: Date) -> Bool {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return date >= weekAgo
    }
    
    /// Get time interval description (e.g., "5 minutes", "2 hours")
    /// - Parameter timeInterval: Time interval in seconds
    /// - Returns: Human-readable time interval string
    static func timeIntervalDescription(_ timeInterval: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.year, .month, .day, .hour, .minute, .second]
        formatter.unitsStyle = .full
        formatter.maximumUnitCount = 2
        
        return formatter.string(from: timeInterval) ?? "Unknown"
    }
    
    /// Get smart date display based on recency
    /// - Parameter date: Date to format
    /// - Returns: Smart formatted date string
    static func smartDateDisplay(for date: Date) -> String {
        if isToday(date) {
            let timeFormatter = DateFormatter()
            timeFormatter.timeStyle = .short
            return "Today, \(timeFormatter.string(from: date))"
        } else if isYesterday(date) {
            let timeFormatter = DateFormatter()
            timeFormatter.timeStyle = .short
            return "Yesterday, \(timeFormatter.string(from: date))"
        } else if isThisWeek(date) {
            let dayFormatter = DateFormatter()
            dayFormatter.dateFormat = "EEEE"
            let timeFormatter = DateFormatter()
            timeFormatter.timeStyle = .short
            return "\(dayFormatter.string(from: date)), \(timeFormatter.string(from: date))"
        } else {
            return detailedDateString(from: date)
        }
    }
    
    /// Calculate age of content based on creation and update dates
    /// - Parameters:
    ///   - createdAt: Creation date
    ///   - updatedAt: Last update date
    /// - Returns: Content age description
    static func contentAgeDescription(createdAt: Date, updatedAt: Date) -> String {
        let createdAgo = relativeTimeString(from: createdAt)
        
        if Calendar.current.compare(createdAt, to: updatedAt, toGranularity: .minute) == .orderedSame {
            return "Created \(createdAgo)"
        } else {
            let updatedAgo = relativeTimeString(from: updatedAt)
            return "Updated \(updatedAgo)"
        }
    }
}
