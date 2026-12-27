import SwiftUI
import WidgetKit

// Home-screen prayer times widget. The Flutter app writes the next seven days of prayer
// times into the shared App Group (via the home_widget plugin); this extension only reads
// them, so it keeps counting down and moving to the next prayer while the app is closed.

private let appGroup = "group.com.example.testingProject"

private struct Prayer: Identifiable {
    let id: Int
    let day: Int
    let name: String
    let time: String
    let at: Date
}

private struct Snapshot {
    var prayers: [Prayer]
    var place: String
    var labelNext: String
    var labelOpen: String
}

private func loadSnapshot() -> Snapshot {
    let d = UserDefaults(suiteName: appGroup)
    let raw = d?.string(forKey: "entries") ?? ""
    var list: [Prayer] = []
    for (i, line) in raw.split(separator: "\n").enumerated() {
        // day|name|time|epochMillis
        let f = line.split(separator: "|", omittingEmptySubsequences: false)
        guard f.count >= 4, let day = Int(f[0]), let ms = Double(f[3]) else { continue }
        list.append(Prayer(id: i, day: day, name: String(f[1]), time: String(f[2]), at: Date(timeIntervalSince1970: ms / 1000)))
    }
    return Snapshot(
        prayers: list,
        place: d?.string(forKey: "place") ?? "",
        labelNext: d?.string(forKey: "label_next") ?? "NEXT PRAYER",
        labelOpen: d?.string(forKey: "label_open") ?? "Open Noorvia to load prayer times"
    )
}

private struct PrayerEntry: TimelineEntry {
    let date: Date
    let snap: Snapshot
}

private struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry {
        let now = Date()
        let names = [("Fajr", "5:53 AM"), ("Dhuhr", "12:34 PM"), ("Asr", "4:15 PM"), ("Maghrib", "5:51 PM"), ("Isha", "7:13 PM")]
        let prayers = names.enumerated().map { i, n in
            Prayer(id: i, day: 0, name: n.0, time: n.1, at: now.addingTimeInterval(Double(i + 1) * 3600))
        }
        return PrayerEntry(date: now, snap: Snapshot(prayers: prayers, place: "Karachi, Pakistan", labelNext: "NEXT PRAYER", labelOpen: ""))
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : PrayerEntry(date: Date(), snap: loadSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let snap = loadSnapshot()
        let now = Date()
        // One entry now, and one just after each upcoming prayer so the widget moves on by itself.
        var dates = [now]
        dates += snap.prayers.map { $0.at.addingTimeInterval(1) }.filter { $0 > now }.prefix(14)
        let entries = dates.map { PrayerEntry(date: $0, snap: snap) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

private let deepGreen = Color(red: 0.086, green: 0.247, blue: 0.196)
private let midGreen = Color(red: 0.165, green: 0.439, blue: 0.349)
private let softGold = Color(red: 0.945, green: 0.835, blue: 0.541)

private struct PrayerWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: PrayerEntry

    var next: Prayer? { entry.snap.prayers.first { $0.at > entry.date } }

    var body: some View {
        Group {
            if let next = next {
                content(next)
            } else {
                Text(entry.snap.labelOpen)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(family == .systemSmall ? 0 : 0)
        .widgetBackground(LinearGradient(colors: [midGreen, deepGreen], startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    @ViewBuilder
    private func content(_ next: Prayer) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.snap.labelNext)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white.opacity(0.7))
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline) {
                Text(next.name)
                    .font(.system(size: family == .systemSmall ? 26 : 30, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 4)
                if family != .systemSmall {
                    Text(next.at, style: .timer)
                        .font(.system(size: 20, weight: .semibold).monospacedDigit())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.trailing)
                }
            }
            HStack {
                Text(next.time)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(softGold)
                if family == .systemSmall {
                    Spacer(minLength: 4)
                    Text(next.at, style: .timer)
                        .font(.system(size: 13, weight: .semibold).monospacedDigit())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.trailing)
                }
            }
            if family != .systemSmall {
                Spacer(minLength: 6)
                row(next)
                Text(entry.snap.place)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            } else {
                Spacer(minLength: 0)
                Text(entry.snap.place)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ next: Prayer) -> some View {
        let day = entry.snap.prayers.filter { $0.day == next.day }.prefix(5)
        return HStack(spacing: 0) {
            ForEach(Array(day)) { p in
                VStack(spacing: 2) {
                    Text(p.name).font(.system(size: 10)).foregroundColor(.white.opacity(0.75)).lineLimit(1)
                    Text(p.time).font(.system(size: 11, weight: .bold)).foregroundColor(.white).lineLimit(1).minimumScaleFactor(0.7)
                }
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity)
                .background(p.id == next.id ? Color.white.opacity(0.2) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}

private extension View {
    @ViewBuilder
    func widgetBackground<B: View>(_ background: B) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(for: .widget) { background }
        } else {
            self.padding().background(background)
        }
    }
}

@main
struct PrayerWidget: Widget {
    let kind = "PrayerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            PrayerWidgetView(entry: entry)
        }
        .configurationDisplayName("Prayer times")
        .description("Next prayer with a live countdown, and today's prayer times.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
