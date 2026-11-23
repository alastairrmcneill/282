import SwiftUI
import WidgetKit

// Keys and kind must match HomeWidgetRepository in lib/repos/home_widget_repository.dart.
private enum WidgetKeys {
  static let completed = "munros_completed"
  static let total = "munros_total"
  static let kind = "MunroProgressWidget"
}

private let defaultTotal = 282

// Set per build configuration via the APP_GROUP_ID build setting (see Info.plist).
private let appGroupId = Bundle.main.object(forInfoDictionaryKey: "AppGroupId") as? String

struct MunroProgressEntry: TimelineEntry {
  let date: Date
  let completed: Int?
  let total: Int

  var progress: Double {
    guard let completed, total > 0 else { return 0 }
    return min(Double(completed) / Double(total), 1)
  }

  var remaining: Int { max(total - (completed ?? 0), 0) }

  static let preview = MunroProgressEntry(date: Date(), completed: 117, total: defaultTotal)
}

struct MunroProgressProvider: TimelineProvider {
  func placeholder(in context: Context) -> MunroProgressEntry { .preview }

  func getSnapshot(in context: Context, completion: @escaping (MunroProgressEntry) -> Void) {
    let entry = currentEntry()
    completion(context.isPreview && entry.completed == nil ? .preview : entry)
  }

  // The app calls reloadTimelines whenever the count changes, so no scheduled refresh is needed.
  func getTimeline(in context: Context, completion: @escaping (Timeline<MunroProgressEntry>) -> Void) {
    completion(Timeline(entries: [currentEntry()], policy: .never))
  }

  private func currentEntry() -> MunroProgressEntry {
    let defaults = appGroupId.flatMap { UserDefaults(suiteName: $0) }
    let completed = defaults?.object(forKey: WidgetKeys.completed) as? Int
    let total = (defaults?.object(forKey: WidgetKeys.total) as? Int).flatMap { $0 > 0 ? $0 : nil } ?? defaultTotal
    return MunroProgressEntry(date: Date(), completed: completed.map { min(max($0, 0), total) }, total: total)
  }
}

// Mirrors MyLightColors / MyDarkColors in lib/support/theme.dart.
private extension Color {
  static func dynamic(light: UInt32, dark: UInt32) -> Color {
    Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
  }

  static let widgetBackground = dynamic(light: 0xFFFFFF, dark: 0x1F2937)
  static let widgetText = dynamic(light: 0x111827, dark: 0xFFFFFF)
  static let widgetTextMuted = dynamic(light: 0x6B7280, dark: 0x9CA3AF)
  static let widgetAccent = dynamic(light: 0x10B981, dark: 0x11A071)
  static let widgetTrack = dynamic(light: 0xE5E7EB, dark: 0x364153)
}

private extension UIColor {
  convenience init(hex: UInt32) {
    self.init(
      red: CGFloat((hex >> 16) & 0xFF) / 255,
      green: CGFloat((hex >> 8) & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255,
      alpha: 1)
  }
}

struct MunroProgressBar: View {
  let progress: Double

  var body: some View {
    GeometryReader { geometry in
      ZStack(alignment: .leading) {
        Capsule().fill(Color.widgetTrack)
        Capsule().fill(Color.widgetAccent).frame(width: geometry.size.width * progress)
      }
    }
    .frame(height: 8)
  }
}

struct MunroCountText: View {
  let entry: MunroProgressEntry
  let size: CGFloat

  var body: some View {
    HStack(alignment: .firstTextBaseline, spacing: 2) {
      Text(entry.completed.map(String.init) ?? "–")
        .font(.system(size: size, weight: .bold, design: .rounded))
        .foregroundColor(.widgetText)
        .minimumScaleFactor(0.6)
      Text("/\(entry.total)")
        .font(.system(size: size * 0.45, weight: .medium, design: .rounded))
        .foregroundColor(.widgetTextMuted)
    }
    .lineLimit(1)
  }
}

struct MunroSubtitleText: View {
  let entry: MunroProgressEntry

