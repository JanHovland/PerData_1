//
//  AppIntent.swift
//  PerDataWidget
//
//  Created by Jan Hovland on 27/11/2026.
//

import WidgetKit
import AppIntents

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "Configuration" }
    static var description: IntentDescription { "This is an example widget." }

    @Parameter(title: "Month Offset",
               description: "0 = current month, 1 = next month, -1 = previous month",
               default: 0)
    var monthOffset: Int
}
