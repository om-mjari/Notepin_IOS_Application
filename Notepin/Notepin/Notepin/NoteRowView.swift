import SwiftUI

struct NoteRowView: View {
    @ObservedObject var note: Note

    var onTap: (Note) -> Void
    var onEdit: (Note) -> Void
    var onPin: (Note) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            // TOP ROW — TITLE + EDIT + PIN
            HStack {
                Text(note.noteTitle)
                    .font(.headline)

                Spacer()

                // EDIT BUTTON
                Button {
                    onEdit(note)
                } label: {
                    Image(systemName: "square.and.pencil")
                        .foregroundColor(.blue)
                        .font(.system(size: 17))
                }

                // PIN BUTTON
                Button {
                    onPin(note)
                } label: {
                    Image(systemName: note.isPinned ? "pin.fill" : "pin")
                        .foregroundColor(.yellow)
                        .font(.system(size: 17))
                }
            }

            // SUBJECT
            Text(note.noteSubject)
                .font(.subheadline)
                .foregroundColor(.secondary)

            // PRIORITY + DAYS REMAINING + END DATE
            HStack {
                Text(note.priorityText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(note.priorityColor.opacity(0.15))
                    .cornerRadius(8)

                Text("(\(note.daysRemaining) days to go)")
                    .font(.caption)
                    .foregroundColor(.orange)

                Spacer()

                Text(note.noteEndDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(note.priorityColor, lineWidth: 2)
        )
        .onTapGesture {
            onTap(note)
        }
    }
}
