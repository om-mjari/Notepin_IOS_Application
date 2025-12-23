import SwiftUI
import CoreData

struct CompletedView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var selectedTab: Int

    @State private var editNote: Note?

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [
            NSSortDescriptor(key: "endDate", ascending: true)
        ],
        predicate: NSPredicate(format: "status == %@", "Completed"),
        animation: .default
    ) var completedNotes: FetchedResults<Note>

    var body: some View {
        NavigationView {
            Group {
                if completedNotes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 60))
                            .foregroundColor(.green)

                        Text("No completed tasks yet")
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(completedNotes) { note in
                            NoteRowView(
                                note: note,

                                // Completed tasks do nothing on tap
                                onTap: { _ in },

                                // Editing opens sheet
                                onEdit: { edited in
                                    editNote = edited
                                },

                                // Pin button (allowed even in completed)
                                onPin: { tapped in
                                    tapped.isPinned.toggle()
                                    save()
                                }
                            )
                            .listRowInsets(EdgeInsets())
                            .padding(.vertical, 6)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Completed")
            .sheet(item: $editNote) { note in
                AddEditNoteView(selectedTab: $selectedTab, editNote: note)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }

    private func save() {
        try? viewContext.save()
    }
}
