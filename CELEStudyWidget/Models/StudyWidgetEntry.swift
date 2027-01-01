
import WidgetKit
import Foundation

struct StudyWidgetEntry: TimelineEntry {
    let date: Date
    let activeSession: StudySession?
    let todayStudyTime: TimeInterval
    let dailyGoalSeconds: TimeInterval
}
