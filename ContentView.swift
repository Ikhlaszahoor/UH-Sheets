import SwiftUI

struct ContentView: View {
    @StateObject private var vm = SpreadsheetViewModel.loadLast()

    var body: some View {
        SpreadsheetView()
            .environmentObject(vm)
    }
}
