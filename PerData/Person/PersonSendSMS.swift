//
//  PersonSendSMS.swift
//  PerData
//
//  Created by Jan Hovland on 15/11/2021.
//

import SwiftUI

func PersonSendSMS(person: Person) {
    /// Dokumentasjon  Apple URL Scheme Reference
    /// https://developer.apple.com/library/archive/featuredarticles/iPhoneURLScheme_Reference/Introduction/Introduction.html#//apple_ref/doc/uid/TP40007899-CH1-SW1

    var greeting = ""
    /// 1: Eventuelle blanke tegn i telefonnummeret må fjernes
    /// 2: Det sendes en SMS  ved å kalle UIApplication.shared.open(url)
    let prefix = "sms:"
    let phoneNumber = person.phoneNumber.replacingOccurrences(of: " ", with: "")

    let region = NSLocale.current.region?.identifier.lowercased()
    if region == "no" {
        greeting = "Gratulerer med fødselsdagen din "
    } else {
        greeting = "Happy birthday "
    }
    let message = prefix + phoneNumber + "&body=" + greeting + person.firstName  + ". 💥 💥 🇳🇴 🇳🇴 ❤️"
    if let url = URL(string:  message) {
        UIApplication.shared.open(url, options: [:])
    }
    
}
