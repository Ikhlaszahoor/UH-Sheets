import SwiftUI

private let defaultColWidth: CGFloat = 90
private let defaultRowHeight: CGFloat = 36
private let headerWidth: CGFloat = 44
private let headerHeight: CGFloat = 28

struct GridView: View {
    @EnvironmentObject var vm: SpreadsheetViewModel

    private var colCount: Int { vm.activeSheet.colCount }
    private var rowCount: Int { vm.activeSheet.rowCount }

    var body: some View {
        ScrollView([.horizontal, .vertical], showsIndicators: true) {
            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    // Column headers row
                    HStack(spacing: 0) {
                        cornerCell
                        ForEach(0..<colCount, id: \.self) { col in
                            columnHeader(col)
                        }
                    }

                    // Data rows
                    ForEach(0..<rowCount, id: \.self) { row in
                        HStack(spacing: 0) {
                            rowHeader(row)
                            ForEach(0..<colCount, id: \.self) { col in
                                CellView(address: CellAddress(row: row, col: col))
                            }
                        }
                    }
                }
            }
        }
        .background(Color(.systemBackground))
    }

    private var cornerCell: some View {
        Color(.secondarySystemBackground)
            .frame(width: headerWidth, height: headerHeight)
            .overlay(Divider(), alignment: .bottom)
            .overlay(Divider().frame(maxHeight: .infinity), alignment: .trailing)
    }

    private func columnHeader(_ col: Int) -> some View {
        let addr = CellAddress(row: 0, col: col)
        let isSelected = vm.selectedCell?.col == col
        return Text(addr.label.prefix(while: { $0.isLetter }))
            .font(.system(.caption, design: .monospaced).weight(.medium))
            .foregroundStyle(isSelected ? Color.accentColor : .secondary)
            .frame(width: colWidth(col), height: headerHeight)
            .background(isSelected ? Color.accentColor.opacity(0.08) : Color(.secondarySystemBackground))
            .overlay(Divider(), alignment: .bottom)
            .overlay(Divider().frame(maxHeight: .infinity), alignment: .trailing)
    }

    private func rowHeader(_ row: Int) -> some View {
        let isSelected = vm.selectedCell?.row == row
        return Text("\(row + 1)")
            .font(.system(.caption, design: .monospaced).weight(.medium))
            .foregroundStyle(isSelected ? Color.accentColor : .secondary)
            .frame(width: headerWidth, height: rowHeight(row))
            .background(isSelected ? Color.accentColor.opacity(0.08) : Color(.secondarySystemBackground))
            .overlay(Divider(), alignment: .bottom)
            .overlay(Divider().frame(maxHeight: .infinity), alignment: .trailing)
    }

    private func colWidth(_ col: Int) -> CGFloat {
        vm.activeSheet.columnWidths[col] ?? defaultColWidth
    }

    private func rowHeight(_ row: Int) -> CGFloat {
        vm.activeSheet.rowHeights[row] ?? defaultRowHeight
    }
}
