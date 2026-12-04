import SwiftUI
import WidgetKit

private let widgetGroupId = "group.com.tuapp.tasasWidgetApp"

struct TasasEntry: TimelineEntry {
  let date: Date
  let bcvUsd: String
  let bcvEur: String
  let usdt: String
}

struct TasasProvider: TimelineProvider {
  func placeholder(in context: Context) -> TasasEntry {
    TasasEntry(
      date: Date(),
      bcvUsd: "935,48",
      bcvEur: "1078,88",
      usdt: "1012,07"
    )
  }

  func getSnapshot(in context: Context, completion: @escaping (TasasEntry) -> Void) {
    let data = UserDefaults(suiteName: widgetGroupId)
    let rawUsd = data?.string(forKey: "bcv_usd")
    let rawEur = data?.string(forKey: "bcv_eur")
    let rawUsdt = data?.string(forKey: "usdt")

    let fallbackUsd = context.isPreview ? "935,48" : "--"
    let fallbackEur = context.isPreview ? "1078,88" : "--"
    let fallbackUsdt = context.isPreview ? "1012,07" : "--"

    let entry = TasasEntry(
      date: Date(),
      bcvUsd: (rawUsd?.isEmpty == false ? rawUsd! : fallbackUsd).replacingOccurrences(of: ".", with: ","),
      bcvEur: (rawEur?.isEmpty == false ? rawEur! : fallbackEur).replacingOccurrences(of: ".", with: ","),
      usdt: (rawUsdt?.isEmpty == false ? rawUsdt! : fallbackUsdt).replacingOccurrences(of: ".", with: ",")
    )
    completion(entry)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<TasasEntry>) -> Void) {
    getSnapshot(in: context) { entry in
      let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
      let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
      completion(timeline)
    }
  }
}

struct TasasWidgetEntryView: View {
  var entry: TasasProvider.Entry

  private var backgroundGradient: LinearGradient {
    LinearGradient(
      gradient: Gradient(colors: [
        Color(red: 0x06 / 255.0, green: 0x22 / 255.0, blue: 0x2E / 255.0),
        Color(red: 0x07 / 255.0, green: 0x45 / 255.0, blue: 0x42 / 255.0),
        Color(red: 0x08 / 255.0, green: 0x7A / 255.0, blue: 0x56 / 255.0),
      ]),
      startPoint: .leading,
      endPoint: .trailing
    )
  }

  var body: some View {
    VStack(spacing: 8) {
      TasasPillRow(label: "BCV $", value: "Bs. \(entry.bcvUsd)")
      TasasPillRow(label: "EUR €", value: "Bs. \(entry.bcvEur)")
      TasasPillRow(label: "USDT", value: "Bs. \(entry.usdt)")
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 12)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .modifier(WidgetBackgroundModifier(gradient: backgroundGradient))
  }
}

private struct TasasPillRow: View {
  let label: String
  let value: String

  var body: some View {
    HStack {
      Text(label)
        .font(.system(size: 18, weight: .bold))
        .foregroundColor(.white)
        .lineLimit(1)
      Spacer()
      Text(value)
        .font(.system(size: 18, weight: .bold))
        .foregroundColor(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
    .padding(.horizontal, 16)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(
      Capsule()
        .fill(Color.white.opacity(0.21))
    )
  }
}

private struct WidgetBackgroundModifier: ViewModifier {
  let gradient: LinearGradient

  func body(content: Content) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      content
        .containerBackground(for: .widget) {
          gradient
        }
    } else {
      content
        .background(gradient)
    }
  }
}

@main
struct TasasWidget: Widget {
  let kind: String = "TasasWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: TasasProvider()) { entry in
      TasasWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Tasas VE")
    .description("Muestra las tasas de Dólar BCV, Euro BCV y USDT en tiempo real.")
    .supportedFamilies([.systemMedium])
    .contentMarginsDisabledIfAvailable()
  }
}

private extension WidgetConfiguration {
  func contentMarginsDisabledIfAvailable() -> some WidgetConfiguration {
    if #available(iOSApplicationExtension 17.0, *) {
      return self.contentMarginsDisabled()
    } else {
      return self
    }
  }
}

struct TasasWidget_Previews: PreviewProvider {
  static var previews: some View {
    TasasWidgetEntryView(
      entry: TasasEntry(
        date: Date(),
        bcvUsd: "935,48",
        bcvEur: "1078,88",
        usdt: "1012,07"
      )
    )
    .previewContext(WidgetPreviewContext(family: .systemMedium))
  }
}
