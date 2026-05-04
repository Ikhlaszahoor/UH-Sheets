import Foundation

final class FormulaEngine {
    private weak var sheet: SpreadsheetViewModel?

    init(sheet: SpreadsheetViewModel) {
        self.sheet = sheet
    }

    func evaluate(_ formula: String, at address: CellAddress) -> CellValue {
        guard formula.hasPrefix("=") else { return .text(formula) }
        let expr = String(formula.dropFirst()).trimmingCharacters(in: .whitespaces).uppercased()

        // SUM
        if expr.hasPrefix("SUM("), let range = extractRange(expr, fn: "SUM") {
            let values = numericValues(in: range)
            return .number(values.reduce(0, +))
        }

        // AVERAGE
        if expr.hasPrefix("AVERAGE("), let range = extractRange(expr, fn: "AVERAGE") {
            let values = numericValues(in: range)
            guard !values.isEmpty else { return .error("DIV0") }
            return .number(values.reduce(0, +) / Double(values.count))
        }

        // MIN
        if expr.hasPrefix("MIN("), let range = extractRange(expr, fn: "MIN") {
            let values = numericValues(in: range)
            guard let min = values.min() else { return .error("VALUE") }
            return .number(min)
        }

        // MAX
        if expr.hasPrefix("MAX("), let range = extractRange(expr, fn: "MAX") {
            let values = numericValues(in: range)
            guard let max = values.max() else { return .error("VALUE") }
            return .number(max)
        }

        // COUNT
        if expr.hasPrefix("COUNT("), let range = extractRange(expr, fn: "COUNT") {
            let values = numericValues(in: range)
            return .number(Double(values.count))
        }

        // IF
        if expr.hasPrefix("IF(") {
            return evaluateIF(expr)
        }

        // Cell reference like A1, B3
        if let ref = parseCellRef(expr) {
            return sheet?.cellValue(at: ref) ?? .error("REF")
        }

        // Simple arithmetic
        if let result = evaluateArithmetic(expr) {
            return .number(result)
        }

        return .error("NAME")
    }

    private func extractRange(_ expr: String, fn: String) -> (CellAddress, CellAddress)? {
        let inner = expr.dropFirst(fn.count + 1).dropLast()
        let parts = inner.split(separator: ":").map(String.init)
        guard parts.count == 2,
              let start = parseCellRef(parts[0]),
              let end = parseCellRef(parts[1]) else { return nil }
        return (start, end)
    }

    private func numericValues(in range: (CellAddress, CellAddress)) -> [Double] {
        var values: [Double] = []
        let (start, end) = range
        for row in start.row...end.row {
            for col in start.col...end.col {
                let addr = CellAddress(row: row, col: col)
                if let n = sheet?.cellValue(at: addr).numericValue {
                    values.append(n)
                }
            }
        }
        return values
    }

    private func parseCellRef(_ s: String) -> CellAddress? {
        let letters = s.prefix(while: { $0.isLetter })
        let digits = s.dropFirst(letters.count)
        guard !letters.isEmpty, !digits.isEmpty,
              let row = Int(digits) else { return nil }
        let col = columnIndex(String(letters))
        return CellAddress(row: row - 1, col: col)
    }

    private func columnIndex(_ label: String) -> Int {
        label.uppercased().unicodeScalars.reduce(0) { $0 * 26 + Int($1.value) - 64 } - 1
    }

    private func evaluateIF(_ expr: String) -> CellValue {
        let inner = String(expr.dropFirst(3).dropLast())
        let parts = inner.split(separator: ",", maxSplits: 2).map(String.init)
        guard parts.count == 3 else { return .error("VALUE") }
        let condition = parts[0].trimmingCharacters(in: .whitespaces)
        let truePart = parts[1].trimmingCharacters(in: .whitespaces)
        let falsePart = parts[2].trimmingCharacters(in: .whitespaces)

        let result = evaluateCondition(condition)
        let branch = result ? truePart : falsePart

        if let n = Double(branch) { return .number(n) }
        if let val = evaluateArithmetic(branch) { return .number(val) }
        return .text(branch.trimmingCharacters(in: CharacterSet(charactersIn: "\"")))
    }

    private func evaluateCondition(_ condition: String) -> Bool {
        let ops = [">=", "<=", "<>", ">", "<", "="]
        for op in ops {
            if condition.contains(op) {
                let parts = condition.components(separatedBy: op)
                guard parts.count == 2 else { continue }
                let lhs = resolveValue(parts[0].trimmingCharacters(in: .whitespaces))
                let rhs = resolveValue(parts[1].trimmingCharacters(in: .whitespaces))
                if let l = Double(lhs), let r = Double(rhs) {
                    switch op {
                    case ">": return l > r
                    case "<": return l < r
                    case ">=": return l >= r
                    case "<=": return l <= r
                    case "<>": return l != r
                    case "=": return l == r
                    default: break
                    }
                }
            }
        }
        return false
    }

    private func resolveValue(_ s: String) -> String {
        if let ref = parseCellRef(s), let v = sheet?.cellValue(at: ref) {
            return v.displayString
        }
        return s
    }

    private func evaluateArithmetic(_ expr: String) -> Double? {
        let resolved = resolveAllRefs(expr)
        let expression = NSExpression(format: resolved)
        return expression.expressionValue(with: nil, context: nil) as? Double
    }

    private func resolveAllRefs(_ expr: String) -> String {
        var result = expr
        let pattern = try? NSRegularExpression(pattern: "[A-Z]+[0-9]+")
        let matches = pattern?.matches(in: expr, range: NSRange(expr.startIndex..., in: expr)) ?? []
        for match in matches.reversed() {
            if let range = Range(match.range, in: expr) {
                let ref = String(expr[range])
                if let addr = parseCellRef(ref),
                   let val = sheet?.cellValue(at: addr).numericValue {
                    result = result.replacingCharacters(in: range, with: String(val))
                }
            }
        }
        return result
    }
}
