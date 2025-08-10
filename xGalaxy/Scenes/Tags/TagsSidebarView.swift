import SwiftUI

/// Sidebar view displaying tags for filtering chains
struct TagsSidebarView: View {
    
    // MARK: - Environment
    
    /// Database manager
    @EnvironmentObject private var databaseManager: DatabaseManager
    
    /// App session
    @EnvironmentObject private var appSession: AppSession
    
    // MARK: - State
    
    /// Tags view model
    @StateObject private var viewModel = TagsSidebarViewModel()
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with search and create button
            headerSection
            
            Divider()
            
            // Tags list
            contentSection
        }
        .navigationTitle("Tags")
        .sheet(isPresented: $viewModel.showTagManager) {
            TagManagerView(
                tag: viewModel.editingTag,
                onSave: viewModel.saveTag,
                onCancel: {
                    viewModel.showTagManager = false
                    viewModel.editingTag = nil
                }
            )
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.clearError()
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onAppear {
            viewModel.refreshTags()
        }
    }
    
    // MARK: - Header Section
    
    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: 8) {
            // Search bar with favorites filter
            FilterableSearchBar(
                searchText: $viewModel.searchQuery,
                showOnlyFavorites: $viewModel.showOnlyFavorites,
                placeholder: "Search tags...",
                onSearchChanged: { _ in
                    // Search handled by view model bindings
                },
                onFilterChanged: { _ in
                    // Filter handled by view model bindings
                }
            )
            
            // Create tag button
            Button(action: viewModel.createNewTag) {
                HStack {
                    Image(systemName: "plus")
                        .font(.system(size: 12))
                    Text("New Tag")
                        .font(.subheadline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
        }
        .padding()
    }
    
    // MARK: - Content Section
    
    @ViewBuilder
    private var contentSection: some View {
        if viewModel.isLoading {
            LoadingView(message: "Loading tags...", size: .small)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.tags.isEmpty {
            emptyStateView
        } else {
            tagsList
        }
    }
    
    // MARK: - Empty State
    
    @ViewBuilder
    private var emptyStateView: some View {
        if viewModel.searchQuery.isEmpty && !viewModel.showOnlyFavorites {
            EmptyStateView.noTags(onCreateTag: viewModel.createNewTag)
        } else if viewModel.showOnlyFavorites {
            EmptyStateView.noFavorites()
        } else {
            EmptyStateView.noSearchResults(for: viewModel.searchQuery)
        }
    }
    
    // MARK: - Tags List
    
    @ViewBuilder
    private var tagsList: some View {
        List(viewModel.tags, id: \.id, selection: $viewModel.selectedTag) { tag in
            TagRowView(
                tag: tag,
                isSelected: viewModel.selectedTag?.id == tag.id,
                onSelect: { viewModel.selectTag(tag) },
                onEdit: { viewModel.editTag(tag) },
                onDelete: { viewModel.deleteTag(tag) },
                onToggleFavorite: { viewModel.toggleTagFavorite(tag) }
            )
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 2, leading: 8, bottom: 2, trailing: 8))
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Preview

#Preview("Tags Sidebar") {
    TagsSidebarView()
        .environmentObject(DatabaseManager.shared)
        .environmentObject(AppSession.shared)
        .frame(width: Constants.Layout.sidebarWidth, height: 600)
}
