import WidgetKit
import SwiftUI

var persons: [Person] = []

struct Provider: AppIntentTimelineProvider {

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(),
                    configuration: ConfigurationAppIntent(),
                    birthDayMonth: ["Alice"])
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        
        let fetched = try? await CloudKitPerson().getAllPersons(NSPredicate(value: true))
        let names = Self.birthdayNames(from: fetched ?? [])

        return SimpleEntry(date: Date(),
                           configuration: configuration,
                           birthDayMonth: names)
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {

        var entries: [SimpleEntry] = []

        let fetched = try? await CloudKitPerson().getAllPersons(NSPredicate(value: true))
        let names = Self.birthdayNames(from: fetched ?? [])

        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
        let currentDate = Date()
        for hourOffset in 0 ..< 5 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = SimpleEntry(date: entryDate,
                                    configuration: configuration,
                                    birthDayMonth: names)
            entries.append(entry)
        }

        return Timeline(entries: entries, policy: .atEnd)
    }

    private static func birthdayNames(from people: [Person]) -> [String] {
        
        let cal = Calendar.current
        
        // let month = Calendar.current.component(.month, from: Date())
        
        return people.filter { cal.component(.month, from: $0.dateOfBirth) == 5}
            .map { $0.firstName }
            .sorted()
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    let birthDayMonth: [String]
}

struct PerDataWidgetEntryView : View {
    
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
//            let month = Calendar.current.component(.month, from: Date())
//            let monthName = getMonthName(from: Date())
            let monthName = getMonthName(month: 5)
            HStack (spacing: 0) {
                Text("Birthdays in ")
                    .font(.headline)
                Text("\(monthName)")
                    .font(.headline)
            }
            if entry.birthDayMonth.isEmpty {
                Text("No birthdays")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                // Show up to 4 names to fit in small widgets
                ForEach(entry.birthDayMonth.prefix(4), id: \.self) { name in
                    Text("• \(name)")
                        .font(.footnote)
                }
                if entry.birthDayMonth.count > 4 {
                    Text("+\(entry.birthDayMonth.count - 4) more")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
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
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Birthdays in November")
        .description("Shows people who have birthdays in November.")
    }
}

func getMonthName(from date: Date) -> String {
    date.formatted(
        .dateTime
            .month(.wide)
            .locale(Locale(identifier: "nb_NO"))
    )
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
