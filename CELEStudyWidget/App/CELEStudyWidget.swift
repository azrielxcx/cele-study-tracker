
import WidgetKit
import SwiftUI

struct CELEStudyWidget: Widget {

    let kind = "CELEStudyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: StudyWidgetProvider()
        ) { entry in
            StudyWidgetView(entry: entry)
        }
        .configurationDisplayName("CELE Study Tracker")
        .description("Track your study time and CELE preparation progress.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge
        ])
    }
}
