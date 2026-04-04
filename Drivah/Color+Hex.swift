//
//  Color+Hex.swift
//  Drivah
//

import SwiftUI

// Swift extensions let you add functionality to any existing type — including ones
// you don't own, like SwiftUI's Color. This is like monkey-patching a prototype
// in JavaScript, but with full type safety and no global pollution risk.
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255

        self.init(red: r, green: g, blue: b)
    }
}
