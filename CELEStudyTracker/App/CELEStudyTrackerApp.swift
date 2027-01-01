
import SwiftUI

@main
struct CELEStudyTrackerApp: App {

    @StateObject private var timerManager = StudyTimerManager()

    var body: some Scene {
        WindowGroup {
            DashboardView(timerManager: timerManager)
        }
    }
}
