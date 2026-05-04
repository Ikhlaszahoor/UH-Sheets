import SwiftUI

struct SpreadsheetView: View {
    @EnvironmentObject var vm: SpreadsheetViewModel
    @State private var showChartSheet = false
    @State private var renamingSheet: Int? = nil
    @State private var renameText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                FormulaBarView()
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Color(.systemBackground))

                Divider()

                GridView()
                    .ignoresSafeArea(.keyboard, edges: .bottom)

                Divider()

                SheetTabBar(
                    renamingSheet: $renamingSheet,
                    renameText: $renameText
                )
                .background(Color(.secondarySystemBackground))
            }
            .navigationTitle(vm.workbook.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button {
                        vm.undo()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    .disabled(vm.undoStack.isEmpty)

                    Button {
                        vm.redo()
                    } label: {
                        Image(systemName: "arrow.uturn.forward")
                    }
                    .disabled(vm.redoStack.isEmpty)
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showChartSheet = true
                    } label: {
                        Image(systemName: "chart.bar.fill")
                    }
                    FormatMenuView()
                }
            }
            .sheet(isPresented: $showChartSheet) {
                ChartCreatorView()
                    .environmentObject(vm)
            }
        }
    }
}

// MARK: - Formula Bar

struct FormulaBarView: View {
    @EnvironmentObject var vm: SpreadsheetViewModel

    var body: some View {
        HStack(spacing: 8) {
            Text(vm.selectedCell?.label ?? "—")
                .font(.system(.subheadline, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 44, alignment: .center)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(Color(.tertiarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 6))

            Image(systemName: "function")
                .foregroundStyle(.secondary)
                .font(.subheadline)

            TextField("Value or formula", text: $vm.formulaBarText)
                .font(.system(.body, design: .monospaced))
                .submitLabel(.done)
                .onSubmit {
                    vm.formulaBarCommit()
                }
        }
    }
}

// MARK: - Format Menu

struct FormatMenuView: View {
    @EnvironmentObject var vm: SpreadsheetViewModel

    var body: some View {
        Menu {
            Section("Style") {
                Button {
                    let current = vm.selectedCell.flatMap { vm.activeSheet.getCell(at: $0).isBold }
                    vm.setCellStyle(bold: !(current ?? false))
                } label: {
                    Label("Bold", systemImage: "bold")
                }

                Button {
                    let current = vm.selectedCell.flatMap { vm.activeSheet.getCell(at: $0).isItalic }
                    vm.setCellStyle(italic: !(current ?? false))
                } label: {
                    Label("Italic", systemImage: "italic")
                }
            }

            Section("Alignment") {
                Button { vm.setCellStyle(alignment: .leading) } label: {
                    Label("Left", systemImage: "text.alignleft")
                }
                Button { vm.setCellStyle(alignment: .center) } label: {
                    Label("Center", systemImage: "text.aligncenter")
                }
                Button { vm.setCellStyle(alignment: .trailing) } label: {
                    Label("Right", systemImage: "text.alignright")
                }
            }

            Section("Cell") {
                Button(role: .destructive) {
                    vm.deleteSelectedCells()
                } label: {
                    Label("Clear Cell", systemImage: "xmark.circle")
                }
            }
        } label: {
            Image(systemName: "textformat")
        }
    }
}

// MARK: - Sheet Tab Bar

struct SheetTabBar: View {
    @EnvironmentObject var vm: SpreadsheetViewModel
    @Binding var renamingSheet: Int?
    @Binding var renameText: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(vm.workbook.sheets.indices, id: \.self) { i in
                    SheetTabItem(
                        index: i,
                        isActive: i == vm.activeSheetIndex,
                        renamingSheet: $renamingSheet,
                        renameText: $renameText
                    )
                }

                Button {
                    vm.addSheet()
                } label: {
                    Image(systemName: "plus")
                        .font(.subheadline)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(height: 40)
    }
}

struct SheetTabItem: View {
    @EnvironmentObject var vm: SpreadsheetViewModel
    let index: Int
    let isActive: Bool
    @Binding var renamingSheet: Int?
    @Binding var renameText: String

    var body: some View {
        Group {
            if renamingSheet == index {
                TextField("Name", text: $renameText)
                    .font(.caption)
                    .frame(width: 80)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .onSubmit {
                        vm.renameSheet(at: index, to: renameText)
                        renamingSheet = nil
                    }
            } else {
                Text(vm.workbook.sheets[index].name)
                    .font(.caption)
                    .fontWeight(isActive ? .semibold : .regular)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isActive ? Color(.systemBackground) : Color.clear)
                    .overlay(alignment: .bottom) {
                        if isActive {
                            Rectangle()
                                .frame(height: 2)
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .onTapGesture {
                        vm.activeSheetIndex = index
                    }
                    .contextMenu {
                        Button("Rename") {
                            renameText = vm.workbook.sheets[index].name
                            renamingSheet = index
                        }
                        if vm.workbook.sheets.count > 1 {
                            Button("Delete", role: .destructive) {
                                vm.deleteSheet(at: index)
                            }
                        }
                    }
            }
        }
    }
}
