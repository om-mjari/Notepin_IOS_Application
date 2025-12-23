// SettingsView.swift
import SwiftUI
import CoreData

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @AppStorage("pinByDefault") var pinByDefault: Bool = false
    @AppStorage("columns") var columns: Int = 1
    @AppStorage("sortOption") var sortOption: Int = 0

    // For alert
    @State private var showDeleteAlert = false

    var body: some View {
        NavigationView {
            Form {

                // MARK: - APPEARANCE
                Section(header: Text("Appearance")) {
                    Picker("Columns", selection: $columns) {
                        Text("1").tag(1)
                        Text("2").tag(2)
                        Text("3").tag(3)
                    }

                    Picker("Sort Notes By", selection: $sortOption) {
                        Text("Priority").tag(0)
                        Text("Recently Added First").tag(1)
                        Text("Recently Added Last").tag(2)
                    }
                }

                // MARK: - NOTES MANAGEMENT
                Section(header: Text("Notes")) {

                    Button("Unpin All Notes") {
                        unpinAll()
                    }

                    Button("Delete All Notes", role: .destructive) {
                        showDeleteAlert = true
                    }
                }

                // MARK: - OTHER SETTINGS
                Section(header: Text("Other")) {
                    Toggle("Haptic Feedback", isOn: .constant(true))
                }
            }
            .navigationTitle("Settings")

            // MARK: - DELETE CONFIRM ALERT
            .alert("Delete All Tasks",
                   isPresented: $showDeleteAlert) {

                Button("Cancel", role: .cancel) { }

                Button("Delete", role: .destructive) {
                    deleteAll()
                }

            } message: {
                Text("Are you sure you want to delete all tasks?")
            }
        }
    }

    // MARK: - UNPIN ALL BUTTON
    private func unpinAll() {
        let fetch: NSFetchRequest<Note> = Note.fetchRequest()
        do {
            let notes = try viewContext.fetch(fetch)
            for note in notes {
                note.isPinned = false
            }
            try viewContext.save()
        } catch {
            print("Error unpinning: \(error)")
        }
    }

    // MARK: - DELETE ALL NOTES (FINAL FIX)
    private func deleteAll() {

        // 1. Fetch all Note objects
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Note")

        // 2. Create batch delete
        let batchDelete = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        batchDelete.resultType = .resultTypeObjectIDs

        do {
            // 3. Execute delete
            let result = try viewContext.execute(batchDelete) as? NSBatchDeleteResult

            // 4. Extract deleted object IDs
            let objectIDs = result?.result as? [NSManagedObjectID] ?? []

            // 5. Tell SwiftUI & CoreData objects are deleted → this refreshes UI instantly
            let changes = [NSDeletedObjectsKey: objectIDs]
            NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes,
                                                into: [viewContext])

            // 6. Save context
            try viewContext.save()

        } catch {
            print("Error deleting all notes: \(error.localizedDescription)")
        }
    }
}
