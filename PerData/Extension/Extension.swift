//
//  Extension.swift
//  PerData
//
//  Created by Jan Hovland on 14/10/2024.
//

import SwiftUI

extension UIDevice {
  
  static var idiom: UIUserInterfaceIdiom {
    UIDevice.current.userInterfaceIdiom
  }
  
  static var isIpad: Bool {
    idiom == .pad
  }
  
  static var isiPhone: Bool {
    idiom == .phone
  }
}

struct GradientGlassRoundedModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var lineWidth: CGFloat = 0.25
    var material: Material = .ultraThinMaterial
    var gradient: LinearGradient = .init(
        colors: [.white.opacity(0.6), .blue.opacity(0.4), .purple.opacity(0.3)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    func body(content: Content) -> some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(material)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(gradient, lineWidth: lineWidth)
            )
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 8)
    }
}

extension View {
    func gradientGlass(
        cornerRadius: CGFloat = 20,
        lineWidth: CGFloat = 0.75,
        material: Material = .ultraThinMaterial,
        gradient: LinearGradient? = nil
    ) -> some View {
        let defaultGradient = LinearGradient(
            colors: [.white.opacity(0.50), .gray.opacity(0.25)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        return modifier(
            GradientGlassRoundedModifier(
                cornerRadius: cornerRadius,
                lineWidth: lineWidth,
                material: material,
                gradient: gradient ?? defaultGradient
            )
        )
    }
}

extension StringProtocol {
    var firstUppercased: String { prefix(1).uppercased() + dropFirst() }
    var firstLowercased: String { prefix(1).lowercased() + dropFirst() }
}

/// Finn et tegn i en streng:
///    let greeting = "16:31"
///    let a = greeting[0] ----> "1"
///    let b = greeting[1] ----> "6"
///    let c = greeting[2]  ----> ":"
///    let d = greeting[3] ----> "3"
///    let e = greeting[4] ----> "1"
extension String {
    subscript(i: Int) -> String {
        String(self[index(startIndex, offsetBy: i)])
    }
}

extension String {
    var minutesSinceMidnight: Int? {
        let components = split(separator: ":")

        guard components.count == 2,
              let hours = Int(components[0]),
              let minutes = Int(components[1])
        else {
            return nil
        }

        return hours * 60 + minutes
    }
}
