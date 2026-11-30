import WidgetKit
import SwiftUI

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
        let targetMonth = cal.component(.month, from: Date().adding(days: -30))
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

struct PerDataWidgetEntryView : View {
    
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack (spacing: 0) {
                Text("Birthdays")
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
                    let d = FormatDateToString(date: item.date,
                                               format: a.contains("0") ? "EEEE  d. MMM" : "EEEE d. MMM",
                                               timeZoneIdentifier: "Europe/Oslo")
                    
//                        Grid {
//                            
//                            GridRow {
//                                Text("• \(item.name)")
//                            }
//                            .gridColumnAlignment(.leading)
//                            
//                            GridRow {
//                                Text(d)
//                                
//                            }
//                            .gridColumnAlignment(.trailing)
//                            
//                        }
//                        .font(.footnote)

                    HStack {
                        
                        HStack {
                            Text("• \(item.name)")
                                .font(.footnote)
                            
                            Spacer()
                            
                        }
                        HStack (alignment: .center) {
                           // Spacer()
                            
                            Text(d)
                          //  Spacer()
                        }
                        .font(.footnote)
                    }
                    .padding(.horizontal, 10)
                    
               }
                if entry.birthdays.count > 4 {
                    Text("+\(entry.birthdays.count - 4) more")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        ///
        /// Setter min egen bakgrunn
        ///
        .containerBackground(for: .widget) {
            Color.blue
        }
        .padding()
    }
        
}

struct PerDataWidget: Widget {
 
    let kind: String = "PerDataWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind,
                               intent: ConfigurationAppIntent.self,
                               provider: Provider()) { entry in PerDataWidgetEntryView(entry: entry)
            ///
            /// Fjerner system bakgrunn
            ///
            /// .containerBackground(.fill.tertiary, for: .widget)
            ///
        }
        .configurationDisplayName("Birthdays in November")
        .description("Shows people who have birthdays in November.")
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
