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
        
        // Resolve target month: if configuration is "Now" (0), use current month; else use selected month
        let m: Int = {
            let selected = configuration.month.monthNumber
            if selected == 0 {
                return Calendar.current.component(.month, from: Date())
            } else {
                return selected
            }
        }()
        
        let birthdays = Self.birthdaysSorted(from: fetched ?? [], month: m)
        return SimpleEntry(date: Date(),
                           configuration: configuration,
                           birthdays: birthdays)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        
        // Resolve target month: if configuration is "Now" (0), use current month; else use selected month
        let m: Int = {
            let selected = configuration.month.monthNumber
            if selected == 0 {
                return Calendar.current.component(.month, from: Date())
            } else {
                return selected
            }
        }()
        
        let fetched = try? await CloudKitPerson().getAllPersons(NSPredicate(value: true))
        let birthdays = Self.birthdaysSorted(from: fetched ?? [], month: m)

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
        
        // Resolve target month: if configuration is "Now" (0), use current month; else use selected month
        let m: Int = {
            let selected = month
            if selected == 0 {
                return Calendar.current.component(.month, from: Date())
            } else {
                return selected
            }
        }()
         
        return people
            .filter{getFirstTwoDigits(from: $0.dateMonthDay) == m}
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
        HStack(spacing: 0) {
                let m: Int = {
                    let selected = entry.configuration.month.monthNumber
                    if selected == 0 {
                        return Calendar.current.component(.month, from: Date())
                    } else {
                        return selected
                    }
                }()
            if family == .systemSmall {
                Text("\(monthName[m]).")
                    .font(.headline)
            } else {
                Text("\(String(localized: "Birthdays in")) \(monthName[m].firstLowercased).")
                    .font(.headline)
            }
        }
        if entry.birthdays.isEmpty {
            Text("No birthdays")
                .font(family == .systemSmall ? .footnote : .headline)
                .foregroundStyle(.secondary)
        } else {
            // Decide how many items to show per family
            let maxInFamily: Int = {
                switch family {
                case .systemSmall:
                    return 4
                case .systemMedium:
                    return 4
                case .systemLarge:
                    return 14
                default:
                    return 4
                }
            }()
            
            ForEach(entry.birthdays.prefix(maxInFamily), id: \.name) { item in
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

                switch family {
                case .systemMedium,
                     .systemLarge:
                    Grid {
                        GridRow {
                            Text("\(item.name)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            let yKey: LocalizedStringResource = calculatedAge <= 1 ? "year" : "years"
                            let y = String(localized: yKey)
                            Text("\(calculatedAge) \(y)")
                                .frame(maxWidth: .infinity, alignment: .center)
                            Text(UIDevice.isIpad ? e : d)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .font(.footnote)
                case .systemSmall:
                    Grid {
                        GridRow {
                            Text("\(item.name)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(UIDevice.isIpad ? f : f)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .font(.system(size: 12))
                default:
                    Grid {
                        GridRow {
                            Text("\(item.name)")
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(UIDevice.isIpad ? f : f)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .font(.footnote)
                }
            }
            let remaining = entry.birthdays.count - maxInFamily
            if remaining > 0 {
                Text("+\(remaining) \(String(localized: "more"))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        Spacer(minLength: 0)
    }

}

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
        .supportedFamilies(
            [.systemSmall,
             .systemMedium,
             .systemLarge,
            ]
        )
        
    }
}

func age(birthday: Date) -> Int {
    let yearNow = Calendar.current.component(.year, from: Date())
    let yearBirth = Calendar.current.component(.year, from: birthday)
    return yearNow - yearBirth
}

func getFirstTwoDigits(from string: String) -> Int? {
    return Int(string.prefix(2))
}

