import SwiftUI
import CoreData

struct AddEditNoteView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) var dismiss

    @Binding var selectedTab: Int

    var editNote: Note?

    @AppStorage("pinByDefault") var pinByDefault: Bool = false

    @State private var title: String = ""
    @State private var subject: String = ""
    @State private var priority: Int = 2
    @State private var isPinned: Bool = false

    @State private var startDate: Date = Date()
    @State private var endDate: Date = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()

    @State private var showDateError = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Title")) {
                    TextField("Title", text: $title)
                }

                Section(header: Text("Subject")) {
                    TextEditor(text: $subject)
                        .frame(minHeight: 120)
                }

                Section(header: Text("Priority")) {
                    HStack(spacing: 10) {
                        PriorityButton(value: 3, current: $priority, label: "High")
                        PriorityButton(value: 2, current: $priority, label: "Medium")
                        PriorityButton(value: 1, current: $priority, label: "Low")
                    }
                }

                Section(header: Text("Select Dates")) {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)

                    DatePicker("End Date", selection: $endDate, in: startDate..., displayedComponents: .date)
                }

                Section {
                    Toggle("Pin this note", isOn: $isPinned)
                }
            }
            .navigationTitle(editNote == nil ? "Add Note" : "Edit Note")
            .alert("End date must be after start date", isPresented: $showDateError) {
                Button("OK", role: .cancel) { }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { dismiss() }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(editNote == nil ? "Add" : "Save") {
                        if endDate < startDate {
                            showDateError = true
                            return
                        }
                        saveNote()
                        selectedTab = 0
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty &&
                              subject.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: loadIfEditing)
        }
    }

    private func loadIfEditing() {
        guard let n = editNote else {
            isPinned = pinByDefault
            return
        }
        title = n.noteTitle
        subject = n.noteSubject
        priority = n.notePriority
        isPinned = n.isPinned
        startDate = n.startDate ?? Date()
        endDate = n.endDate ?? Date()
    }

    private func saveNote() {
        let note = editNote ?? Note(context: viewContext)

        if editNote == nil {
            note.id = UUID()
            note.createdAt = Date()
        }

        note.title = title
        note.subject = subject
        note.priority = Int16(priority)
        note.isPinned = isPinned
        note.startDate = startDate
        note.endDate = endDate

        try? viewContext.save()
    }
}

struct PriorityButton: View {
    let value: Int
    @Binding var current: Int
    let label: String

    var body: some View {
        Button {
            current = value
        } label: {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(backgroundColor)
                .foregroundColor(textColor)
                .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }

    private var backgroundColor: Color {
        current == value ? color.opacity(0.2) : Color(.systemGray6)
    }

    private var textColor: Color {
        color
    }

    private var color: Color {
        switch value {
        case 3: return .red
        case 2: return .blue
        default: return .green
        }
    }
}
