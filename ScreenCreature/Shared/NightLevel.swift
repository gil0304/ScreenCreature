//
//  NightLevel.swift
//  ScreenCreature (Shared)
//
//  Time-of-day → "nightLevel" (0...100). This needs no Screen Time data at all —
//  Noizoo can look sleepy late at night purely from the clock. The resolver
//  treats nightLevel >= 65 as "sleepy".
//

import Foundation

enum NightLevel {
    static func current(date: Date = Date(), calendar: Calendar = .current) -> Int {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 0..<5:   return 95   // deep night
        case 5..<7:   return 55   // pre-dawn, winding down
        case 22..<24: return 75   // late evening
        case 21..<22: return 45
        default:      return 5    // daytime
        }
    }
}
