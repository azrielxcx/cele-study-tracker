
import Foundation

struct StudySession: Identifiable, Codable {
    var id: UUID
    var subject: String
    var startDate: Date
    var endDate: Date?
    var accumulatedSeconds: TimeInterval
    var isPaused: Bool

    var isRunning: Bool {
        !isPaused && endDate == nil
    }

    var elapsedTime: TimeInterval {
        if isPaused || endDate != nil {
            return accumulatedSeconds
        }

        return accumulatedSeconds + Date().timeIntervalSince(startDate)
    }

    init(
        id: UUID = UUID(),
        subject: String,
        startDate: Date = Date(),
        endDate: Date? = nil,
        accumulatedSeconds: TimeInterval = 0,
        isPaused: Bool = false
    ) {
        self.id = id
        self.subject = subject
        self.startDate = startDate
        self.endDate = endDate
        self.accumulatedSeconds = accumulatedSeconds
        self.isPaused = isPaused
    }
}
