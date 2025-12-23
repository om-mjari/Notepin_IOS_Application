import SwiftUI
import CoreData

struct StarredView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var selectedTab: Int

    @State private var editNote: Note?

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ],
        predicate: NSPredicate(format: "isPinned == YES"),
        animation: .default
    ) var pinnedNotes: FetchedResults<Note>

    var body: some View {
        NavigationView {
            Group {
                if pinnedNotes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "pin.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No pinned notes")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(pinnedNotes) { note in
                            NoteRowView(
                                note: note,

                                // Tap full card → Edit
                                onTap: { tappedNote in
                                    editNote = tappedNote
                                },

                                // Edit icon press
                                onEdit: { tappedNote in
                                    editNote = tappedNote
                                },

                                // Pin/Unpin icon press
                                onPin: { tappedNote in
                                    tappedNote.isPinned.toggle()
                                    saveContext()
                                }
                            )
                            .listRowInsets(EdgeInsets())
                            .padding(.vertical, 6)
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Starred")
            .sheet(item: $editNote) { note in
                AddEditNoteView(selectedTab: $selectedTab, editNote: note)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }

    private func delete(offsets: IndexSet) {
        offsets.map { pinnedNotes[$0] }.forEach(viewContext.delete)
        saveContext()
    }

    private func saveContext() {
        do { try viewContext.save() }
        catch { print("Save error: \(error.localizedDescription)") }
    }
}
