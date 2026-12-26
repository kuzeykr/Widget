import WidgetKit
import SwiftUI
import UIKit

struct WidgetEntry: TimelineEntry {
    let date: Date
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> WidgetEntry {
        WidgetEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (WidgetEntry) -> Void) {
        completion(WidgetEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetEntry>) -> Void) {
        let now = Date()
        let entries = (0..<12).map { offset in
            WidgetEntry(date: now.addingTimeInterval(Double(offset * 300)))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct WidgetStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .containerBackground(for: .widget) {
                LinearGradient(
                    colors: [Color(red: 0.07, green: 0.08, blue: 0.16), Color(red: 0.16, green: 0.11, blue: 0.30)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
    }
}

struct ClockWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: WidgetEntry

    var body: some View {
        VStack(alignment: .leading) {
            Text(entry.date.formatted(.dateTime.weekday(.wide)))
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.72))
            Spacer()
            Text(entry.date.formatted(.dateTime.hour().minute()))
                .font(.system(size: family == .systemSmall ? 54 : 72, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.55)
            Text(entry.date.formatted(.dateTime.day().month(.wide)))
                .font(.headline)
                .foregroundStyle(.white.opacity(0.86))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(WidgetStyle())
    }
}

struct QuoteWidgetView: View {
    let entry: WidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "sparkles")
                .font(.title3)
            Spacer()
            Text(AppStorageStore.defaults.string(forKey: "quote") ?? "")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .minimumScaleFactor(0.65)
                .lineLimit(family == .systemSmall ? 4 : 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(WidgetStyle())
    }
}

struct WeatherWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(AppStorageStore.defaults.string(forKey: "weatherCity") ?? "")
                    .font(.headline)
                Spacer()
                Image(systemName: "cloud.sun.fill")
            }
            Spacer()
            Text(AppStorageStore.defaults.string(forKey: "weatherTemp") ?? "")
                .font(.system(size: 48, weight: .bold, design: .rounded))
            Text(AppStorageStore.defaults.string(forKey: "weatherCondition") ?? "")
                .foregroundStyle(.secondary)
        }
        .modifier(WidgetStyle())
    }
}

struct BatteryWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        let level = batteryLevel()
        VStack(alignment: .leading) {
            Text("Pil")
                .font(.headline)
            Spacer()
            HStack(alignment: .bottom, spacing: 10) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.white.opacity(0.14))
                        .frame(height: 34)
                    RoundedRectangle(cornerRadius: 12)
                        .fill(level > 0.20 ? Color.green : Color.red)
                        .frame(width: 140 * CGFloat(level), height: 34)
                        .animation(.easeInOut, value: level)
                }
                Text("\(Int(level * 100))%")
                    .font(.headline)
            }
            Text(UIDevice.current.isBatteryMonitoringEnabled ? "Cihaz durumu" : "Cihaz durumu")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .modifier(WidgetStyle())
    }

    private func batteryLevel() -> Float {
        UIDevice.current.isBatteryMonitoringEnabled = true
        return max(UIDevice.current.batteryLevel, 0)
    }
}

struct CalendarWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.date.formatted(.dateTime.weekday(.wide)))
                .font(.headline)
            Text(entry.date.formatted(.dateTime.day()))
                .font(.system(size: 42, weight: .bold, design: .rounded))
            Spacer()
            Text(entry.date.formatted(.dateTime.month(.wide).year()))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(WidgetStyle())
    }
}

