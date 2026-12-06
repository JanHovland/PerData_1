//
//  CabinReservationView.swift
//  PerData
//
//  Created by Jan Hovland on 15/11/2021.
//

import SwiftUI

struct CabinReservationView: View {
    var person: Person

    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) var colorScheme

    @State private var title: LocalizedStringKey = ""
    @State private var message: LocalizedStringKey = ""
    @State private var hudMessage: String = ""
    @State private var indicatorShowing = false
    @State private var fromDatePicker = Date()
    @State private var toDatePicker = Date()
    @State private var saveCabinReservation = false

    @State private var cabin = Cabin(firstName: "",
                                     lastName: "",
                                     fromDate: 0,
                                     toDate: 0)

    @State private var isAlertActive = false

    var body: some View {
        NavigationStack {
            VStack {
                Grid {
                    GridRow {
                        Text(cabin.firstName)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(cabin.lastName)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .gradientGlass()
                .padding(.vertical, 20)
                .padding(.horizontal, 20)

                VStack {
                    DatePicker(
                        String(localized: "From date"),
                        selection: $fromDatePicker,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(CompactDatePickerStyle())
                    .padding(.vertical, 10)

                    DatePicker(
                        String(localized: "To date"),
                        selection: $toDatePicker,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(CompactDatePickerStyle())
                    .padding(.top, 10)
                }
                .gradientGlass()
                .padding(.horizontal, 20)

                Spacer()
            }
            .navigationBarTitle("Cabin reservation", displayMode: .inline)
            .foregroundStyle(colorScheme == .dark ? .white : .black)
            .task {
                cabin.firstName = person.firstName
                cabin.lastName = person.lastName
            }
            .alert(title, isPresented: $isAlertActive) {
                Button("OK", action: {})
            } message: {
                Text(message)
            }
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        // Rutine for å returnere til personoversikten
                        presentationMode.wrappedValue.dismiss()
                    }, label: {
                        ReturnFromMenuView(text: "PersonOverView")
                            .foregroundStyle(colorScheme == .dark ? .white : .black)
                    })
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Rutine for å lagre reservasjonen
                        cabin.fromDate = Int(DateToInt(date: fromDatePicker))
                        cabin.toDate = Int(DateToInt(date: toDatePicker))
                        Task {
                            await SaveCabinReservation(cabin: cabin)
                        }
                    }, label: {
                        Text("Store")
                            .font(Font.headline.weight(.light))
                    })
                }
            })
        }
    }

    @MainActor
    func SaveCabinReservation(cabin: Cabin) async {
        let from = cabin.fromDate
        let to = cabin.toDate
        if from <= to {
            if cabin.firstName.count > 0 {
                var value: (LocalizedStringKey, Bool)
                let predicate = NSPredicate(format: "firstName == %@ AND lastName == %@ AND fromDate == %i AND toDate == %i", cabin.firstName, cabin.lastName, cabin.fromDate as CVarArg, cabin.toDate as CVarArg)
                value = await cabinExist(predicate, cabin)
                if value.0 != "" {
                    message = value.0
                    title = "Error Cabin reservation"
                    isAlertActive.toggle()
                } else {
                    if value.1 == true {
                        message = "This record was saved earlier"
                        title = "Cabin reservation"
                        isAlertActive.toggle()
                    } else {
                        await message = saveCabin(cabin)
                        title = "Cabin reservation saved"
                        isAlertActive.toggle()
                    }
                }
            } else {
                title = "Cabin reservation"
                message = "Name must contain a value."
                isAlertActive.toggle()
            }
        } else {
            title = "From date / To date"
            message = "From date must be earlier than To date."
            isAlertActive.toggle()
        }
    }
}
