import SwiftUI

/// Sheet view for creating and editing chains
struct ChainManagerView: View {
    
    // MARK: - Properties
    
    /// Chain being edited (nil for new chain)
    let chain: Chain?
    
    /// Save callback
    let onSave: (String, String, String?, [Tag], Bool) -> Void
    
    /// Cancel callback
    let onCancel: () -> Void
    
    // MARK: - Environment
    
    /// Database manager
    @EnvironmentObject private var databaseManager: DatabaseManager
    
    // MARK: - State
    
    /// Chain name
    @State private var name: String = ""
    
    /// Chain description
    @State private var description: String = ""
    
    /// Selected icon name
    @State private var selectedIconName: String?
    
    /// Selected tags
    @State private var selectedTags: Set<Tag> = []
    
    /// Available tags
    @State private var availableTags: [Tag] = []
    
    /// Favorite status
    @State private var isFavorite: Bool = false
    
    /// Focus state for name field
    @FocusState private var isNameFieldFocused: Bool
    
    /// Show icon picker
    @State private var showIconPicker = false
    
    // MARK: - Computed Properties
    
    /// Whether we're creating a new chain
    private var isCreating: Bool {
        chain == nil
    }
    
    /// Form title
    private var title: String {
        isCreating ? "New Chain" : "Edit Chain"
    }
    
    /// Whether form is valid
    private var isFormValid: Bool {
        name.isNotEmptyTrimmed
    }
    
