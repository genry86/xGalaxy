import SwiftUI

/// Reusable loading view component with consistent styling
struct LoadingView: View {
    
    // MARK: - Properties
    
    /// Loading message to display
    let message: String
    
    /// Size of the loading indicator
    let size: LoadingSize
    
    /// Whether to show the message
    let showMessage: Bool
    
    // MARK: - Initialization
    
    /// Initialize loading view
    /// - Parameters:
    ///   - message: Loading message (default: "Loading...")
    ///   - size: Size of loading indicator (default: .medium)
    ///   - showMessage: Whether to show message (default: true)
    init(
        message: String = "Loading...",
        size: LoadingSize = .medium,
        showMessage: Bool = true
    ) {
        self.message = message
        self.size = size
        self.showMessage = showMessage
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 12) {
            // Loading indicator
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(size.scale)
            
            // Loading message
            if showMessage {
                Text(message)
                    .font(size.font)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(size.padding)
    }
}

/// Loading sizes with associated properties
enum LoadingSize {
    case small
    case medium
    case large
    
    /// Scale factor for the progress view
    var scale: CGFloat {
        switch self {
        case .small: return 0.8
        case .medium: return 1.0
        case .large: return 1.5
        }
    }
    
    /// Font size for the message
    var font: Font {
        switch self {
        case .small: return .caption
        case .medium: return .subheadline
        case .large: return .headline
        }
    }
    
    /// Padding around the loading view
    var padding: CGFloat {
        switch self {
        case .small: return 8
        case .medium: return 16
        case .large: return 24
        }
    }
}

/// Overlay loading view for covering existing content
struct OverlayLoadingView: View {
    
    // MARK: - Properties
    
    /// Loading message to display
    let message: String
    
    /// Background color for the overlay
    let backgroundColor: Color
    
    // MARK: - Initialization
    
    /// Initialize overlay loading view
    /// - Parameters:
    ///   - message: Loading message (default: "Loading...")
    ///   - backgroundColor: Background color (default: semi-transparent black)
    init(
        message: String = "Loading...",
        backgroundColor: Color = Color.black.opacity(0.3)
    ) {
        self.message = message
        self.backgroundColor = backgroundColor
    }
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            backgroundColor
                .ignoresSafeArea()
            
            // Loading content with background
            VStack(spacing: 12) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.2)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }
            .padding(20)
            .background(Color.black.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

/// Inline loading view for list items
struct InlineLoadingView: View {
    
    // MARK: - Properties
    
    /// Loading message to display
    let message: String
    
    // MARK: - Initialization
    
    /// Initialize inline loading view
    /// - Parameter message: Loading message (default: "Loading...")
    init(message: String = "Loading...") {
        self.message = message
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 8) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(0.7)
            
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

/// Loading view with determinate progress
struct ProgressLoadingView: View {
    
    // MARK: - Properties
    
    /// Current progress value (0.0 to 1.0)
    let progress: Double
    
    /// Loading message to display
    let message: String
    
    /// Whether to show percentage
    let showPercentage: Bool
    
    // MARK: - Initialization
    
    /// Initialize progress loading view
    /// - Parameters:
    ///   - progress: Current progress (0.0 to 1.0)
    ///   - message: Loading message
    ///   - showPercentage: Whether to show percentage (default: true)
    init(
        progress: Double,
        message: String,
        showPercentage: Bool = true
    ) {
        self.progress = progress
        self.message = message
        self.showPercentage = showPercentage
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 12) {
            // Progress bar
            ProgressView(value: progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle())
            
            // Message and percentage
            HStack {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if showPercentage {
                    Text("\(Int(progress * 100))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
}

/// Button with loading state
struct LoadingButton: View {
    
    // MARK: - Properties
    
    /// Button title
    let title: String
    
    /// Whether button is in loading state
    let isLoading: Bool
    
    /// Action to perform when tapped
    let action: () -> Void
    
    /// Button is disabled
    let isDisabled: Bool
    
    // MARK: - Initialization
    
    /// Initialize loading button
    /// - Parameters:
    ///   - title: Button title
    ///   - isLoading: Whether button is loading
    ///   - isDisabled: Whether button is disabled
    ///   - action: Action to perform when tapped
    init(
        title: String,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }
    
    // MARK: - Body
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                }
                
                Text(title)
                    .font(.subheadline)
                    .opacity(isLoading ? 0.7 : 1.0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.accentColor)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .opacity(isDisabled ? 0.5 : 1.0)
        }
        .disabled(isLoading || isDisabled)
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Loading Views") {
    VStack(spacing: 30) {
        LoadingView(message: "Loading data...", size: .small)
        
        LoadingView(message: "Processing...", size: .medium)
        
        LoadingView(message: "Please wait...", size: .large)
        
        InlineLoadingView(message: "Updating...")
        
        ProgressLoadingView(
            progress: 0.65,
            message: "Downloading content..."
        )
        
        HStack(spacing: 16) {
            LoadingButton(
                title: "Save",
                isLoading: false,
                action: {}
            )
            
            LoadingButton(
                title: "Processing",
                isLoading: true,
                action: {}
            )
        }
    }
    .padding()
    .frame(width: 300)
}
