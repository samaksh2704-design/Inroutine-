import WidgetKit
import SwiftUI

struct InroutineEntry: TimelineEntry {
    let date: Date
    let completionPercent: Int
    let level: Int
    let rank: String
}

struct InroutineWidgetView: View {
    var entry: InroutineEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("INROUTINE")
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
            Text("\(entry.completionPercent)%")
                .font(.title.bold())
            Text("Level \(entry.level) · \(entry.rank)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
