//
//  Settings.swift
//
//  Changed for Spatiality by sushanshakya77, 2026. See NOTICE.
//

import Foundation

struct Settings: Codable, Equatable {
    var isOn = true
    /// Used while Control Center does not offer the modes.
    var mode = SpatialMode.headTracked
    /// Apps the listener decided about: true for spatial, false for left alone.
    var apps: [String: Bool] = [:]

    private static let key = "settings"

    static func load(from defaults: UserDefaults = .standard) -> Settings {
        guard let data = defaults.data(forKey: key), let s = try? JSONDecoder().decode(Settings.self, from: data) else { return Settings() }
        return s
    }

    func save(to defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }
}
