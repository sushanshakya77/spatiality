import AppKit
import SwiftUI
import Testing

@testable import Spatiality

/// Draws the real panel offscreen. Set PANEL_IMAGES to a folder to look at it.
@MainActor @Suite struct PanelTests {
    private static let apps = [
        AudioApp(id: "com.spotify.client", name: "Spotify", path: "/Applications/Spotify.app", isPlaying: true),
        AudioApp(id: "com.apple.Music", name: "Music", path: "/System/Applications/Music.app", treatment: .leftAlone(.dolbyAtmos)),
        AudioApp(id: "com.apple.Safari", name: "Safari", path: "/Applications/Safari.app", treatment: .leftAlone(.alreadySpatial)),
    ]

    private func panel(_ snapshot: Snapshot, as name: String) throws -> NSView {
        _ = NSApplication.shared
        let view = NSHostingView(rootView: ContentView(model: AppModel(showing: snapshot)).background(Color(nsColor: .windowBackgroundColor)))
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -5000, y: -5000), size: view.fittingSize),
                              styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = view
        view.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        if let folder = ProcessInfo.processInfo.environment["PANEL_IMAGES"] {
            let image = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: image)
            try image.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: "\(folder)/\(name).png"))
        }
        return view
    }

    @Test func headphonesWithoutHeadTrackingGetAnExplanation() throws {
        let plain = Snapshot(status: .active, outputName: "Galaxy Buds", mode: .headTracked, apps: Self.apps)
        var explained = plain
        explained.headTrackingMissing = true
        #expect(try panel(explained, as: "no-head-tracking").fittingSize.height > panel(plain, as: "head-tracked").fittingSize.height)
    }

    @Test func everyStateDraws() throws {
        let states: [(String, Status, SpatialMode)] = [
            ("fixed", .active, .fixed), ("off", .active, .off), ("unavailable", .noHeadphones, .headTracked),
            ("permission", .needsPermission, .fixed), ("switched-off", .off, .fixed),
        ]
        for (name, status, mode) in states {
            let view = try panel(Snapshot(status: status, outputName: "AirPods Pro", mode: mode, apps: Self.apps), as: name)
            #expect(view.fittingSize.width == 332, "\(name)")
            #expect(view.fittingSize.height > 200, "\(name)")
        }
    }
}
