import SwiftUI

/// Extensions for Color type providing utility methods
extension Color {
    
    // MARK: - Initialization
    
    /// Initialize color from hex string
    /// - Parameter hex: Hex color string (e.g., "#FF0000" or "FF0000")
    /// - Returns: Color from hex or clear if invalid
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// Initialize random color
    /// - Parameter alpha: Alpha component (default: 1.0)
    static func random(alpha: Double = 1.0) -> Color {
        return Color(
            red: Double.random(in: 0...1),
            green: Double.random(in: 0...1),
            blue: Double.random(in: 0...1)
        ).opacity(alpha)
    }
    
    // MARK: - Hex Conversion
    
    /// Convert color to hex string
    /// - Parameter includeAlpha: Whether to include alpha component
    /// - Returns: Hex string representation
    func toHex(includeAlpha: Bool = false) -> String {
        guard let components = self.cgColor?.components else {
            return "#000000"
        }
        
        let red = Int(components[0] * 255)
        let green = Int(components[1] * 255)
        let blue = Int(components[2] * 255)
        
        if includeAlpha && components.count > 3 {
            let alpha = Int(components[3] * 255)
            return String(format: "#%02X%02X%02X%02X", red, green, blue, alpha)
        } else {
            return String(format: "#%02X%02X%02X", red, green, blue)
        }
    }
    
    // MARK: - Color Manipulation
    
    /// Lighten color by percentage
    /// - Parameter percentage: Percentage to lighten (0.0 to 1.0)
    /// - Returns: Lightened color
    func lighter(by percentage: Double = 0.2) -> Color {
        return self.adjustBrightness(by: abs(percentage))
    }
    
    /// Darken color by percentage
    /// - Parameter percentage: Percentage to darken (0.0 to 1.0)
    /// - Returns: Darkened color
    func darker(by percentage: Double = 0.2) -> Color {
        return self.adjustBrightness(by: -abs(percentage))
    }
    
    /// Adjust brightness of color
    /// - Parameter amount: Amount to adjust (-1.0 to 1.0)
    /// - Returns: Brightness-adjusted color
    func adjustBrightness(by amount: Double) -> Color {
        guard let components = self.cgColor?.components, components.count >= 3 else {
            return self
        }
        
        let red = min(max(components[0] + CGFloat(amount), 0), 1)
        let green = min(max(components[1] + CGFloat(amount), 0), 1)
        let blue = min(max(components[2] + CGFloat(amount), 0), 1)
        let alpha = components.count > 3 ? components[3] : 1.0
        
        return Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
    
    /// Adjust saturation of color
    /// - Parameter amount: Saturation adjustment (-1.0 to 1.0)
    /// - Returns: Saturation-adjusted color
    func adjustSaturation(by amount: Double) -> Color {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        guard let cgColor = self.cgColor,
              let colorSpace = cgColor.colorSpace,
              colorSpace.model == .rgb else {
            return self
        }
        
        let nsColor = NSColor(cgColor: cgColor) ?? NSColor.black
        nsColor.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        
        let newSaturation = min(max(saturation + CGFloat(amount), 0), 1)
        return Color(hue: hue, saturation: newSaturation, brightness: brightness, opacity: alpha)
    }
    
    // MARK: - Color Analysis
    
    /// Check if color is considered light
    /// - Returns: True if color is light
    var isLight: Bool {
        guard let components = self.cgColor?.components, components.count >= 3 else {
            return false
        }
        
        let luminance = 0.299 * components[0] + 0.587 * components[1] + 0.114 * components[2]
        return luminance > 0.5
    }
    
    /// Check if color is considered dark
    /// - Returns: True if color is dark
    var isDark: Bool {
        return !isLight
    }
    
    /// Get contrasting color (black or white)
    /// - Returns: Black for light colors, white for dark colors
    var contrastingColor: Color {
        return isLight ? .black : .white
    }
    
    /// Calculate contrast ratio with another color
    /// - Parameter other: Color to compare with
    /// - Returns: Contrast ratio (1:1 to 21:1)
    func contrastRatio(with other: Color) -> Double {
        let luminance1 = self.relativeLuminance
        let luminance2 = other.relativeLuminance
        
        let lighter = max(luminance1, luminance2)
        let darker = min(luminance1, luminance2)
        
        return (lighter + 0.05) / (darker + 0.05)
    }
    
    /// Calculate relative luminance of color
    /// - Returns: Relative luminance value (0.0 to 1.0)
    private var relativeLuminance: Double {
        guard let components = self.cgColor?.components, components.count >= 3 else {
            return 0.0
        }
        
        func adjustComponent(_ component: CGFloat) -> Double {
            let c = Double(component)
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        
        let r = adjustComponent(components[0])
        let g = adjustComponent(components[1])
        let b = adjustComponent(components[2])
        
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }
    
    // MARK: - Predefined Colors
    
    /// Semantic colors for app theming
    static let tagBackground = Color(.controlBackgroundColor)
    static let chainBackground = Color(.textBackgroundColor)
    static let noteBackground = Color(.windowBackgroundColor)
    static let separatorColor = Color(.separatorColor)
    static let selectedColor = Color(.selectedControlColor)
    static let hoverColor = Color(.controlColor)
    
    /// Status colors
    static let successColor = Color.green
    static let warningColor = Color.orange
    static let errorColor = Color.red
    static let infoColor = Color.blue
    
    /// Note type colors
    static let textNoteColor = Color.blue
    static let codeNoteColor = Color.purple
    static let imageNoteColor = Color.green
    static let audioNoteColor = Color.orange
    static let videoNoteColor = Color.red
    static let urlNoteColor = Color.cyan
    
    /// Get color for note type
    /// - Parameter noteType: Type of note
    /// - Returns: Associated color for the note type
    static func noteTypeColor(_ noteType: Constants.NoteType) -> Color {
        switch noteType {
        case .text:
            return textNoteColor
        case .code:
            return codeNoteColor
        case .image:
            return imageNoteColor
        case .audio:
            return audioNoteColor
        case .video:
            return videoNoteColor
        case .url:
            return urlNoteColor
        }
    }
    
    // MARK: - Dynamic Colors
    
    /// Create adaptive color that changes with appearance
    /// - Parameters:
    ///   - light: Color for light appearance
    ///   - dark: Color for dark appearance
    /// - Returns: Adaptive color
    static func adaptive(light: Color, dark: Color) -> Color {
        return Color(NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? NSColor(dark) : NSColor(light)
        })
    }
}
