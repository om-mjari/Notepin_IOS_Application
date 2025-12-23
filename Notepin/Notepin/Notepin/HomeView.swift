import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var selectedTab: Int

    @AppStorage("columns") var columns: Int = 1
    @AppStorage("sortOption") var sortOption: Int = 0

    @State private var showAddSheet = false
    @State private var editNote: Note?

    @State private var searchText = ""
    @State private var selectedFilter = 0
    @State private var actionNote: Note?
    @State private var showActions = false

    // fetch only pending tasks dynamically
    @FetchRequest(
        sortDescriptors: [
            NSSortDescriptor(key: "isPinned", ascending: false),
            NSSortDescriptor(key: "priority", ascending: false),
            NSSortDescriptor(key: "endDate", ascending: true)
        ],
        predicate: NSPredicate(format: "status == nil OR status == %@", "Pending"),
        animation: .default
    ) var notes: FetchedResults<Note>

    var filteredNotes: [Note] {
        notes.filter { note in
            let matchesSearch =
                searchText.isEmpty ||
                note.noteTitle.lowercased().contains(searchText.lowercased()) ||
                note.noteSubject.lowercased().contains(searchText.lowercased())

            let matchesFilter: Bool
            switch selectedFilter {
            case 1: matchesFilter = note.notePriority == 3
            case 2: matchesFilter = note.notePriority == 2
            case 3: matchesFilter = note.notePriority == 1
            case 4: matchesFilter = note.isPinned
            default: matchesFilter = true
            }

            return matchesSearch && matchesFilter
        }
    }

    var body: some View {
        NavigationView {
            VStack {

                searchAndFilterSection

                if filteredNotes.isEmpty {
                    emptyState
                } else {
                    notesList
                }

            }
            .navigationTitle("My Notes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAddSheet = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddEditNoteView(selectedTab: $selectedTab)
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(item: $editNote) { note in
                AddEditNoteView(selectedTab: $selectedTab, editNote: note)
                    .environment(\.managedObjectContext, viewContext)
            }
            .confirmationDialog("Task Options",
                                isPresented: $showActions,
                                titleVisibility: .visible) {

                Button("Mark as Complete") { markCompleted() }
                Button("Abort Task", role: .destructive) { abortTask() }
                Button("Cancel", role: .cancel) { }
            }
        }
    }

    // MARK: - Search + Filter
    private var searchAndFilterSection: some View {
        VStack(spacing: 12) {
            TextField("Search notes...", text: $searchText)
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)

            Picker("Filter", selection: $selectedFilter) {
                Text("All").tag(0)
                Text("High").tag(1)
                Text("Medium").tag(2)
                Text("Low").tag(3)
                Text("Pinned").tag(4)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
        }
        .padding(.top, 10)
    }

    // MARK: - Empty state
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "note.text")
                .font(.system(size: 60))
                .padding()
            Text("No Notes Found").font(.title2)
            Text("Try searching or changing filters.")
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Notes List (Grid will update when columns change)
    private var notesList: some View {
        ScrollView {
            if columns == 1 {
                // Single column list
                LazyVStack(spacing: 12) {
                    ForEach(filteredNotes) { note in
                        NoteRowView(
                            note: note,
                            onTap: { tapped in
                                actionNote = tapped
                                showActions = true
                            },
                            onEdit: { tapped in
                                editNote = tapped
                            },
                            onPin: { tapped in
                                tapped.isPinned.toggle()
                                saveContext()
                            }
                        )
                    }
                }
                .padding()
                .id(columns)   // FORCE refresh
            } else {
                // Multi-column grid
                let grid = Array(repeating: GridItem(.flexible(), spacing: 12), count: columns)

                LazyVGrid(columns: grid, spacing: 12) {
                    ForEach(filteredNotes) { note in
                        NoteRowView(
                            note: note,
                            onTap: { tapped in
                                actionNote = tapped
                                showActions = true
                            },
                            onEdit: { tapped in
                                editNote = tapped
                            },
                            onPin: { tapped in
                                tapped.isPinned.toggle()
                                saveContext()
                            }
                        )
                    }
                }
                .padding()
                .id(columns)   // IMPORTANT FIX
            }
        }
    }

    // MARK: - Actions
    private func markCompleted() {
        guard let note = actionNote else { return }
        note.status = "Completed"
        saveContext()
        selectedTab = 2
    }

    private func abortTask() {
        guard let note = actionNote else { return }
        viewContext.delete(note)
        saveContext()
    }

    private func saveContext() {
        try? viewContext.save()
    }
}
