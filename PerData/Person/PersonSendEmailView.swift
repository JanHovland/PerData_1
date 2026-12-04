//
//  PersonSendEmailView.swift
//  PerData
//
//  Created by Jan Hovland on 15/11/2021.
//

import MessageUI
import SwiftUI

struct PersonSendEmailView: View {
    var person: Person
    
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.colorScheme) var colorScheme

    @State var isShowingMailView = false
    @State var toRecipients: [String] = []
    @State var subject: String = ""
    @State var name: String = ""
    @State var messageBody: String = ""
    @State var result: Result<MFMailComposeResult, Error>? = nil
    
    var body: some View {
        NavigationStack {
            VStack {
                if MFMailComposeViewController.canSendMail() {
                    Button(action: {
                        toRecipients = [person.personEmail]
                        subject = String(localized: "Birthday greetings")
                        name = person.firstName
                        let message = String(localized: "Congratulation so much on your birthday ")
                        messageBody = message + name + ". 💥 🇳🇴 😀"
                        isShowingMailView.toggle()
                    }, label: {
                        Image(systemName: "envelope.fill")
                            .imageScale(.large)
                        Text("Show mail view")
                    })
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                } else {
                    ErrorMail()
                }
            }
            .foregroundStyle(colorScheme == .dark ? .white : .black)
            .navigationBarTitle("Send email", displayMode: .inline)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    ControlGroup {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            ReturnFromMenuView(text: "PersonOverView")
                        }
                    }
                    .controlGroupStyle(.navigation)
                }
            })
        }
        .sheet(isPresented: $isShowingMailView) {
            MailView(isShowing: $isShowingMailView,
                     toRecipients: $toRecipients,
                     subject: $subject,
                     messageBody: $messageBody,
                     result: $result)
        }
    }
}

struct ErrorMail: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack {
            HStack {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    ReturnFromMenuView(text: "PersonOverView")
                }
                Spacer()
            }
            .padding()
            VStack {
                Text("Error eMail")
                    .font(Font.largeTitle.weight(.bold))
                Spacer()
                Text("Can't send emails from this device")
                Spacer()
            }
        }
    }
}