  var body: some View {
    Group {
      if entry.completed == nil {
        Text("Open 282 to sync your progress")
      } else if entry.remaining == 0 {
        Text("All \(entry.total) bagged! 🎉")
      } else {
        Text("\(entry.remaining) to go")
      }
    }
    .font(.caption)
    .foregroundColor(.widgetTextMuted)
    .lineLimit(2)
  }
}

struct MunroProgressSmallView: View {
  let entry: MunroProgressEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text("MUNROS BAGGED")
        .font(.system(size: 11, weight: .bold))
        .foregroundColor(.widgetAccent)
      MunroCountText(entry: entry, size: 40)
      if entry.completed != nil {
        MunroProgressBar(progress: entry.progress)
      }
      MunroSubtitleText(entry: entry)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }
}

struct MunroProgressMediumView: View {
  let entry: MunroProgressEntry

  var body: some View {
    HStack(spacing: 16) {
      ZStack {
        Circle().stroke(Color.widgetTrack, lineWidth: 10)
        Circle()
          .trim(from: 0, to: entry.progress)
          .stroke(Color.widgetAccent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
          .rotationEffect(.degrees(-90))
        Text("\(Int((entry.progress * 100).rounded()))%")
          .font(.system(size: 18, weight: .bold, design: .rounded))
          .foregroundColor(.widgetText)
      }
      .frame(width: 96, height: 96)

      VStack(alignment: .leading, spacing: 4) {
        Text("MUNROS BAGGED")
          .font(.system(size: 11, weight: .bold))
          .foregroundColor(.widgetAccent)
        MunroCountText(entry: entry, size: 40)
        MunroSubtitleText(entry: entry)
      }
      Spacer(minLength: 0)
    }
  }
}

struct MunroProgressCircularView: View {
  let entry: MunroProgressEntry

  var body: some View {
    Gauge(value: entry.progress) {
      Text("282")
    } currentValueLabel: {
      Text(entry.completed.map(String.init) ?? "–")
    }
    .gaugeStyle(.accessoryCircularCapacity)
  }
}

struct MunroProgressRectangularView: View {
  let entry: MunroProgressEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text("Munros bagged").font(.headline)
      Text("\(entry.completed.map(String.init) ?? "–") of \(entry.total)")
      Gauge(value: entry.progress) { EmptyView() }
        .gaugeStyle(.accessoryLinearCapacity)
    }
  }
}

struct MunroProgressWidgetEntryView: View {
  @Environment(\.widgetFamily) private var family
  let entry: MunroProgressEntry

  var body: some View {
    switch family {
    case .accessoryCircular:
      MunroProgressCircularView(entry: entry).widgetBackgroundCompat(nil)
    case .accessoryRectangular:
      MunroProgressRectangularView(entry: entry).widgetBackgroundCompat(nil)
    case .systemMedium:
      MunroProgressMediumView(entry: entry).widgetBackgroundCompat(.widgetBackground)
    default:
      MunroProgressSmallView(entry: entry).widgetBackgroundCompat(.widgetBackground)
    }
  }
}

private extension View {
  // iOS 17 requires containerBackground; iOS 16 needs the padding/background applied manually.
  @ViewBuilder
  func widgetBackgroundCompat(_ color: Color?) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      containerBackground(for: .widget) { color ?? Color.clear }
    } else if let color {
      padding().background(color)
    } else {
      self
    }
  }
}

struct MunroProgressWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: WidgetKeys.kind, provider: MunroProgressProvider()) { entry in
      MunroProgressWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Munro progress")
    .description("How many of the 282 munros you've bagged.")
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
  }
}

@main
struct MunroProgressWidgetBundle: WidgetBundle {
  var body: some Widget {
    MunroProgressWidget()
  }
}
