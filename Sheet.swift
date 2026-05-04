import Foundation

struct Sheet: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var cells: [CellAddress: Cell] = [:]
    var rowCount: Int = 100
    var colCount: Int = 26
    var columnWidths: [Int: CGFloat] = [:]
    var rowHeights: [Int: CGFloat] = [:]

    init(name: String) {
        self.name = name
    }

    mutating func setCell(at address: CellAddress, input: String) {
        var cell = cells[address] ?? Cell(id: address)
        cell.rawInput = input
        cell.value = parseValue(input)
        cells[address] = cell
    }

    func getCell(at address: CellAddress) -> Cell {
        return cells[address] ?? Cell(id: address)
    }

    private func parseValue(_ input: String) -> CellValue {
        guard !input.isEmpty else { return .empty }
        if input.hasPrefix("=") {
            return .formula(input)
        }
        if let num = Double(input) {
            return .number(num)
        }
        return .text(input)
    }
}

struct Workbook: Codable {
    var id: UUID = UUID()
    var name: String
    var sheets: [Sheet]
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()

    init(name: String) {
        self.name = name
        self.sheets = [Sheet(name: "Sheet1")]
    }
}
