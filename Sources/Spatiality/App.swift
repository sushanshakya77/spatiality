//
//  App.swift
//
//  Changed for Spatiality by sushanshakya77, 2026. See NOTICE.
//

import ServiceManagement
import SwiftUI

@main
struct SpatialityApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            ContentView(model: delegate.model)
        } label: {
            MenuBarIcon(model: delegate.model)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()

    func applicationDidFinishLaunching(_ notification: Notification) { model.start() }
    func applicationWillTerminate(_ notification: Notification) { model.pipeline.shutDown() }
}

/// The two dots of the logo only show while something plays as spatial audio.
private struct MenuBarIcon: View {
    @ObservedObject var model: AppModel

    private static let active = image("MenuBarActive")
    private static let idle = image("MenuBarIdle")
    private static let unavailable = dimmed(idle)

    var body: some View { icon.accessibilityLabel("Spatiality") }

    private var icon: Image {
        switch model.snapshot.status {
        case .needsPermission, .failed: Image(systemName: "exclamationmark.circle")
        case .off, .noHeadphones: Image(nsImage: Self.unavailable)
        case .active where model.snapshot.mode != .off: Image(nsImage: Self.active)
        default: Image(nsImage: Self.idle)
        }
    }

    private static func image(_ name: String) -> NSImage {
        let image = Bundle.main.image(forResource: name) ?? NSImage()
        image.isTemplate = true
        return image
    }

    /// The menu bar ignores a view's opacity, so it has to be in the image.
    private static func dimmed(_ image: NSImage) -> NSImage {
        let dimmed = NSImage(size: image.size, flipped: false) {
            image.draw(in: $0, from: .zero, operation: .sourceOver, fraction: 0.45)
            return true
        }
        dimmed.isTemplate = true
        return dimmed
    }
}

final class AppModel: ObservableObject {
    @Published private(set) var snapshot = Snapshot()
    @Published private(set) var loginItemError: String?
    @Published var settings: Settings {
        didSet {
            guard settings != oldValue else { return }
            pipeline.apply(settings)
            if let defaults { settings.save(to: defaults) }
        }
    }

    let pipeline = Pipeline()
    private let defaults: UserDefaults?

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults
        settings = defaults.map { Settings.load(from: $0) } ?? Settings()
        pipeline.onChange = { [weak self] in self?.snapshot = $0 }
    }

    /// A fixed state for tests and screenshots. Saves nothing.
    convenience init(showing snapshot: Snapshot) {
        self.init(defaults: nil)
        self.snapshot = snapshot
    }

    func choose(_ mode: SpatialMode) {
        if snapshot.hasMenu { pipeline.choose(mode) } else { settings.mode = mode }
    }

    func start() { pipeline.start(settings) }

    var opensAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
                loginItemError = nil
            } catch { loginItemError = error.localizedDescription }
            objectWillChange.send()
        }
    }

    func openPrivacySettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AudioCapture")!)
    }

    func setSpatial(_ on: Bool, for app: AudioApp) {
        let standard = Treatment.decide(bundleID: app.id, choice: nil, usesMicrophone: false, playsElsewhere: false).isSpatial
        // Going back to the standard rule removes the choice. An app that is only paused for its
        // microphone needs an explicit yes.
        settings.apps[app.id] = on == standard && app.treatment != .leftAlone(.microphone) ? nil : on
    }
}
