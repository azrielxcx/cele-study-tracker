
import SwiftUI

struct DashboardView: View {
    @ObservedObject var timerManager: StudyTimerManager

    @State private var selectedSubject = "Structural Engineering"

    private let subjects = [
        "Structural Engineering",
        "Mathematics",
        "Hydraulics",
        "Geotechnical Engineering",
        "Transportation Engineering",
        "Construction Management"
    ]

    private let dailyGoal: TimeInterval = 4 * 60 * 60

    private var todayStudyTime: TimeInterval {
        let today = Calendar.current.startOfDay(for: Date())

        let completed = timerManager.sessions
            .filter {
                $0.startDate >= today &&
                $0.startDate < Calendar.current.date(
                    byAdding: .day,
                    value: 1,
                    to: today
                )!
            }
            .reduce(0) { $0 + $1.accumulatedSeconds }

        let active = timerManager.activeSession.map {
            $0.startDate >= today ? $0.elapsedTime : 0
        } ?? 0

        return completed + active
    }

    private var goalProgress: Double {
        min(todayStudyTime / dailyGoal, 1)
    }

    private var countdownDays: Int {
        let target = Calendar.current.startOfDay(
            for: Calendar.current.date(
                from: DateComponents(
                    year: 2027,
                    month: 3,
                    day: 1
                )
            )!
        )

        let today = Calendar.current.startOfDay(for: Date())

        return Calendar.current.dateComponents(
            [.day],
            from: today,
            to: target
        ).day ?? 0
    }

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.055, blue: 0.11)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("CELE STUDY TRACKER")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(2)
                            .foregroundStyle(.cyan)

                        Text("Your study space.")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        Text("Every hour brings you closer.")
                            .foregroundStyle(.gray)
                    }

                    // Timer Card
                    VStack(spacing: 20) {
                        Text("CURRENT STUDY SESSION")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .tracking(1.5)
                            .foregroundStyle(.gray)

                        Text(timerManager.activeSession?.subject ?? "Ready to study?")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)

                        Text(
                            formatTime(
                                timerManager.activeSession?.elapsedTime ?? 0
                            )
                        )
                        .font(.system(size: 54, weight: .light, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)

                        if timerManager.activeSession == nil {
                            Picker("Subject", selection: $selectedSubject) {
                                ForEach(subjects, id: \.self) { subject in
                                    Text(subject).tag(subject)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.cyan)

                            Button {
                                timerManager.start(subject: selectedSubject)
                            } label: {
                                Label("Start Studying", systemImage: "play.fill")
                                    .fontWeight(.bold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.cyan)
                                    .foregroundStyle(.black)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        } else {
                            HStack(spacing: 12) {
                                Button {
                                    if timerManager.activeSession?.isPaused == true {
                                        timerManager.resume()
                                    } else {
                                        timerManager.pause()
                                    }
                                } label: {
                                    Label(
                                        timerManager.activeSession?.isPaused == true
                                            ? "Resume" : "Pause",
                                        systemImage:
                                            timerManager.activeSession?.isPaused == true
                                            ? "play.fill" : "pause.fill"
                                    )
                                    .fontWeight(.bold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.cyan)
                                    .foregroundStyle(.black)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                }

                                Button {
                                    timerManager.stop()
                                } label: {
                                    Label("Stop", systemImage: "stop.fill")
                                        .fontWeight(.bold)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.red.opacity(0.85))
                                        .foregroundStyle(.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                            }
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                    // Daily Progress
                    VStack(alignment: .leading, spacing: 16) {
                        Text("DAILY PROGRESS")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1.5)
                            .foregroundStyle(.gray)

                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Today's study time")
                                    .foregroundStyle(.gray)

                                Text(formatTime(todayStudyTime))
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                            }

                            Spacer()

                            Text("\(Int(goalProgress * 100))%")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.cyan)
                        }

                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(.white.opacity(0.12))

                                Capsule()
                                    .fill(.cyan)
                                    .frame(
                                        width: geometry.size.width * goalProgress
                                    )
                            }
                        }
                        .frame(height: 10)

                        Text("Daily goal: 4 hours")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    }
                    .padding(22)
                    .background(Color.white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    // Countdown
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("YOUR CELE COUNTDOWN")
                                .font(.caption)
                                .fontWeight(.bold)
                                .tracking(1)
                                .foregroundStyle(.gray)

                            Text("\(countdownDays)")
                                .font(.system(size: 48, weight: .bold))
                                .foregroundStyle(.white)

                            Text("days until March 1, 2027")
                                .foregroundStyle(.gray)
                        }

                        Spacer()

                        Image(systemName: "graduationcap.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.cyan)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let remainingSeconds = total % 60

        return String(
            format: "%02d:%02d:%02d",
            hours,
            minutes,
            remainingSeconds
        )
    }
}
