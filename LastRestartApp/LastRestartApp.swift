import SwiftUI
import WidgetKit

@main
struct LastRestartApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        #if os(macOS)
        .windowResizability(.contentSize)
        #endif
    }
}

struct ContentView: View {
    private let device = DeviceInfo.current
    @State private var bootDate = BootTime.lastRestartDate()
    @State private var now = Date()

    var body: some View {
        #if os(macOS)
        cardContent
            .padding(20)
            .frame(width: 340)
            .onAppear { refresh() }
        #else
        NavigationStack {
            VStack {
                Spacer(minLength: 24)
                cardContent
                    .padding(22)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal, 20)
                Spacer()
            }
            .navigationTitle("Last Restart")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        refresh()
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                }
            }
        }
        .onAppear { refresh() }
        #endif
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: device.symbolName)
                    .font(.title2)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Last Restart")
                        .font(.headline)
                    Text("This \(device.displayName)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                #if os(macOS)
                Button {
                    refresh()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .help("Refresh widget")
                #endif
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(BootTime.mediumDateString(for: bootDate))
                    .font(.title3.weight(.semibold))
                Text(BootTime.timeString(for: bootDate))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text(BootTime.elapsedString(since: bootDate, relativeTo: now))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            Text(device.addWidgetInstructions)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func refresh() {
        bootDate = BootTime.lastRestartDate()
        now = Date()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