struct TasksWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Günlük Hedefler")
                .font(.headline)
            Spacer()
            ForEach(1...3, id: \.self) { index in
                let key = ["taskOne", "taskTwo", "taskThree"][index - 1]
                let doneKey = ["taskOneDone", "taskTwoDone", "taskThreeDone"][index - 1]
                HStack(spacing: 8) {
                    Image(systemName: AppStorageStore.defaults.bool(forKey: doneKey) ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(AppStorageStore.defaults.bool(forKey: doneKey) ? .green : .secondary)
                    Text(AppStorageStore.defaults.string(forKey: key) ?? "")
                        .font(.subheadline)
                        .strikethrough(AppStorageStore.defaults.bool(forKey: doneKey))
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(WidgetStyle())
    }
}

struct CountdownWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        let date = ISO8601DateFormatter().date(from: AppStorageStore.defaults.string(forKey: "countdownDate") ?? "") ?? entry.date
        let seconds = max(date.timeIntervalSince(entry.date), 0)
        let days = Int(seconds / 86400)
        VStack(alignment: .leading) {
            Text(AppStorageStore.defaults.string(forKey: "countdownTitle") ?? "Geri Sayım")
                .font(.headline)
            Spacer()
            Text("\(days)")
                .font(.system(size: 54, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.7)
            Text("gün kaldı")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(WidgetStyle())
    }
}

struct PhotoWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        if let data = AppStorageStore.defaults.data(forKey: "selectedPhoto"),
           let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .containerBackground(for: .widget) { Color.clear }
        } else {
            VStack {
                Image(systemName: "photo")
                    .font(.largeTitle)
                Text("Favori fotoğrafını seç")
                    .font(.caption)
            }
            .modifier(WidgetStyle())
        }
    }
}

struct ShortcutWidgetView: View {
    let entry: WidgetEntry

    var body: some View {
        let name = AppStorageStore.defaults.string(forKey: "shortcutName") ?? "Aç"
        let url = AppStorageStore.defaults.string(forKey: "shortcutURL") ?? "https://www.apple.com"
        Link(destination: URL(string: url) ?? URL(string: "https://www.apple.com")!) {
            VStack(alignment: .leading) {
                Image(systemName: "arrow.up.right")
                    .font(.title2)
                    .padding(10)
                    .background(.white.opacity(0.14))
                    .clipShape(Circle())
                Spacer()
                Text(name)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .modifier(WidgetStyle())
    }
}

struct GenericWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WidgetEntry
    let kind: WidgetKind

    var body: some View {
        switch kind {
        case .clock: ClockWidgetView(entry: entry)
        case .quote: QuoteWidgetView(entry: entry)
        case .weather: WeatherWidgetView(entry: entry)
        case .battery: BatteryWidgetView(entry: entry)
        case .calendar: CalendarWidgetView(entry: entry)
        case .tasks: TasksWidgetView(entry: entry)
        case .countdown: CountdownWidgetView(entry: entry)
        case .photo: PhotoWidgetView(entry: entry)
        case .shortcut: ShortcutWidgetView(entry: entry)
        }
    }
}

enum WidgetKind: String, CaseIterable {
    case clock, quote, weather, battery, calendar, tasks, countdown, photo, shortcut
}

struct AuraWidgetConfiguration: WidgetConfiguration {
    let kind: WidgetKind
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind.rawValue, provider: Provider()) { entry in
            GenericWidgetEntryView(entry: entry, kind: kind)
        }
        .configurationDisplayName(kindDisplayName)
        .description(description)
        .supportedFamilies(supportedFamilies)
    }

    private var kindDisplayName: String {
        switch kind {
        case .clock: "Saat"
        case .quote: "Motivasyon"
        case .weather: "Hava"
        case .battery: "Pil"
        case .calendar: "Takvim"
        case .tasks: "Görevler"
        case .countdown: "Geri Sayım"
        case .photo: "Favori Fotoğraf"
        case .shortcut: "Hızlı Kısayol"
        }
    }

    private var description: String {
        "Aura tasarımıyla güzel, kişiselleştirilebilir widget."
    }

    private var supportedFamilies: [WidgetFamily] {
        switch kind {
        case .photo, .clock, .quote, .weather, .battery, .calendar, .tasks, .countdown, .shortcut:
            [.systemSmall, .systemMedium]
        }
    }
}

@main
struct AestheticWidgetsWidgetBundle: WidgetBundle {
    var body: some Widget {
        ForEach(WidgetKind.allCases, id: \.rawValue) { kind in
            AuraWidgetConfiguration(kind: kind)
        }
    }
}
