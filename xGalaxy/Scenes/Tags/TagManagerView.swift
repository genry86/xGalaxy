import SwiftUI

/// Sheet view for creating and editing tags
struct TagManagerView: View {
    
    // MARK: - Properties
    
    /// Tag being edited (nil for new tag)
    let tag: Tag?
    
    /// Save callback
    let onSave: (String, Color, Bool) -> Void
    
    /// Cancel callback
    let onCancel: () -> Void
    
    // MARK: - State
    
    /// Tag name
    @State private var name: String = ""
    
    /// Tag color
    @State private var selectedColor: Color = Constants.Colors.defaultTagColor
    
    /// Favorite status
    @State private var isFavorite: Bool = false
    
    /// Focus state for name field
    @FocusState private var isNameFieldFocused: Bool
    
    // MARK: - Computed Properties
    
    /// Whether we're creating a new tag
    private var isCreating: Bool {
        tag == nil
    }
    
    /// Form title
    private var title: String {
        isCreating ? "New Tag" : "Edit Tag"
    }
    
    /// Whether form is valid
    private var isFormValid: Bool {
        name.isNotEmptyTrimmed
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Form content
                formContent
                
                Spacer()
                
                // Action buttons
                actionButtons
            }
            .padding()
            .navigationTitle(title)
        }
        .frame(width: 400, height: 300)
        .onAppear {
            setupInitialValues()
        }
    }
    
    // MARK: - Form Content
    
    @ViewBuilder
    private var formContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Name field
            VStack(alignment: .leading, spacing: 6) {
                Text("Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("Enter tag name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .focused($isNameFieldFocused)
                    .onSubmit {
                        if isFormValid {
                            saveTag()
                        }
                    }
            }
            
            // Color picker
            VStack(alignment: .leading, spacing: 6) {
                Text("Color")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                ColorPicker("Tag Color", selection: $selectedColor, supportsOpacity: false)
                    .labelsHidden()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Favorite toggle
            Toggle("Mark as Favorite", isOn: $isFavorite)
                .font(.subheadline)
        }
    }
    
    // MARK: - Action Buttons
    
    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 12) {
            // Cancel button
            Button("Cancel") {
                onCancel()
            }
            .buttonStyle(.bordered)
            .keyboardShortcut(.escape)
            
            // Save button
            Button(isCreating ? "Create" : "Save") {
                saveTag()
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isFormValid)
            .keyboardShortcut(.return)
        }
    }
    
    // MARK: - Private Methods
    
    /// Setup initial values from existing tag
    private func setupInitialValues() {
        if let tag = tag {
            name = tag.name
            selectedColor = tag.color
            isFavorite = tag.isFavorite
        }
        
        // Focus name field for new tags
        if isCreating {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isNameFieldFocused = true
            }
        }
    }
    
    /// Save the tag
    private func saveTag() {
        guard isFormValid else { return }
        
        onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), selectedColor, isFavorite)
    }
}

// MARK: - Preview

#Preview("New Tag") {
    TagManagerView(
        tag: nil,
        onSave: { _, _, _ in },
        onCancel: {}
    )
}

#Preview("Edit Tag") {
    TagManagerView(
        tag: Tag(name: "Sample Tag", color: .blue, isFavorite: true),
        onSave: { _, _, _ in },
        onCancel: {}
    )
}
