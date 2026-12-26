import SwiftUI
import WidgetKit
import AppIntents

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
        
        
        let m = Int(configuration.month.rawValue) ?? 1
        
        let birthdays = Self.birthdaysSorted(from: fetched ?? [], month: configuration.month.monthNumber)
//        let birthdays = Self.birthdaysSorted(from: fetched ?? [])

        return SimpleEntry(date: Date(),
                           configuration: configuration,
                           birthdays: birthdays)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        // Fetch data once per refresh
        
        
        let m = configuration.month.monthNumber
        
        
        let fetched = try? await CloudKitPerson().getAllPersons(NSPredicate(value: true))
        let birthdays = Self.birthdaysSorted(from: fetched ?? [], month: configuration.month.monthNumber)
//        let birthdays = Self.birthdaysSorted(from: fetched ?? [])

        // Align the entry date to the start of the current hour
        let now = Date()
        let startOfHour = Calendar.current.dateInterval(of: .hour, for: now)?.start ?? now
        
        
       

        // Create a single entry for the current hour
        let entry = SimpleEntry(date: startOfHour,
                                configuration: configuration,
                                birthdays: birthdays)

        // Schedule the next refresh for exactly one hour after the start of this hour
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 1, to: startOfHour) ?? now.addingTimeInterval(3600)

        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    private static func birthdaysSorted(from people: [Person], month: Int) -> [(name: String, date: Date)] {
//    private static func birthdaysSorted(from people: [Person]) -> [(name: String, date: Date)] {
        
//       let cal = Calendar.current
        // Compute the target month by applying the offset to the current date
//        let now = Date()
//        let targetDate = cal.date(byAdding: .month, value: 0, to: now) ?? now
//        let targetMonth = month // cal.component(.month, from: targetDate)

        return people
//            .filter { cal.component(.month, from: $0.dateOfBirth) == month }
//            .filter { cal.component(.month, from: (Int(getMonth(date: $0.dateOfBirth))) == month }
//            .filter {Int($0.dateMonthDay.suffix(2)) == month}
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
            mediumView
        }
        .containerBackground(for: .widget) {
            Color.blue.opacity(0.50)
        }
    }

    @ViewBuilder
    private var mediumView: some View {
        let cal = Calendar.current
//        let headerBaseDate = cal.date(byAdding: .month, value: entry.configuration.monthOffset, to: entry.date) ?? entry.date
        let headerBaseDate = cal.date(byAdding: .month, value: 0, to: entry.date) ?? entry.date
        let month = FormatDateToString(date: headerBaseDate, format: "MMMM", timeZoneIdentifier: "Europe/Oslo")
        let month1 = FormatDateToString(date: headerBaseDate, format: "MMM", timeZoneIdentifier: "Europe/Oslo")
        HStack(spacing: 0) {
            if family == .systemSmall {
                Text("\(String(localized: "Birthdays")) \(month1)")
                    .font(.system(size: 13)).fontWeight(.bold)
            } else {
                Text("\(String(localized: "Birthdays in")) \(month)")
                    .font(.headline)
            }
        }
        if entry.birthdays.isEmpty {
            Text("No birthdays")
                .font(family == .systemSmall ? .footnote : .headline)
                .foregroundStyle(.secondary)
        } else {
            // Show up to 4 names to fit in small widgets
            ForEach(entry.birthdays.prefix(4), id: \.name) { item in
                let a = FormatDateToString(date: item.date,
                                           format: "dd",
                                           timeZoneIdentifier: "Europe/Oslo")
                // iPhone medium, large
                let d = FormatDateToString(date: item.date,
                                           format: a.contains("0") ? "E  d." : "E d.",
                                           timeZoneIdentifier: "Europe/Oslo")

                // iPad medium, large
                let e = FormatDateToString(date: item.date,
                                           format: a.contains("0") ? "EEEE  d." : "EEEE d.",
                                           timeZoneIdentifier: "Europe/Oslo")

                // iPhone og iPad small
                let f = FormatDateToString(date: item.date,
                                           format: a.contains("0") ? "  d." : " d.",
                                           timeZoneIdentifier: "Europe/Oslo")
               
                let calculatedAge = age(birthday: item.date)

                //
                // Legg merke til oppsettet på .frame,
                // aligns elementene i en linje med linjen under.
                //

                if family == .systemMedium || family == .systemLarge {
                    Grid {
                        GridRow {
                            Text("\(item.name)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            let y = String(localized: (calculatedAge <= 1) ? String.LocalizationValue("year") : String.LocalizationValue("years"))
                            Text("\(calculatedAge) \(y)")
                                .frame(maxWidth: .infinity, alignment: .center)
                            Text(UIDevice.isIpad ? e : d)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .font(.footnote)
                } else if family == .systemSmall {
                    Grid {
                        GridRow {
                            Text("\(item.name)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(UIDevice.isIpad ? f : f)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .font(.system(size: 12))
                }
            }
            if family == .systemMedium || family == .systemSmall {
                if entry.birthdays.count > 3 {
                    Text("+\(entry.birthdays.count - 3) \(String(localized: "more"))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } else if family == .systemLarge {
                if entry.birthdays.count > 12 {
                    Text("+\(entry.birthdays.count - 12) \(String(localized: "more"))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        Spacer(minLength: 0)
    }

}

//struct PerDataWidget: Widget {
//    let kind: String = "PerDataWidget"
//
//    var body: some WidgetConfiguration {
//        AppIntentConfiguration(kind: kind,
//                               intent: ConfigurationAppIntent.self,
//                               provider: Provider())
//        { entry in PerDataWidgetEntryView(entry: entry) }
//            .supportedFamilies(
//                [.systemSmall,
//                 .systemMedium,
//                 .systemLarge]
//            )
//    }
//}

struct PerDataWidget: Widget {

    var body: some WidgetConfiguration {

        AppIntentConfiguration(
            kind: "PerDataWidget",
            intent: ConfigurationAppIntent.self,
            provider: Provider()
        ) { entry in

            PerDataWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Monthly Widget")
        .description("Display information for a selected month.")
        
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

func getMonth(from date: Date, timeZone: TimeZone) -> Int {
    var calendar = Calendar.current
    calendar.timeZone = timeZone
    return calendar.component(.month, from: date)
}

func getMonth(date: Date) -> Int {
    Calendar.current.component(.month, from: date)
}
