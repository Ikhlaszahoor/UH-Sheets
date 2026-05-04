import Foundation
import SwiftUI

enum ChartType: String, CaseIterable, Codable {
    case bar = "Bar"
    case line = "Line"
    case pie = "Pie"
    case area = "Area"

    var systemImage: String {
        switch self {
        case .bar: return "chart.bar.fill"
        case .line: return "chart.line.uptrend.xyaxis"
        case .pie: return "chart.pie.fill"
        case .area: return "chart.bar.xaxis"
        }
    }
}

struct ChartDataSeries: Identifiable, Codable {
    var id: UUID = UUID()
    var label: String
    var values: [Double]
    var color: CodableColor
}

struct ChartConfig: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var chartType: ChartType
    var series: [ChartDataSeries]
    var xLabels: [String]
    var showLegend: Bool = true
    var showGrid: Bool = true

    static func sample() -> ChartConfig {
        ChartConfig(
            title: "Sample Chart",
            chartType: .bar,
            series: [
                ChartDataSeries(
                    label: "Series 1",
                    values: [10, 25, 18, 35, 22, 40],
                    color: CodableColor(red: 0.2, green: 0.5, blue: 0.9, alpha: 1)
                )
            ],
            xLabels: ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]
        )
    }
}
