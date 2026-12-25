//
//  ConfigurationAppIntent.swift
//  PerDataWidget
//
//  Created by Jan Hovland on 27/11/2026.
//

import AppIntents

struct ConfigurationAppIntent: WidgetConfigurationIntent {

    static var title: LocalizedStringResource = "Select Month"

    static var description = IntentDescription(
        "Select the month to display in the widget."
    )

    @Parameter(title: "Month", default: .january)
    var month: MonthOption

//    static var parameterSummary: some ParameterSummary {
//        Summary("Show month xxx") { // \\(.\$month)") {
//           // \.$month
//        }
//    }
}

