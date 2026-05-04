import SwiftUI
import Charts

struct ChartCreatorView: View {
    @EnvironmentObject var vm: SpreadsheetViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var chartTitle = "New Chart"
    @State private var selectedType: ChartType = .bar
    @State private var labelInput = "A, B, C, D, E"
    @State private var valuesInput = "10, 25, 18, 35, 22"
    @State private var seriesLabel = "Series 1"
    @State private var selectedColor = Color.blue
    @State private var savedCharts: [ChartConfig] = []
    @State private var activeTab = 0

    private var parsedLabels: [String] {
        labelInput.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private var parsedValues: [Double] {
        valuesInput.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
    }

    private var previewConfig: ChartConfig {
        ChartConfig(
            title: chartTitle,
            chartType: selectedType,
            series: [ChartDataSeries(
                label: seriesLabel,
                values: parsedValues,
                color: CodableColor.from(selectedColor)
            )],
            xLabels: parsedLabels
        )
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $activeTab) {
                createTab.tabItem { Label("Create", systemImage: "plus.circle") }.tag(0)
                savedTab.tabItem { Label("Charts", systemImage: "chart.bar") }.tag(1)
            }
            .navigationTitle("Charts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .onAppear { savedCharts = vm.charts }
    }

    private var createTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                chartPreviewSection

                VStack(alignment: .leading, spacing: 16) {
                    fieldSection(title: "Chart Title") {
                        TextField("Title", text: $chartTitle)
                            .textFieldStyle(.roundedBorder)
                    }

                    fieldSection(title: "Chart Type") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(ChartType.allCases, id: \.self) { type in
                                    ChartTypeButton(type: type, isSelected: selectedType == type) {
                                        selectedType = type
                                    }
                                }
                            }
                        }
                    }

                    fieldSection(title: "X-Axis Labels (comma separated)") {
                        TextField("A, B, C...", text: $labelInput)
                            .textFieldStyle(.roundedBorder)
                    }

                    fieldSection(title: "Series Label") {
                        TextField("Series name", text: $seriesLabel)
                            .textFieldStyle(.roundedBorder)
                    }

                    fieldSection(title: "Values (comma separated)") {
                        TextField("10, 25, 18...", text: $valuesInput)
                            .textFieldStyle(.roundedBorder)
                    }

                    fieldSection(title: "Color") {
                        ColorPicker("Pick color", selection: $selectedColor)
                    }
                }
                .padding()

                Button {
                    saveChart()
                } label: {
                    Label("Save Chart", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
        }
    }

    private var savedTab: some View {
        Group {
            if savedCharts.isEmpty {
                ContentUnavailableView("No Charts", systemImage: "chart.bar",
                    description: Text("Create a chart from the Create tab"))
            } else {
                List {
                    ForEach(savedCharts) { config in
                        NavigationLink {
                            ChartDetailView(config: config)
                        } label: {
                            Label(config.title, systemImage: config.chartType.systemImage)
                        }
                    }
                    .onDelete { indices in
                        savedCharts.remove(atOffsets: indices)
                        vm.charts = savedCharts
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var chartPreviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Preview")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            ChartRenderView(config: previewConfig)
                .frame(height: 220)
                .padding(.horizontal)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
        }
        .padding(.top)
    }

    private func fieldSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }

    private func saveChart() {
        var charts = vm.charts
        charts.append(previewConfig)
        vm.charts = charts
        savedCharts = charts
        activeTab = 1
    }
}

// MARK: - Chart Type Button

struct ChartTypeButton: View {
    let type: ChartType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: type.systemImage)
                    .font(.title2)
                Text(type.rawValue)
                    .font(.caption2)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(.tertiarySystemBackground))
            .foregroundStyle(isSelected ? Color.accentColor : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 1.5)
            )
        }
    }
}

// MARK: - Chart Detail

struct ChartDetailView: View {
    let config: ChartConfig

    var body: some View {
        ChartRenderView(config: config)
            .navigationTitle(config.title)
            .navigationBarTitleDisplayMode(.inline)
            .padding()
    }
}
