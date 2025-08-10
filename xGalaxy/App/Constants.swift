import SwiftUI

/// Constants class to store general constants and settings for the app
struct Constants {
    
    /// UI Layout constants
    struct Layout {
        static let sidebarWidth: CGFloat = 240
        static let contentWidth: CGFloat = 300
        static let minDetailWidth: CGFloat = 400
        static let noteMinHeight: CGFloat = 50
        static let noteSpacing: CGFloat = 8
        static let searchBarHeight: CGFloat = 36
    }
    
    /// Color definitions
    struct Colors {
        static let defaultTagColor = Color.blue
        static let favoriteColor = Color.yellow
        static let deleteColor = Color.red
        static let addButtonColor = Color.green
    }
    
    /// Animation durations
    struct Animation {
        static let defaultDuration: TimeInterval = 0.3
        static let fastDuration: TimeInterval = 0.15
        static let hoverDelay: TimeInterval = 0.5
    }
    
    /// Note types
    enum NoteType: String, CaseIterable, Identifiable {
        case text = "text"
        case code = "code"
        case image = "image"
        case audio = "audio"
        case video = "video"
        case url = "url"
        
        var id: String { self.rawValue }
        
        var icon: String {
            switch self {
            case .text: return "doc.text"
            case .code: return "chevron.left.forwardslash.chevron.right"
            case .image: return "photo"
            case .audio: return "mic"
            case .video: return "video"
            case .url: return "link"
            }
        }
        
        var displayName: String {
            switch self {
            case .text: return "Text"
            case .code: return "Code"
            case .image: return "Image"
            case .audio: return "Audio"
            case .video: return "Video"
            case .url: return "URL"
            }
        }
    }
    
    /// Sort options
    enum SortOrder: String, CaseIterable, Identifiable {
        case createdDateAscending = "created_asc"
        case createdDateDescending = "created_desc"
        case updatedDateAscending = "updated_asc"
        case updatedDateDescending = "updated_desc"
        case nameAscending = "name_asc"
        case nameDescending = "name_desc"
        
        var id: String { self.rawValue }
        
        var displayName: String {
            switch self {
            case .createdDateAscending: return "Created (Oldest)"
            case .createdDateDescending: return "Created (Newest)"
            case .updatedDateAscending: return "Updated (Oldest)"
            case .updatedDateDescending: return "Updated (Newest)"
            case .nameAscending: return "Name (A-Z)"
            case .nameDescending: return "Name (Z-A)"
            }
        }
    }
}
