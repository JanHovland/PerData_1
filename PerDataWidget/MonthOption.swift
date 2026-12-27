//
//  MonthOption.swift
//  PerDataWidgetExtension
//
//  Created by Jan Hovland on 25/12/2026.
//

import AppIntents
import SwiftUI

enum MonthOption: String, AppEnum {

    case now
    case january
    case february
    case march
    case april
    case may
    case june
    case july
    case august
    case september
    case october
    case november
    case december

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: LocalizedStringResource("Month"))
    }

    static var caseDisplayRepresentations: [MonthOption: DisplayRepresentation] {
        [
            .now: DisplayRepresentation(title: LocalizedStringResource("This month")),
            .january: DisplayRepresentation(title: LocalizedStringResource("January")),
            .february: DisplayRepresentation(title: LocalizedStringResource("February")),
            .march: DisplayRepresentation(title: LocalizedStringResource("March")),
            .april: DisplayRepresentation(title: LocalizedStringResource("April")),
            .may: DisplayRepresentation(title: LocalizedStringResource("May")),
            .june: DisplayRepresentation(title: LocalizedStringResource("June")),
            .july: DisplayRepresentation(title: LocalizedStringResource("July")),
            .august: DisplayRepresentation(title: LocalizedStringResource("August")),
            .september: DisplayRepresentation(title: LocalizedStringResource("September")),
            .october: DisplayRepresentation(title: LocalizedStringResource("October")),
            .november: DisplayRepresentation(title: LocalizedStringResource("November")),
            .december: DisplayRepresentation(title: LocalizedStringResource("December"))
        ]
    }

    var monthNumber: Int {
        switch self {
        case .now: 0
        case .january: 1
        case .february: 2
        case .march: 3
        case .april: 4
        case .may: 5
        case .june: 6
        case .july: 7
        case .august: 8
        case .september: 9
        case .october: 10
        case .november: 11
        case .december: 12
        }
    }
  
   
}
 
var monthName: [String] = [
    String(localized: "This month"),
    String(localized: "January"),
    String(localized: "February"),
    String(localized: "March"),
    String(localized: "April"),
    String(localized: "May"),
    String(localized: "June"),
    String(localized: "July"),
    String(localized: "August"),
    String(localized: "September"),
    String(localized: "October"),
    String(localized: "November"),
    String(localized: "December")
]

