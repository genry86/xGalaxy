import SwiftUI

/// Reusable favorite button component with consistent styling and animation
struct FavoriteButton: View {
    
    // MARK: - Properties
    
    /// Whether the item is currently favorited
    @Binding var isFavorite: Bool
    
    /// Size of the favorite icon
    let size: CGFloat
    
    /// Color when favorited
    let favoriteColor: Color
    
    /// Color when not favorited
    let unfavoriteColor: Color
    
    /// Action to perform when tapped
    let action: () -> Void
    
    /// Animation state for scaling effect
    @State private var isPressed = false
    
    // MARK: - Initialization
    
    /// Initialize favorite button with default styling
    /// - Parameters:
    ///   - isFavorite: Binding to favorite state
    ///   - size: Icon size (default: 16)
    ///   - favoriteColor: Color when favorited (default: yellow)
    ///   - unfavoriteColor: Color when not favorited (default: secondary)
    ///   - action: Action to perform when tapped
    init(
        isFavorite: Binding<Bool>,
        size: CGFloat = 16,
        favoriteColor: Color = Constants.Colors.favoriteColor,
        unfavoriteColor: Color = .secondary,
        action: @escaping () -> Void
    ) {
        self._isFavorite = isFavorite
        self.size = size
        self.favoriteColor = favoriteColor
        self.unfavoriteColor = unfavoriteColor
        self.action = action
    }
    
    // MARK: - Body
    
    var body: some View {
        Button(action: handleTap) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: size))
                .foregroundStyle(isFavorite ? favoriteColor : unfavoriteColor)
                .scaleEffect(isPressed ? 1.2 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(.plain)
        .help(isFavorite ? "Remove from favorites" : "Add to favorites")
        .onTapGesture {
            handleTap()
        }
    }
    
    // MARK: - Private Methods
    
    /// Handle tap with animation
    private func handleTap() {
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = false
            }
        }
        
        action()
    }
}

/// Favorite button specifically designed for list rows
struct ListRowFavoriteButton: View {
    
    // MARK: - Properties
    
    /// Whether the item is currently favorited
    @Binding var isFavorite: Bool
    
    /// Action to perform when tapped
    let action: () -> Void
    
    /// Hover state for showing button
    @State private var isHovered = false
    
    // MARK: - Initialization
    
    /// Initialize list row favorite button
    /// - Parameters:
    ///   - isFavorite: Binding to favorite state
    ///   - action: Action to perform when tapped
    init(
        isFavorite: Binding<Bool>,
        action: @escaping () -> Void
    ) {
        self._isFavorite = isFavorite
        self.action = action
    }
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if isFavorite || isHovered {
                FavoriteButton(
                    isFavorite: $isFavorite,
                    size: 12,
                    action: action
                )
                .opacity(isFavorite ? 1.0 : 0.7)
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
    }
}

/// Compact favorite button for toolbar use
struct ToolbarFavoriteButton: View {
    
    // MARK: - Properties
    
    /// Whether the item is currently favorited
    @Binding var isFavorite: Bool
    
    /// Action to perform when tapped
    let action: () -> Void
    
    // MARK: - Initialization
    
    /// Initialize toolbar favorite button
    /// - Parameters:
    ///   - isFavorite: Binding to favorite state
    ///   - action: Action to perform when tapped
    init(
        isFavorite: Binding<Bool>,
        action: @escaping () -> Void
    ) {
        self._isFavorite = isFavorite
        self.action = action
    }
    
    // MARK: - Body
    
    var body: some View {
        FavoriteButton(
            isFavorite: $isFavorite,
            size: 14,
            action: action
        )
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(.controlBackgroundColor))
                .opacity(isFavorite ? 1.0 : 0.0)
        )
    }
}

// MARK: - Preview

#Preview("Favorite Buttons") {
    VStack(spacing: 20) {
        HStack(spacing: 16) {
            FavoriteButton(
                isFavorite: .constant(false),
                action: {}
            )
            
            FavoriteButton(
                isFavorite: .constant(true),
                action: {}
            )
        }
        
        HStack(spacing: 16) {
            ListRowFavoriteButton(
                isFavorite: .constant(false),
                action: {}
            )
            
            ListRowFavoriteButton(
                isFavorite: .constant(true),
                action: {}
            )
        }
        
        HStack(spacing: 16) {
            ToolbarFavoriteButton(
                isFavorite: .constant(false),
                action: {}
            )
            
            ToolbarFavoriteButton(
                isFavorite: .constant(true),
                action: {}
            )
        }
    }
    .padding()
}
