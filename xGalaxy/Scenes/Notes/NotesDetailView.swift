import SwiftUI

/// Detail panel view displaying notes for the selected chain
struct NotesDetailView: View {
    
    // MARK: - Environment
    
    /// Database manager
    @EnvironmentObject private var databaseManager: DatabaseManager
    
    /// App session
    @EnvironmentObject private var appSession: AppSession
    
    // MARK: - State
    
    /// Notes view model
    @StateObject private var viewModel = NotesDetailViewModel()
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with search and actions
            if viewModel.selectedChain != nil {
                headerSection
                Divider()
            }
            
            // Notes content
            contentSection
        }
        .navigationTitle(viewModel.selectedChain?.name ?? "Notes")
        .sheet(isPresented: $viewModel.showNoteEditor) {
            NoteEditorView(
                note: viewModel.editingNote,
                noteType: viewModel.newNoteType,
                onSave: viewModel.saveNote,
                onCancel: {
                    viewModel.showNoteEditor = false
                    viewModel.editingNote = nil
                }
            )
        }
        .overlay(alignment: .center) {
            // Note type picker overlay
            if viewModel.showNoteTypePicker {
                NoteTypePickerView(
                    onSelectType: { noteType in
                        viewModel.hideNoteTypePicker()
                        viewModel.createNewNote(
                            type: noteType,
                            atPosition: viewModel.noteTypePickerPosition
                        )
                    },
                    onCancel: viewModel.hideNoteTypePicker
                )
                .background(Color.black.opacity(0.3))
                .onTapGesture {
                    viewModel.hideNoteTypePicker()
                }
            }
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
            viewModel.refreshNotes()
        }
    }
    
    // MARK: - Header Section
    
    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: 8) {
            // Chain info
            if let chain = viewModel.selectedChain {
                chainInfoView(chain)
            }
            
            // Search bar with favorites filter
            FilterableSearchBar(
                searchText: $viewModel.searchQuery,
                showOnlyFavorites: $viewModel.showOnlyFavorites,
                placeholder: "Search notes...",
                onSearchChanged: { _ in
                    // Search handled by view model bindings
                },
                onFilterChanged: { _ in
                    // Filter handled by view model bindings
                }
            )
            
            // Add note button
            Button(action: { viewModel.showNoteTypePickerAt(viewModel.notes.count) }) {
                HStack {
                    Image(systemName: "plus")
                        .font(.system(size: 12))
                    Text("Add Note")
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
    
    // MARK: - Chain Info View
    
    @ViewBuilder
    private func chainInfoView(_ chain: Chain) -> some View {
        HStack {
            // Chain icon
            if let icon = chain.icon {
                icon
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(chain.name)
                    .font(.headline)
                    .lineLimit(1)
                
                if !chain.chainDescription.isEmpty {
                    Text(chain.chainDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // Note count
            Text("\(chain.noteCount) notes")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    // MARK: - Content Section
    
    @ViewBuilder
    private var contentSection: some View {
        if viewModel.selectedChain == nil {
            EmptyStateView.selectChain()
        } else if viewModel.isLoading {
            LoadingView(message: "Loading notes...", size: .small)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.notes.isEmpty {
            emptyStateView
        } else {
            notesList
        }
    }
    
    // MARK: - Empty State
    
    @ViewBuilder
    private var emptyStateView: some View {
        if viewModel.searchQuery.isEmpty && !viewModel.showOnlyFavorites {
            EmptyStateView.noNotes(onCreateNote: { viewModel.showNoteTypePickerAt(0) })
        } else if viewModel.showOnlyFavorites {
            EmptyStateView.noFavorites()
        } else {
            EmptyStateView.noSearchResults(for: viewModel.searchQuery)
        }
    }
    
    // MARK: - Notes List
    
    @ViewBuilder
    private var notesList: some View {
        ScrollView {
            LazyVStack(spacing: Constants.Layout.noteSpacing) {
                ForEach(Array(viewModel.notes.enumerated()), id: \.element.id) { index, note in
                    VStack(spacing: 4) {
                        // Insert button above (shown on hover)
                        insertButton(at: index)
                        
                        // Note view
                        NoteRowView(
                            note: note,
                            onEdit: { viewModel.editNote(note) },
                            onDelete: { viewModel.deleteNote(note) },
                            onToggleFavorite: { viewModel.toggleNoteFavorite(note) }
                        )
                    }
                }
                
                // Insert button at the end
                insertButton(at: viewModel.notes.count)
                    .padding(.top, 8)
            }
            .padding()
        }
        .scrollContentBackground(.hidden)
    }
    
    // MARK: - Insert Button
    
    @ViewBuilder
    private func insertButton(at position: Int) -> some View {
        InsertNoteButtonView(
            position: position,
            onTap: { viewModel.showNoteTypePickerAt(position) }
        )
    }
}

// MARK: - Preview

#Preview("Notes Detail") {
    NotesDetailView()
        .environmentObject(DatabaseManager.shared)
        .environmentObject(AppSession.shared)
        .frame(width: 600, height: 800)
}