    /// Selected tags as array
    private var selectedTagsArray: [Tag] {
        Array(selectedTags).sorted { $0.name < $1.name }
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Form content
                ScrollView {
                    VStack(spacing: 20) {
                        formContent
                    }
                    .padding()
                }
                
                Divider()
                
                // Action buttons
                actionButtons
                    .padding()
            }
            .navigationTitle(title)
        }
        .frame(width: 500, height: 600)
        .onAppear {
            setupInitialValues()
            loadAvailableTags()
        }
        .sheet(isPresented: $showIconPicker) {
            IconPickerView(selectedIconName: $selectedIconName)
        }
    }
    
    // MARK: - Form Content
    
    @ViewBuilder
    private var formContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Name field
            VStack(alignment: .leading, spacing: 6) {
                Text("Name")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("Enter chain name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .focused($isNameFieldFocused)
            }
            
            // Description field
            VStack(alignment: .leading, spacing: 6) {
                Text("Description")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextEditor(text: $description)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .background(Color(.textBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(.separatorColor), lineWidth: 1)
                    )
                    .frame(minHeight: 80, maxHeight: 120)
            }
            
            // Icon selection
            VStack(alignment: .leading, spacing: 6) {
                Text("Icon")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack {
                    Button(action: { showIconPicker = true }) {
                        HStack {
                            if let iconName = selectedIconName {
                                Image(systemName: iconName)
                                    .font(.system(size: 16))
                                Text(iconName)
                                    .font(.caption)
                            } else {
                                Text("Choose Icon")
                                    .font(.subheadline)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(.controlBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                    
                    if selectedIconName != nil {
                        Button("Remove") {
                            selectedIconName = nil
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                }
            }
            
            // Tags selection
            VStack(alignment: .leading, spacing: 6) {
                Text("Tags")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                tagSelectionView
            }
            
            // Favorite toggle
            Toggle("Mark as Favorite", isOn: $isFavorite)
                .font(.subheadline)
        }
    }
    
    // MARK: - Tag Selection View
    
    @ViewBuilder
    private var tagSelectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Selected tags
            if !selectedTags.isEmpty {
                Text("Selected Tags:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                    ForEach(selectedTagsArray, id: \.id) { tag in
                        HStack {
                            Circle()
                                .fill(tag.color)
                                .frame(width: 8, height: 8)
                            
                            Text(tag.name)
                                .font(.caption)
                                .lineLimit(1)
                            
                            Button(action: { selectedTags.remove(tag) }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 8))
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(tag.color.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            
            // Available tags
            if !availableTags.isEmpty {
                Text("Available Tags:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                    ForEach(availableTags.filter { !selectedTags.contains($0) }, id: \.id) { tag in
                        Button(action: { selectedTags.insert(tag) }) {
                            HStack {
                                Circle()
                                    .fill(tag.color)
                                    .frame(width: 8, height: 8)
                                
                                Text(tag.name)
                                    .font(.caption)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.controlBackgroundColor))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
        .background(Color(.textBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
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
            
            Spacer()
            
            // Save button
            Button(isCreating ? "Create" : "Save") {
                saveChain()
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isFormValid)
            .keyboardShortcut(.return)
        }
    }
    
    // MARK: - Private Methods
    
    /// Setup initial values from existing chain
    private func setupInitialValues() {
        if let chain = chain {
            name = chain.name
            description = chain.chainDescription
            selectedIconName = chain.iconName
            selectedTags = Set(chain.tags)
            isFavorite = chain.isFavorite
        }
        
        // Focus name field for new chains
        if isCreating {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isNameFieldFocused = true
            }
        }
    }
    
    /// Load available tags from database
    private func loadAvailableTags() {
        print("🏷️ ChainManagerView: Loading available tags...")
        Task {
            do {
                let tags = try await databaseManager.fetchTags()
                print("🏷️ ChainManagerView: Loaded \(tags.count) tags: \(tags.map { $0.name }.joined(separator: ", "))")
                await MainActor.run {
                    self.availableTags = tags
                }
            } catch {
                print("❌ ChainManagerView: Failed to load tags: \(error)")
            }
        }
    }
    
    /// Save the chain
    private func saveChain() {
        guard isFormValid else { return }
        
        print("💾 ChainManagerView: Saving chain '\(name)' with \(selectedTags.count) selected tags: \(selectedTagsArray.map { $0.name }.joined(separator: ", "))")
        
        onSave(
            name.trimmingCharacters(in: .whitespacesAndNewlines),
            description.trimmingCharacters(in: .whitespacesAndNewlines),
            selectedIconName,
            selectedTagsArray,
            isFavorite
        )
    }
}

/// Simple icon picker view
struct IconPickerView: View {
    
    @Binding var selectedIconName: String?
    @Environment(\.dismiss) private var dismiss
    
    private let commonIcons = [
        "doc.text", "folder", "bookmark", "star", "heart",
        "note.text", "pencil", "paperplane", "lightbulb", "gear",
        "book", "graduationcap", "briefcase", "house", "car",
        "camera", "photo", "music.note", "video", "phone",
        "envelope", "calendar", "clock", "location", "map"
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.adaptive(minimum: 60)), count: 5), spacing: 16) {
                    ForEach(commonIcons, id: \.self) { iconName in
                        Button(action: {
                            selectedIconName = iconName
                            dismiss()
                        }) {
                            VStack {
                                Image(systemName: iconName)
                                    .font(.system(size: 24))
                                    .foregroundStyle(selectedIconName == iconName ? .white : .primary)
                                
                                Text(iconName)
                                    .font(.caption2)
                                    .foregroundStyle(selectedIconName == iconName ? .white : .secondary)
                                    .lineLimit(1)
                            }
                            .padding(8)
                            .background(selectedIconName == iconName ? Color.accentColor : Color(.controlBackgroundColor))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("Choose Icon")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .frame(width: 400, height: 500)
    }
}

// MARK: - Tag Hashable Conformance

extension Tag: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Tag, rhs: Tag) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Preview

#Preview("New Chain") {
    ChainManagerView(
        chain: nil,
        onSave: { _, _, _, _, _ in },
        onCancel: {}
    )
    .environmentObject(DatabaseManager.shared)
}

#Preview("Edit Chain") {
    ChainManagerView(
        chain: Chain(name: "Sample Chain", description: "A sample chain for testing", iconName: "doc.text"),
        onSave: { _, _, _, _, _ in },
        onCancel: {}
    )
    .environmentObject(DatabaseManager.shared)
}
