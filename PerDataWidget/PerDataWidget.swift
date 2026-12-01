import SwiftUI
import WidgetKit

var persons: [Person] = []

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        return SimpleEntry(
            date: Date(),
            configuration: ConfigurationAppIntent(),
            birthdays: [(name: "Alice", date: Calendar.current.date(from: DateComponents(year: 1990, month: 11, day: 12)) ?? Date())]
        )
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        let fetched = try? await CloudKitPerson().getAllPersons(NSPredicate(value: true))
        let birthdays = Self.birthdaysSorted(from: fetched ?? [])

        return SimpleEntry(date: Date(),
                           configuration: configuration,
                           birthdays: birthdays)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        var entries: [SimpleEntry] = []

        let fetched = try? await CloudKitPerson().getAllPersons(NSPredicate(value: true))
        let birthdays = Self.birthdaysSorted(from: fetched ?? [])

        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
        let currentDate = Date()
        for hourOffset in 0 ..< 5 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = SimpleEntry(date: entryDate,
                                    configuration: configuration,
                                    birthdays: birthdays)
            entries.append(entry)
        }

        return Timeline(entries: entries, policy: .atEnd)
    }

    private static func birthdaysSorted(from people: [Person]) -> [(name: String, date: Date)] {
        let cal = Calendar.current
        let targetMonth = cal.component(.month, from: Date())
        return people
            .filter { cal.component(.month, from: $0.dateOfBirth) == targetMonth }
            .sorted { lhs, rhs in
                if lhs.dateMonthDay != rhs.dateMonthDay {
                    return lhs.dateMonthDay < rhs.dateMonthDay
                }
                return lhs.firstName.localizedCaseInsensitiveCompare(rhs.firstName) == .orderedAscending
            }
            .map { ($0.firstName, $0.dateOfBirth) }
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    let birthdays: [(name: String, date: Date)]
}

struct PerDataWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Her velges det hvordan den enkelte .family skal vises
            switch family {
            case .systemSmall:
                smallView

            case .systemMedium:
                mediumView

            case .systemLarge:
                mediumView

            default:
                smallView
            }
        }
        .containerBackground(for: .widget) {
            Color.blue.opacity(0.50)
        }
    }

    private var smallView: some View {
        Text("small")
    }

    @ViewBuilder
    private var mediumView: some View {
        let month = FormatDateToString(date: entry.date, format: "MMMM", timeZoneIdentifier: "Europe/Oslo")

        HStack(spacing: 0) {
            let b = String(localized: "Birthdays in ")
            Text("\(b)\(month)")
                .font(.headline)
        }
        if entry.birthdays.isEmpty {
            Text("No birthdays")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
            // Show up to 4 names to fit in small widgets
            ForEach(entry.birthdays.prefix(4), id: \.name) { item in
                let a = FormatDateToString(date: item.date,
                                           format: "dd",
                                           timeZoneIdentifier: "Europe/Oslo")
                // iPhone
                let d = FormatDateToString(date: item.date,
                                           format: a.contains("0") ? "E  d." : "E d.",
                                           timeZoneIdentifier: "Europe/Oslo")

                // iPad
                let e = FormatDateToString(date: item.date,
                                           format: a.contains("0") ? "EEEE  d." : "EEEE d.",
                                           timeZoneIdentifier: "Europe/Oslo")

                let calculatedAge = age(birthday: item.date)

                //
                // Legg merke til oppsettet på .frame,
                // aligns elementene i en linje med linjen under.
                //

                Grid {
                    GridRow {
                        Text("\(item.name)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        let y = String(localized: (calculatedAge <= 1) ? String.LocalizationValue("year") : String.LocalizationValue("years"))
                        Text("\(calculatedAge) \(y)")
                            .frame(maxWidth: .infinity, alignment: .center)
                        Text(UIDevice.isIpad ? e : d)
                            .font(.footnote).monospaced()
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .font(.footnote)
            }
            if family == .systemMedium {
                if entry.birthdays.count > 3 {
                    Text("+M\(entry.birthdays.count - 3) \(String(localized: "more"))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } else if family == .systemLarge {
                if entry.birthdays.count > 3 {
                    Text("+L\(entry.birthdays.count - 3) \(String(localized: "more"))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        Spacer(minLength: 0)
    }

    private var largeView: some View {
        Text("large")
    }
}

struct PerDataWidget: Widget {
    let kind: String = "PerDataWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind,
                               intent: ConfigurationAppIntent.self,
                               provider: Provider())
        { entry in PerDataWidgetEntryView(entry: entry) }
            .supportedFamilies(
                [.systemSmall,
                 .systemMedium,
                 .systemLarge]
            )
    }
}

func getMonthName(month: Int) -> String {
    var components = DateComponents()
    components.month = month

    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "nb_NO")
    formatter.dateFormat = "MMMM"

    let calendar = Calendar.current
    let date = calendar.date(from: components) ?? Date()

    return formatter.string(from: date)
}

func age(birthday: Date) -> Int {
    let yearNow = Calendar.current.component(.year, from: Date())
    let yearBirth = Calendar.current.component(.year, from: birthday)
    return yearNow - yearBirth
}
