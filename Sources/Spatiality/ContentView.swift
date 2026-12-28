//
//  ContentView.swift
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var model: AppModel

    private var snapshot: Snapshot { model.snapshot }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            notice
            mode
            apps
            footer
        }
        .frame(width: 288, alignment: .leading)
        .padding(16)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 36, height: 36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Spatiality").font(.headline)
                Text(statusText).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("Spatiality", isOn: $model.settings.isOn)
                .toggleStyle(.switch)
                .labelsHidden()
        }
    }

    private var statusText: String {
        switch snapshot.status {
        case .off: "Off"
        case .noHeadphones: "Connect your headphones"
        case .ready: "Ready. Play something in any app"
        case .active: snapshot.mode == .off ? "Playing in stereo" : "Playing on \(snapshot.outputName)"
        case .needsPermission: "Permission needed"
        case .failed: "Not working, trying again"
        }
    }

    @ViewBuilder private var notice: some View {
        switch snapshot.status {
        case .needsPermission:
            Notice(text: "macOS does not let this app hear other apps yet. Allow Spatiality under System Audio Recording Only. Everything plays normally until then.",
                   button: "Open Privacy Settings", action: model.openPrivacySettings)
        case .failed(let reason):
            Notice(text: reason)
        default:
            EmptyView()
        }
    }

    private var mode: some View {
        VStack(alignment: .leading, spacing: 8) {
            if snapshot.hasMenu {
                HStack {
                    Label(snapshot.mode.name, systemImage: snapshot.mode.symbol).font(.body.weight(.medium))
                    Spacer()
                    if snapshot.headTracked { Button("Recenter") { model.pipeline.recenter() }.buttonStyle(.glass) }
                }
            } else {
                GlassEffectContainer(spacing: 8) {
                    HStack(spacing: 8) { ForEach(SpatialMode.allCases, content: modeTile) }
                }
            }
            if let modeDetail { Text(modeDetail).font(.caption).foregroundStyle(.secondary) }
        }
    }

    private func modeTile(_ mode: SpatialMode) -> some View {
        let isSelected = model.settings.mode == mode
        return Button { model.settings.mode = mode } label: {
            VStack(spacing: 6) {
                Image(systemName: mode.symbol).font(.title2).frame(height: 24)
                Text(mode.name).font(.caption.weight(.medium))
            }
            .foregroundStyle(isSelected ? .white : .primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .contentShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(isSelected ? .accentColor : nil).interactive(), in: .rect(cornerRadius: 16))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var modeDetail: String? {
        if snapshot.mode == .headTracked && snapshot.headTrackingDenied { return "Allow head tracking under Privacy, Motion & Fitness" }
        return snapshot.hasMenu ? "Change it in Control Center while something plays" : nil
    }

    @ViewBuilder private var apps: some View {
        if snapshot.apps.isEmpty {
            Text("Apps appear here once they play something").font(.caption).foregroundStyle(.secondary)
        } else {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(snapshot.apps) { AppRow(app: $0, model: model) }
                }
            }
            .frame(height: min(CGFloat(snapshot.apps.count) * 44 - 12, 240))
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Toggle("Open at login", isOn: Binding(get: { model.opensAtLogin }, set: { model.opensAtLogin = $0 }))
                Spacer()
                Button("Quit") { NSApplication.shared.terminate(nil) }.buttonStyle(.glass).buttonBorderShape(.capsule).keyboardShortcut("q")
            }
            if let error = model.loginItemError {
                Text(error).font(.caption).foregroundStyle(.red)
            }
        }
    }
}

private struct AppRow: View {
    let app: AudioApp
    @ObservedObject var model: AppModel

    var body: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: app.path))
                .resizable()
                .frame(width: 26, height: 26)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(app.name).lineLimit(1)
                Text(detail).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            Toggle(app.name, isOn: Binding(get: { app.treatment.isSpatial }, set: { model.setSpatial($0, for: app) }))
                .toggleStyle(.switch)
                .controlSize(.mini)
                .labelsHidden()
                .disabled(app.treatment == .leftAlone(.otherOutput))
        }
        .frame(height: 32)
    }

    private var detail: String {
        switch app.treatment {
        case .leftAlone(let reason): reason.text
        case .spatial: app.isPlaying ? "Spatial, in use" : "Spatial"
        }
    }
}

private struct Notice: View {
    let text: String
    var button: String?
    var action: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(.callout).fixedSize(horizontal: false, vertical: true)
            if let button { Button(button, action: action).buttonStyle(.glassProminent) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 12))
    }
}
