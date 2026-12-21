//
//  SignUpView.swift
//  PerData
//
//  Created by Jan Hovland on 20/11/2021.
//

import SwiftUI
import CloudKit

struct SignUpView : View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var userRecord = UserRecord(firstName: "", lastName: "", email: "", passWord: "", image: nil)
    @State private var showSheetImagePicker = false
    @State private var isAlertActive = false
    @State private var title: String = ""
    @State private var message: LocalizedStringKey = ""
    @State private var recordID: CKRecord.ID?
    @State private var indicatorShowing = false
    @State private var selectedImage = UIImage()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                profileImageView

                fieldsView

                Spacer(minLength: 50)
            }
            .padding(.horizontal, 10)
            .navigationTitle("Add a new User")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        ReturnFromMenuView(text: "SignInView")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Create Account") {
                        guard isValidForm else {
                            title = "Missing value(s)"
                            message = "All the fields must have a value"
                            isAlertActive = true
                            return
                        }
                        indicatorShowing = true
                        Task { await handleAddUser() }
                    }
                    .disabled(!isValidForm)
                }
            }
            .sheet(isPresented: $showSheetImagePicker) {
                ImagePicker(sourceType: .photoLibrary, selectedImage: $selectedImage, image: $userRecord.image)
            }
            .overlay {
                if indicatorShowing {
                    ProgressView().progressViewStyle(.circular)
                }
            }
            .alert(title, isPresented: $isAlertActive) {
                Button("OK", action: {})
            } message: {
                Text(message)
            }
        }
    }

    private var profileImageView: some View {
        Group {
            if let img = userRecord.image {
                Image(uiImage: img)
                    .resizable()
            } else {
                Image(systemName: "person.circle")
                    .resizable()
                    .font(Font.title.weight(.ultraLight)) 
            }
        }
        .frame(width: 80, height: 80)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.gray, lineWidth: 1))
        .contentShape(Circle())
        .onTapGesture { showSheetImagePicker.toggle() }
        .accessibilityLabel(userRecord.image == nil ? "Select profile image" : "Change profile image")
        .padding(.vertical, 40)
    }

    private var fieldsView: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "person.circle").font(.headline)
                TextField("First name", text: $userRecord.firstName)
                    .textContentType(.givenName)
            }
            .padding(7)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray, lineWidth: 1))

            HStack {
                Image(systemName: "person.circle").font(.headline)
                TextField("Last name", text: $userRecord.lastName)
                    .textContentType(.familyName)
            }
            .padding(7)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray, lineWidth: 1))

            HStack {
                Image(systemName: "envelope").font(.headline)
                TextField("Email", text: $userRecord.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            .padding(7)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray, lineWidth: 1))

            HStack {
                Image(systemName: "lock.circle").font(.headline)
                SecureField("Enter password", text: $userRecord.passWord)
                    .textContentType(.newPassword)
            }
            .padding(7)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray, lineWidth: 1))
        }
    }

    private var isValidForm: Bool {
        !userRecord.firstName.isEmpty &&
        !userRecord.lastName.isEmpty &&
        !userRecord.email.isEmpty &&
        !userRecord.passWord.isEmpty
    }

    @MainActor
    private func handleAddUser() async {
        defer { indicatorShowing = false }
        let value = await userRecordRecordID(userRecord)
        if value.0 != "" {
            message = value.0
            title = "Error message from the Server"
            isAlertActive = true
        } else {
            recordID = value.1
            if recordID != nil {
                message = "This userRecord exists"
                title = "UserRecord"
                isAlertActive = true
            } else {
                userRecord.recordID = recordID
                message = await saveUserRecord(userRecord)
                title = "Save"
                isAlertActive = true
            }
        }
    }
}

