//
//  ContentView.swift
//
//  Changed for Spatiality by sushanshakya77, 2026. See NOTICE.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var model: AppModel
    @State private var showsOtherApps = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var snapshot: Snapshot { model.snapshot }
    private var isAvailable: Bool { snapshot.status != .off && snapshot.status != .noHeadphones }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            notice
            if snapshot.status == .noHeadphones { connectHint }
            modes
            apps
        }
        .frame(width: 300, alignment: .leading)
        .padding(16)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 38, height: 38)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text("spatiality.").font(.headline)
                Text(statusText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .contentTransition(.opacity)
            }
            Spacer(minLength: 4)
            more
            Toggle("Spatiality", isOn: $model.settings.isOn)
                .toggleStyle(.switch)
                .controlSize(.small)
                .labelsHidden()
        }
    }

    private var statusText: String {
        switch snapshot.status {
        case .off: "Off"
        case .noHeadphones, .active: snapshot.outputName
        case .ready: "Ready to play"
        case .needsPermission: "Permission needed"
        case .failed: "Trying again"
        }
    }

    private var more: some View {
        Menu {
            Button("Recenter Head Tracking") { model.pipeline.recenter() }.disabled(!snapshot.headTracked)
            Toggle("Open at Login", isOn: Binding(get: { model.opensAtLogin }, set: { model.opensAtLogin = $0 }))
            Divider()
            Button("Quit Spatiality") { NSApplication.shared.terminate(nil) }.keyboardShortcut("q")
        } label: {
            Label("More", systemImage: "ellipsis").labelStyle(.iconOnly)
        }
        .menuIndicator(.hidden)
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .fixedSize()
    }

    @ViewBuilder private var notice: some View {
        switch snapshot.status {
        case .needsPermission:
            Notice(text: "To make Spotify and other apps spatial, allow Spatiality under System Audio Recording Only. Until then, everything plays as before.",
                   button: "Open Privacy Settings", action: model.openPrivacySettings)
        case .failed(let reason):
            Notice(text: reason)
        default:
            if let error = model.loginItemError { Notice(text: error) }
        }
    }

    private var connectHint: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Connect AirPods or other headphones").font(.body.weight(.medium))
                Text("Until then, Spotify and many other apps stay in plain stereo.").font(.subheadline).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: "airpods.pro")
                .font(.system(size: 46))
                .foregroundStyle(.quaternary)
                .accessibilityHidden(true)
        }
    }

    // MARK: Modes

    private var modes: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionTitle("Spatial Audio")
                Spacer()
                if snapshot.status == .noHeadphones { Text("Not Available").font(.subheadline).foregroundStyle(.secondary) }
            }
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) { ForEach(SpatialMode.allCases, content: modeTile) }
            }
            .disabled(!isAvailable)
            .opacity(isAvailable ? 1 : 0.45)
            if let modeDetail {
                Text(modeDetail).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
        .animation(.snappy(duration: 0.25), value: snapshot.mode)
        .animation(.snappy(duration: 0.25), value: isAvailable)
    }

    private var modeDetail: String? {
        guard isAvailable, snapshot.mode == .headTracked else { return nil }
        if snapshot.headTrackingDenied { return "You hear Fixed. Allow head tracking under Privacy, Motion & Fitness." }
        if snapshot.headTrackingMissing { return "You hear Fixed. Head tracking needs AirPods or Beats that support it." }
        return nil
    }

    private func modeTile(_ mode: SpatialMode) -> some View {
        let isSelected = isAvailable && snapshot.mode == mode
        return Button { model.choose(mode) } label: {
            VStack(spacing: 6) {
                Image(systemName: mode.symbol)
                    .font(.title2)
                    // Head Tracked is Fixed seen from the side. The anchor keeps the shoulders level.
                    .rotation3DEffect(.degrees(mode == .headTracked ? -37 : 0), axis: (0, 1, 0), anchor: UnitPoint(x: 0.5, y: 0.92), perspective: 0.7)
                    .frame(height: 26)
                    .symbolEffect(.variableColor.iterative, isActive: isSelected && mode != .off && snapshot.status == .active && !reduceMotion)
                Text(mode.name).font(.caption.weight(.medium))
            }
            .foregroundStyle(isSelected ? .white : .primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .contentShape(.rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(isSelected ? .accentColor : nil).interactive(isAvailable), in: .rect(cornerRadius: 18))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: Apps

    private var playing: [AudioApp] { snapshot.apps.filter(\.isPlaying) }
    private var others: [AudioApp] { snapshot.apps.filter { !$0.isPlaying } }

    /// The switches stay usable without headphones. They count as soon as some are connected.
    @ViewBuilder private var apps: some View {
        if !playing.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle("Playing")
                rows(playing)
            }
        }
        if !others.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Button { showsOtherApps.toggle() } label: {
                    HStack {
                        SectionTitle("Other Apps")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .rotationEffect(.degrees(showsOtherApps ? 90 : 0))
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityValue(showsOtherApps ? "Expanded" : "Collapsed")
                if showsOtherApps { rows(others) }
            }
        }
    }

    private func rows(_ apps: [AudioApp]) -> some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(apps) { AppRow(app: $0, isHeardSpatial: snapshot.status == .active && snapshot.mode != .off, model: model) }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: min(CGFloat(apps.count) * 42 - 10, 200))
    }
}

private struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View { Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary) }
}

private struct AppRow: View {
    let app: AudioApp
    let isHeardSpatial: Bool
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
        case .spatial: app.isPlaying && !isHeardSpatial ? "Stereo" : "Spatial Audio"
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
