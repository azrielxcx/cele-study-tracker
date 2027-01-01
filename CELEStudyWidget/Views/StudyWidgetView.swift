
import SwiftUI
import WidgetKit

struct StudyWidgetView: View {
    let entry: StudyWidgetEntry

    @Environment(\.widgetFamily) private var family

    private let backgroundColor = Color(
        red: 0.035,
        green: 0.055,
        blue: 0.11
    )

    private var elapsedTime: TimeInterval {
        entry.activeSession?.elapsedTime ?? 0
    }

    private var progress: Double {
        min(entry.todayStudyTime / max(entry.dailyGoalSeconds, 1), 1)
    }

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                smallWidget

            case .systemMedium:
                mediumWidget

            default:
                largeWidget
            }
        }
        .containerBackground(backgroundColor, for: .widget)
    }

    // MARK: - Small Widget

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("CELE STUDY", systemImage: "timer")
                .font(.caption2.bold())
                .foregroundStyle(.cyan)

            Spacer()

            Text(formatTime(elapsedTime))
                .font(.system(size: 27, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(entry.activeSession?.subject ?? "Ready to study")
                .font(.caption2)
                .foregroundStyle(.gray)
                .lineLimit(1)

            Spacer()
        }
        .padding()
    }

    // MARK: - Medium Widget

    private var mediumWidget: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Label("CELE STUDY", systemImage: "timer")
                    .font(.caption.bold())
                    .foregroundStyle(.cyan)

                Text(formatTime(elapsedTime))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Text(entry.activeSession?.subject ?? "Ready to study")
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 8) {
                Text("TODAY")
                    .font(.caption2.bold())
                    .foregroundStyle(.gray)

                Text(formatTime(entry.todayStudyTime))
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundStyle(.white)

                ProgressView(value: progress)
                    .tint(.cyan)

                Text("\(Int(progress * 100))% of goal")
                    .font(.caption2)
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: 125)
        }
        .padding()
    }

    // MARK: - Large Widget

    private var largeWidget: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("CELE STUDY TRACKER", systemImage: "graduationcap.fill")
                .font(.caption.bold())
                .tracking(1)
                .foregroundStyle(.cyan)

            VStack(alignment: .leading, spacing: 6) {
                Text("CURRENT SESSION")
                    .font(.caption2.bold())
                    .foregroundStyle(.gray)

                Text(formatTime(elapsedTime))
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Text(entry.activeSession?.subject ?? "Ready for your next session")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }

            Divider()
                .overlay(.white.opacity(0.15))

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Today's study time")
                    Spacer()
                    Text(formatTime(entry.todayStudyTime))
                        .monospacedDigit()
                }
                .font(.caption)
                .foregroundStyle(.white)

                ProgressView(value: progress)
                    .tint(.cyan)

                Text("\(Int(progress * 100))% of your 4-hour goal")
                    .font(.caption2)
                    .foregroundStyle(.gray)
            }

            Spacer(minLength: 0)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CELE COUNTDOWN")
                        .font(.caption2.bold())
                        .foregroundStyle(.gray)

                    Text("\(countdownDays) days remaining")
                        .font(.headline)
                        .foregroundStyle(.white)
                }

                Spacer()

                Image(systemName: "graduationcap.fill")
                    .font(.title)
                    .foregroundStyle(.cyan)
            }
        }
        .padding()
    }

    // MARK: - Helpers

    private var countdownDays: Int {
        let target = Calendar.current.date(
            from: DateComponents(
                year: 2027,
                month: 3,
                day: 1
            )
        )!

        let today = Calendar.current.startOfDay(for: entry.date)
        let examDay = Calendar.current.startOfDay(for: target)

        return max(
            0,
            Calendar.current.dateComponents(
                [.day],
                from: today,
                to: examDay
            ).day ?? 0
        )
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let secondsRemaining = total % 60

        return String(
            format: "%02d:%02d:%02d",
            hours,
            minutes,
            secondsRemaining
        )
    }
}
