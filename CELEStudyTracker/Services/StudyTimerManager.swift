
import Foundation
import Combine
import WidgetKit

@MainActor
final class StudyTimerManager: ObservableObject {

    @Published private(set) var activeSession: StudySession?
    @Published private(set) var sessions: [StudySession] = []
    @Published private(set) var currentTime = Date()

    private var ticker: Timer?

    private let sessionsKey = "savedStudySessions"
    private let activeSessionKey = "activeStudySession"
private let sharedDefaults = UserDefaults(
    suiteName: "group.com.azrielxcx.CELEStudyTracker"
)!
    init() {
        loadData()
        startTicker()
    }

    // MARK: - Timer Controls

    func start(subject: String) {
        guard activeSession == nil else { return }

        let session = StudySession(subject: subject)

        activeSession = session
        saveData()
    }

    func pause() {
        guard var session = activeSession,
              session.isRunning else { return }

        session.accumulatedSeconds = session.elapsedTime
        session.isPaused = true

        activeSession = session
        saveData()
    }

    func resume() {
        guard var session = activeSession,
              session.isPaused else { return }

        session.startDate = Date()
        session.isPaused = false

        activeSession = session
        saveData()
    }

    func stop() {
        guard var session = activeSession else { return }

        if session.isRunning {
            session.accumulatedSeconds = session.elapsedTime
        }

        session.endDate = Date()
        session.isPaused = false

        sessions.append(session)
        activeSession = nil

        saveData()
    }

    // MARK: - Timer Updates

    private func startTicker() {
        ticker?.invalidate()

        ticker = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.currentTime = Date()
            }
        }
    }

    // MARK: - Local Storage

   private func saveData() {
    let encoder = JSONEncoder()

    if let data = try? encoder.encode(sessions) {
        sharedDefaults.set(data, forKey: sessionsKey)
    }

    if let activeSession,
       let data = try? encoder.encode(activeSession) {
        sharedDefaults.set(data, forKey: activeSessionKey)
    } else {
        sharedDefaults.removeObject(forKey: activeSessionKey)
    }

    // Refresh the Home Screen widget
    WidgetCenter.shared.reloadAllTimelines()
}

    private func loadData() {
        let decoder = JSONDecoder()

        if let data = sharedDefaults.data(forKey: sessionsKey),
           let savedSessions = try? decoder.decode(
               [StudySession].self,
               from: data
           ) {
            sessions = savedSessions
        }

        if let data = sharedDefaults.data(forKey: activeSessionKey),
           let savedSession = try? decoder.decode(
               StudySession.self,
               from: data
           ) {
            activeSession = savedSession
        }
    }

    deinit {
        ticker?.invalidate()
    }
}
