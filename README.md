# UH Sheets

A native iOS spreadsheet app by **THE UNITED HIGHES** — built with SwiftUI and Swift Charts. Supports iOS 17.0+.

## Features

- **Spreadsheet grid** — 100 rows × 26 columns, editable cells with row/column headers
- **Formula bar** — enter values or formulas directly
- **Formula engine** — `SUM`, `AVERAGE`, `MIN`, `MAX`, `COUNT`, `IF`, cell references (A1, B3), arithmetic expressions
- **Cell formatting** — bold, italic, text alignment (left/center/right), background/text color
- **Multiple sheets** — add, rename, delete tabs
- **Charts** — bar, line, area, pie charts using Swift Charts with live preview
- **Undo / Redo** — up to 50 levels
- **Auto-save** — persists to UserDefaults
- **System theme** — follows iOS light/dark mode

## Requirements

- Xcode 15+
- iOS 17.0+

## Getting Started

```bash
git clone https://github.com/YOUR_USERNAME/UHSheets.git
cd UHSheets
open UHSheets.xcodeproj
```

Then build and run on simulator or device.

## Project Structure

```
UHSheets/
├── App/
│   ├── UHSheetsApp.swift
│   └── Info.plist
├── Models/
│   ├── Cell.swift
│   ├── Sheet.swift
│   └── ChartConfig.swift
├── ViewModels/
│   └── SpreadsheetViewModel.swift
├── Views/
│   ├── ContentView.swift
│   ├── Spreadsheet/
│   │   ├── SpreadsheetView.swift
│   │   ├── GridView.swift
│   │   └── CellView.swift
│   └── Charts/
│       ├── ChartCreatorView.swift
│       └── ChartRenderView.swift
└── Utilities/
    └── FormulaEngine.swift
```

## Supported Formulas

| Formula | Example |
|---------|---------|
| SUM | `=SUM(A1:A10)` |
| AVERAGE | `=AVERAGE(B1:B5)` |
| MIN | `=MIN(C1:C20)` |
| MAX | `=MAX(D1:D10)` |
| COUNT | `=COUNT(A1:A10)` |
| IF | `=IF(A1>10,"High","Low")` |
| Cell ref | `=A1+B1` |
| Arithmetic | `=A1*2+5` |

## License

MIT — THE UNITED HIGHES
