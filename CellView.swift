import SwiftUI

private let defaultColWidth: CGFloat = 90
private let defaultRowHeight: CGFloat = 36

struct CellView: View {
    @EnvironmentObject var vm: SpreadsheetViewModel
    let address: CellAddress
    @State private var editText: String = ""
    @FocusState private var isFocused: Bool

    private var cell: Cell { vm.activeSheet.getCell(at: address) }
    private var isSelected: Bool { vm.selectedCell == address }
    private var isEditing: Bool { vm.editingCell == address }

    private var colWidth: CGFloat {
        vm.activeSheet.columnWidths[address.col] ?? defaultColWidth
    }
    private var rowHeight: CGFloat {
        vm.activeSheet.rowHeights[address.row] ?? defaultRowHeight
    }

    var body: some View {
        ZStack {
            cellBackground

            if isEditing {
                TextField("", text: $editText)
                    .font(cellFont)
                    .multilineTextAlignment(cell.textAlignment == .center ? .center : cell.textAlignment == .trailing ? .trailing : .leading)
                    .padding(.horizontal, 4)
                    .focused($isFocused)
                    .onAppear {
                        editText = cell.rawInput
                        isFocused = true
                    }
                    .onSubmit {
                        vm.commitEdit(editText, at: address)
                    }
                    .submitLabel(.done)
            } else {
                Text(vm.displayValue(at: address))
                    .font(cellFont)
                    .foregroundStyle(cell.textColor?.color ?? Color.primary)
                    .multilineTextAlignment(cell.textAlignment == .center ? .center : cell.textAlignment == .trailing ? .trailing : .leading)
                    .frame(maxWidth: .infinity, alignment: frameAlignment)
                    .padding(.horizontal, 4)
                    .lineLimit(1)
            }
        }
        .frame(width: colWidth, height: rowHeight)
        .overlay(
            RoundedRectangle(cornerRadius: 0)
                .stroke(isSelected ? Color.accentColor : Color(.separator), lineWidth: isSelected ? 1.5 : 0.5)
        )
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            vm.startEditing(address)
        }
        .onTapGesture(count: 1) {
            vm.selectCell(address)
        }
    }

    @ViewBuilder
    private var cellBackground: some View {
        if let bg = cell.backgroundColor {
            bg.color
        } else if isSelected {
            Color.accentColor.opacity(0.1)
        } else {
            Color(.systemBackground)
        }
    }

    private var cellFont: Font {
        var f = Font.system(.caption)
        if cell.isBold { f = f.bold() }
        if cell.isItalic { f = f.italic() }
        return f
    }

    private var frameAlignment: Alignment {
        switch cell.textAlignment {
        case .center: return .center
        case .trailing: return .trailing
        default: return .leading
        }
    }
}
