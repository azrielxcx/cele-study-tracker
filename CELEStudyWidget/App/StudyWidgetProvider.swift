
import WidgetKit
import Foundation

struct StudyWidgetProvider: TimelineProvider {

    private let appGroup = "group.com.azrielxcx.CELEStudyTracker"

    func placeholder(in context: Context) -> StudyWidgetEntry {
        StudyWidgetEntry(
            date: Date(),
            activeSession: nil,
            todayStudyTime: 0,
            dailyGoalSeconds: 4 * 60 * 60
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (StudyWidgetEntry) -> Void
    ) {
        completion(makeEntry())
    }

    func getTimeline(
        in context: Context,
        completion: @escaping (Timeline<StudyWidgetEntry>) -> Void
    ) {
        let entry = makeEntry()

        let nextUpdate = Calendar.current.date(
            byAdding: .minute,
            value: 1,
            to: Date()
        ) ?? Date().addingTimeInterval(60)

        let timeline = Timeline(
            entries: [entry],
            policy: .after(nextUpdate)
        )

        completion(timeline)
    }

    private func makeEntry() -> StudyWidgetEntry {
        let now = Date()
        let decoder = JSONDecoder()

        guard let defaults = UserDefaults(suiteName: appGroup) else {
    return StudyWidgetEntry(
        date: now,
        activeSession: nil,
        todayStudyTime: 0,
        dailyGoalSeconds: 4 * 60 * 60
    )
}

        let sessions: [StudySession]

        if let data = defaults.data(forKey: "savedStudySessions"),
           let saved = try? decoder.decode(
               [StudySession].self,
               from: data
           ) {
            sessions = saved
        } else {
            sessions = []
        }

        var activeSession: StudySession?

        if let data = defaults.data(forKey: "activeStudySession") {
            activeSession = try? decoder.decode(
                StudySession.self,
                from: data
            )
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)

        let tomorrow = calendar.date(
            byAdding: .day,
            value: 1,
            to: today
        ) ?? now

        let completedTime = sessions
            .filter {
                $0.startDate >= today &&
                $0.startDate < tomorrow
            }
            .reduce(0) {
                $0 + $1.accumulatedSeconds
            }

        let activeTime = activeSession.map {
            session in

            session.startDate >= today &&
            session.startDate < tomorrow
                ? session.elapsedTime
                : 0
        } ?? 0

        return StudyWidgetEntry(
            date: now,
            activeSession: activeSession,
            todayStudyTime: completedTime + activeTime,
            dailyGoalSeconds: 4 * 60 * 60
        )
    }
}
