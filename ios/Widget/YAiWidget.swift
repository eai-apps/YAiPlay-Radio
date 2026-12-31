import SwiftUI
import WidgetKit

struct NowEntry: TimelineEntry {
    let date: Date
    let title: String
    let subtitle: String
    let playing: Bool
}

struct NowProvider: TimelineProvider {
    private func current() -> NowEntry {
        NowEntry(date: Date(), title: YAiStore.title, subtitle: YAiStore.subtitle, playing: YAiStore.playing)
    }
    func placeholder(in context: Context) -> NowEntry { NowEntry(date: Date(), title: "YAiPlay Radio", subtitle: "", playing: false) }
    func getSnapshot(in context: Context, completion: @escaping (NowEntry) -> Void) { completion(current()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<NowEntry>) -> Void) {
        completion(Timeline(entries: [current()], policy: .never)) // приложение само просит обновить виджет
    }
}

struct NowPlayingView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NowEntry

    private var status: String {
        if entry.playing { return "● В эфире" + (entry.subtitle.isEmpty ? "" : " · " + entry.subtitle) }
        return entry.subtitle.isEmpty ? "Нажмите ▶, чтобы слушать" : entry.subtitle
    }

    private var icon: some View {
        Image(systemName: entry.playing ? "pause.fill" : "play.fill")
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(Color(red: 0.055, green: 0.035, blue: 0.14))
            .frame(width: 46, height: 46)
            .background(Circle().fill(LinearGradient(colors: [Color(red: 0.12, green: 0.81, blue: 0.92), Color(red: 0.55, green: 0.42, blue: 1)], startPoint: .topLeading, endPoint: .bottomTrailing)))
    }

    @ViewBuilder private var button: some View {
        if #available(iOS 17.0, *) {
            Button(intent: YAiToggleIntent()) { icon }.buttonStyle(.plain)
        } else {
            icon // iOS 16: нажатие открывает приложение и сразу включает радио
        }
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(entry.title).font(.system(size: 15, weight: .bold)).foregroundColor(.white).lineLimit(2)
            Text(status).font(.system(size: 11, weight: .medium)).foregroundColor(entry.playing ? Color(red: 0.12, green: 0.81, blue: 0.92) : .gray).lineLimit(2)
        }
    }

    var body: some View {
        Group {
            if family == .systemSmall {
                VStack(alignment: .leading) {
                    HStack {
                        Image("WidgetLogo").resizable().frame(width: 34, height: 34).clipShape(RoundedRectangle(cornerRadius: 8))
                        Spacer()
                        button
                    }
                    Spacer(minLength: 6)
                    texts
                }
            } else {
                HStack(spacing: 12) {
                    Image("WidgetLogo").resizable().frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 13))
                    texts
                    Spacer(minLength: 4)
                    button
                }
            }
        }
        .widgetURL(URL(string: openURL))
        .yaiBackground()
    }

    private var openURL: String {
        if #available(iOS 17.0, *) { return "yaiplayradio://open" }
        return "yaiplayradio://play"
    }
}

extension View {
    @ViewBuilder func yaiBackground() -> some View {
        let color = Color(red: 0.055, green: 0.035, blue: 0.14)
        if #available(iOS 17.0, *) {
            containerBackground(color, for: .widget)
        } else {
            padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(color)
        }
    }
}

@main
struct YAiWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "YAiNowPlaying", provider: NowProvider()) { NowPlayingView(entry: $0) }
            .configurationDisplayName("YAiPlay Radio")
            .description("Станция и кнопка ▶")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}
