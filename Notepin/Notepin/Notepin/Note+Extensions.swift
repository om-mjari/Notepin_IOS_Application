import Foundation
import CoreData
import SwiftUI

extension Note {

    // MARK: - Safe wrappers
    var noteID: UUID {
        id ?? UUID()
    }

    var noteTitle: String {
        title ?? ""
    }

    var noteSubject: String {
        subject ?? ""
    }

    var notePriority: Int {
        Int(priority)
    }

    var noteCreatedAt: Date {
        createdAt ?? Date()
    }

    var noteStartDate: Date {
        startDate ?? Date()
    }

    var noteEndDate: Date {
        endDate ?? Date()
    }

    var statusText: String {
        status ?? "Pending"
    }

    // MARK: - Priority UI
    var priorityColor: Color {
        switch notePriority {
        case 3: return .red
        case 2: return .blue
        default: return .green
        }
    }

    var priorityText: String {
        switch notePriority {
        case 3: return "High"
        case 2: return "Medium"
        default: return "Low"
        }
    }

    // MARK: - Remaining days (dynamic)
    var daysRemaining: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: noteEndDate)

        return (calendar.dateComponents([.day], from: today, to: end).day ?? 0)
    }

    var daysRemainingText: String {
        if daysRemaining < 0 {
            return "(Overdue)"
        } else if daysRemaining == 0 {
            return "(Today)"
        } else if daysRemaining == 1 {
            return "(1 day to go)"
        } else {
            return "(\(daysRemaining) days to go)"
        }
    }
}
