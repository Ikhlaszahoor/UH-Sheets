import SwiftUI
import Charts

struct ChartRenderView: View {
    let config: ChartConfig

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !config.title.isEmpty {
                Text(config.title)
                    .font(.headline)
                    .padding(.horizontal)
            }

            switch config.chartType {
            case .bar:    barChart
            case .line:   lineChart
            case .pie:    pieChart
            case .area:   areaChart
            }

            if config.showLegend && config.series.count > 1 {
                legendView
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Bar

    @ViewBuilder
    private var barChart: some View {
        Chart {
            ForEach(config.series) { series in
                ForEach(Array(series.values.enumerated()), id: \.offset) { i, val in
                    BarMark(
                        x: .value("Label", config.xLabels.indices.contains(i) ? config.xLabels[i] : "\(i)"),
                        y: .value(series.label, val)
                    )
                    .foregroundStyle(series.color.color)
                }
            }
        }
        .chartXAxis { AxisMarks(values: .automatic) }
        .chartYAxis { AxisMarks(values: .automatic) }
        .frame(height: 160)
        .padding(.horizontal)
    }

    // MARK: - Line

    @ViewBuilder
    private var lineChart: some View {
        Chart {
            ForEach(config.series) { series in
                ForEach(Array(series.values.enumerated()), id: \.offset) { i, val in
                    LineMark(
                        x: .value("Label", config.xLabels.indices.contains(i) ? config.xLabels[i] : "\(i)"),
                        y: .value(series.label, val)
                    )
                    .foregroundStyle(series.color.color)
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Label", config.xLabels.indices.contains(i) ? config.xLabels[i] : "\(i)"),
                        y: .value(series.label, val)
                    )
                    .foregroundStyle(series.color.color)
                }
            }
        }
        .frame(height: 160)
        .padding(.horizontal)
    }

    // MARK: - Area

    @ViewBuilder
    private var areaChart: some View {
        Chart {
            ForEach(config.series) { series in
                ForEach(Array(series.values.enumerated()), id: \.offset) { i, val in
                    AreaMark(
                        x: .value("Label", config.xLabels.indices.contains(i) ? config.xLabels[i] : "\(i)"),
                        y: .value(series.label, val)
                    )
                    .foregroundStyle(series.color.color.opacity(0.4))
                    .interpolationMethod(.catmullRom)

                    LineMark(
                        x: .value("Label", config.xLabels.indices.contains(i) ? config.xLabels[i] : "\(i)"),
                        y: .value(series.label, val)
                    )
                    .foregroundStyle(series.color.color)
                    .interpolationMethod(.catmullRom)
                }
            }
        }
        .frame(height: 160)
        .padding(.horizontal)
    }

    // MARK: - Pie

    @ViewBuilder
    private var pieChart: some View {
        let first = config.series.first
        let values = first?.values ?? []
        let total = values.reduce(0, +)

        Chart {
            ForEach(Array(values.enumerated()), id: \.offset) { i, val in
                SectorMark(
                    angle: .value("Value", val),
                    innerRadius: .ratio(0.5),
                    angularInset: 2
                )
                .foregroundStyle(by: .value("Label",
                    config.xLabels.indices.contains(i) ? config.xLabels[i] : "\(i)"))
                .annotation(position: .overlay) {
                    if total > 0 {
                        Text(String(format: "%.0f%%", val / total * 100))
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
                }
            }
        }
        .frame(height: 180)
        .padding(.horizontal)
    }

    // MARK: - Legend

    private var legendView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(config.series) { series in
                    HStack(spacing: 5) {
                        Circle()
                            .fill(series.color.color)
                            .frame(width: 8, height: 8)
                        Text(series.label)
                            .font(.caption2)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}
