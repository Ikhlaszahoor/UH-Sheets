import Foundation
import SwiftUI
import Combine

@MainActor
final class SpreadsheetViewModel: ObservableObject {
    @Published var workbook: Workbook
    @Published var activeSheetIndex: Int = 0
    @Published var selectedCell: CellAddress? = nil
    @Published var selectionRange: (CellAddress, CellAddress)? = nil
    @Published var editingCell: CellAddress? = nil
    @Published var formulaBarText: String = ""
    @Published var charts: [ChartConfig] = []
    @Published var showChartCreator: Bool = false
    @Published var undoStack: [[CellAddress: Cell]] = []
    @Published var redoStack: [[CellAddress: Cell]] = []

    private var formulaEngine: FormulaEngine!

    var activeSheet: Sheet {
        get { workbook.sheets[activeSheetIndex] }
        set { workbook.sheets[activeSheetIndex] = newValue }
    }

    init(workbook: Workbook? = nil) {
        self.workbook = workbook ?? Workbook(name: "Untitled")
        self.formulaEngine = nil
        self.formulaEngine = FormulaEngine(sheet: self)
    }

    func selectCell(_ address: CellAddress) {
        selectedCell = address
        editingCell = nil
        formulaBarText = activeSheet.getCell(at: address).rawInput
    }

    func startEditing(_ address: CellAddress) {
        editingCell = address
        selectedCell = address
        formulaBarText = activeSheet.getCell(at: address).rawInput
    }

    func commitEdit(_ input: String, at address: CellAddress) {
        saveUndo()
        activeSheet.setCell(at: address, input: input)
        formulaBarText = input
        editingCell = nil
        resolveFormulas()
        save()
    }

    func formulaBarCommit() {
        guard let cell = selectedCell else { return }
        commitEdit(formulaBarText, at: cell)
    }

    func cellValue(at address: CellAddress) -> CellValue {
        let cell = activeSheet.getCell(at: address)
        if case .formula(let f) = cell.value {
            return formulaEngine.evaluate(f, at: address)
        }
        return cell.value
    }

    func displayValue(at address: CellAddress) -> String {
        cellValue(at: address).displayString
    }

    func resolveFormulas() {
        objectWillChange.send()
    }

    func addSheet() {
        let name = "Sheet\(workbook.sheets.count + 1)"
        workbook.sheets.append(Sheet(name: name))
        activeSheetIndex = workbook.sheets.count - 1
    }

    func deleteSheet(at index: Int) {
        guard workbook.sheets.count > 1 else { return }
        workbook.sheets.remove(at: index)
        activeSheetIndex = max(0, activeSheetIndex - 1)
    }

    func renameSheet(at index: Int, to name: String) {
        workbook.sheets[index].name = name
    }

    func setCellStyle(bold: Bool? = nil, italic: Bool? = nil, alignment: TextAlignment? = nil,
                      bgColor: Color? = nil, textColor: Color? = nil) {
        guard let address = selectedCell else { return }
        saveUndo()
        var cell = activeSheet.getCell(at: address)
        if let b = bold { cell.isBold = b }
        if let i = italic { cell.isItalic = i }
        if let a = alignment { cell.textAlignment = a }
        if let bg = bgColor { cell.backgroundColor = CodableColor.from(bg) }
        if let tc = textColor { cell.textColor = CodableColor.from(tc) }
        activeSheet.cells[address] = cell
        save()
    }

    func deleteSelectedCells() {
        guard let start = selectedCell else { return }
        saveUndo()
        if let (s, e) = selectionRange {
            for row in s.row...e.row {
                for col in s.col...e.col {
                    activeSheet.cells.removeValue(forKey: CellAddress(row: row, col: col))
                }
            }
        } else {
            activeSheet.cells.removeValue(forKey: start)
            formulaBarText = ""
        }
        save()
    }

    func saveUndo() {
        undoStack.append(activeSheet.cells)
        if undoStack.count > 50 { undoStack.removeFirst() }
        redoStack.removeAll()
    }

    func undo() {
        guard let prev = undoStack.popLast() else { return }
        redoStack.append(activeSheet.cells)
        activeSheet.cells = prev
        resolveFormulas()
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(activeSheet.cells)
        activeSheet.cells = next
        resolveFormulas()
    }

    func save() {
        workbook.modifiedAt = Date()
        if let data = try? JSONEncoder().encode(workbook) {
            UserDefaults.standard.set(data, forKey: "workbook_\(workbook.id)")
            UserDefaults.standard.set(workbook.id.uuidString, forKey: "last_workbook")
        }
    }

    static func loadLast() -> SpreadsheetViewModel {
        if let idStr = UserDefaults.standard.string(forKey: "last_workbook"),
           let id = UUID(uuidString: idStr),
           let data = UserDefaults.standard.data(forKey: "workbook_\(id)"),
           let wb = try? JSONDecoder().decode(Workbook.self, from: data) {
            return SpreadsheetViewModel(workbook: wb)
        }
        return SpreadsheetViewModel()
    }
}
