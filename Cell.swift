import Foundation
import SwiftUI

struct CellAddress: Hashable, Equatable, Codable {
    let row: Int
    let col: Int

    var label: String {
        let colLabel = columnLabel(col)
        return "\(colLabel)\(row + 1)"
    }

    private func columnLabel(_ index: Int) -> String {
        var result = ""
        var i = index
        repeat {
            result = String(UnicodeScalar(65 + (i % 26))!) + result
            i = i / 26 - 1
        } while i >= 0
        return result
    }
}

enum CellValue: Codable, Equatable {
    case empty
    case text(String)
    case number(Double)
    case formula(String)
    case error(String)

    var displayString: String {
        switch self {
        case .empty: return ""
        case .text(let s): return s
        case .number(let n): return n.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(n)) : String(n)
        case .formula(let f): return f
        case .error(let e): return "#\(e)"
        }
    }

    var numericValue: Double? {
        switch self {
        case .number(let n): return n
        case .text(let s): return Double(s)
        default: return nil
        }
    }
}

struct Cell: Identifiable, Codable, Equatable {
    var id: CellAddress
    var rawInput: String = ""
    var value: CellValue = .empty
    var isBold: Bool = false
    var isItalic: Bool = false
    var textAlignment: TextAlignment = .leading
    var backgroundColor: CodableColor? = nil
    var textColor: CodableColor? = nil
}

struct CodableColor: Codable, Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    var color: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }

    static func from(_ color: Color) -> CodableColor {
        let ui = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return CodableColor(red: Double(r), green: Double(g), blue: Double(b), alpha: Double(a))
    }
}
