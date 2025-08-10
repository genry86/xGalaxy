import SwiftUI

/// Content panel view displaying chains
struct ChainsContentView: View {
    
    // MARK: - Environment
    
    /// Database manager
    @EnvironmentObject private var databaseManager: DatabaseManager
    
    /// App session
    @EnvironmentObject private var appSession: AppSession
    
    // MARK: - State
    
    /// Chains view model
    @StateObject private var viewModel = ChainsContentViewModel()
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with search and create button
            headerSection
            
            Divider()
            
            // Chains list
            contentSection
        }
        .navigationTitle("Chains")
        .sheet(isPresented: $viewModel.showChainManager) {
            ChainManagerView(
                chain: viewModel.editingChain,
                onSave: viewModel.saveChain,
                onCancel: {
                    viewModel.showChainManager = false
                    viewModel.editingChain = nil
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
            viewModel.refreshChains()
        }
    }
    
    // MARK: - Header Section
    
    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: 8) {
            // Current filter display
            if let selectedTag = viewModel.selectedTag {
                tagFilterDisplay(selectedTag)
            }
            
            // Search bar with favorites filter
            FilterableSearchBar(
                searchText: $viewModel.searchQuery,
                showOnlyFavorites: $viewModel.showOnlyFavorites,
                placeholder: "Search chains...",
                onSearchChanged: { _ in
                    // Search handled by view model bindings
                },
                onFilterChanged: { _ in
                    // Filter handled by view model bindings
                }
            )
            
            // Create chain button
            Button(action: viewModel.createNewChain) {
                HStack {
                    Image(systemName: "plus")
                        .font(.system(size: 12))
                    Text("New Chain")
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
    
    // MARK: - Tag Filter Display
    
    @ViewBuilder
    private func tagFilterDisplay(_ tag: Tag) -> some View {
        HStack {
            Circle()
                .fill(tag.color)
                .frame(width: 8, height: 8)
            
            Text("Filtered by: \(tag.name)")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Button(action: { appSession.selectTag(nil) }) {
                Image(systemName: "xmark")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
    
    // MARK: - Content Section
    
    @ViewBuilder
    private var contentSection: some View {
        if viewModel.isLoading {
            LoadingView(message: "Loading chains...", size: .small)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.chains.isEmpty {
            emptyStateView
        } else {
            chainsList
        }
    }
    
    // MARK: - Empty State
    
    @ViewBuilder
    private var emptyStateView: some View {
        if viewModel.searchQuery.isEmpty && !viewModel.showOnlyFavorites && viewModel.selectedTag == nil {
            EmptyStateView.noChains(onCreateChain: viewModel.createNewChain)
        } else if viewModel.showOnlyFavorites {
            EmptyStateView.noFavorites()
        } else {
            EmptyStateView.noSearchResults(for: viewModel.searchQuery)
        }
    }
    
    // MARK: - Chains List
    
    @ViewBuilder
    private var chainsList: some View {
        List(viewModel.chains, id: \.id, selection: $viewModel.selectedChain) { chain in
            ChainRowView(
                chain: chain,
                isSelected: viewModel.selectedChain?.id == chain.id,
                onSelect: { viewModel.selectChain(chain) },
                onEdit: { viewModel.editChain(chain) },
                onDelete: { viewModel.deleteChain(chain) },
                onToggleFavorite: { viewModel.toggleChainFavorite(chain) }
            )
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8))
        }
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Preview

#Preview("Chains Content") {
    ChainsContentView()
        .environmentObject(DatabaseManager.shared)
        .environmentObject(AppSession.shared)
        .frame(width: Constants.Layout.contentWidth, height: 600)
}
