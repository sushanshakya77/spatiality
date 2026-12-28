//
//  SpatialMenu.swift
//
//  The Off, Fixed and Head Tracked menu in Control Center. It rests on undocumented properties
//  of the headphones, seen on macOS 27.0.
//

import CoreAudio
import Foundation

enum SpatialMode: String, Codable, CaseIterable, Identifiable {
    case off, fixed, headTracked

    var id: Self { self }
    var name: String {
        switch self {
        case .off: "Off"
        case .fixed: "Fixed"
        case .headTracked: "Head Tracked"
        }
    }
    var symbol: String {
        switch self {
        case .off: "person.fill"
        case .fixed: "person.spatialaudio.fill"
        case .headTracked: "person.spatialaudio.3d.fill"
        }
    }
}

final class SpatialMenu {
    /// What macOS is told about this app. After Off it must be `stereo`: with `spatial` the menu
    /// never comes back from Off, and with `none` it disappears.
    enum Playback: UInt8 { case none = 0, stereo = 1, spatial = 4 }

    private static let announcement = AudioObjectPropertySelector(0x7370_7369) // 'spsi'
    private static let choice = AudioObjectPropertySelector(0x7370_6366) // 'spcf'
    private static let request = AudioObjectPropertySelector(0x7370_7373) // 'spss'

    let device: AudioObjectID
    private let bundleID: CFString
    private var listener: HALListener?
    private var reported = Playback.none
    /// Chosen while macOS knew no stream of this app, so it could not be stored yet.
    private var pending: SpatialMode?

    /// Nil if the device has no such menu.
    init?(device: AudioObjectID, on queue: DispatchQueue, onChoice: @escaping () -> Void) {
        let hasMenu = [Self.announcement, Self.choice].allSatisfy {
            var address = HAL.address($0)
            return AudioObjectHasProperty(device, &address)
        }
        guard hasMenu, let id = Bundle.main.bundleIdentifier else { return nil }
        self.device = device
        bundleID = id as CFString
        listener = HALListener(device, Self.choice, on: queue, onChoice)
    }

    /// macOS remembers the choice for each app. Without the bundle ID it answers with a default.
    var mode: SpatialMode? { pending ?? stored }

    private var stored: SpatialMode? {
        var address = HAL.address(Self.choice), id = bundleID, raw: [UInt32] = [0, 0]
        var size = UInt32(MemoryLayout<UInt32>.size * raw.count)
        let code = withUnsafePointer(to: &id) {
            AudioObjectGetPropertyData(device, &address, UInt32(MemoryLayout<CFString>.size), $0, &size, &raw)
        }
        return code == noErr ? Self.mode(raw[0], headTracked: raw[1]) : nil
    }

    func report(_ playback: Playback) {
        guard playback != reported else { return }
        var address = HAL.address(Self.announcement)
        let message = Self.message(pid: getpid(), playback)
        let code = AudioObjectSetPropertyData(device, &address, 0, nil, UInt32(message.count), message)
        log.notice("told Control Center: \(String(describing: playback), privacy: .public) (\(code))")
        guard code == noErr else { return }
        reported = playback
        if playback != .none, let pending { choose(pending) }
    }

    /// Same as a click in Control Center, which follows along.
    func choose(_ mode: SpatialMode) {
        guard reported != .none else { return pending = mode }
        pending = nil
        guard mode != stored else { return }
        var address = HAL.address(Self.request)
        let message = Self.request(pid: getpid(), mode)
        let code = AudioObjectSetPropertyData(device, &address, 0, nil, UInt32(message.count), message)
        log.notice("asked for \(mode.rawValue, privacy: .public) (\(code))")
    }

    static func mode(_ mode: UInt32, headTracked: UInt32) -> SpatialMode {
        guard mode == 1 || mode == 2 else { return .off }
        return headTracked == 1 ? .headTracked : .fixed
    }

    /// Process, format, then status, channels, content type and whether it can be spatial.
    static func message(pid: pid_t, _ playback: Playback) -> [UInt8] {
        [UInt32(pid), kAudioFormatLinearPCM].flatMap { withUnsafeBytes(of: $0.littleEndian, Array.init) } + [playback.rawValue, 2, 0, 1]
    }

    /// Process, then head tracking and spatial audio.
    static func request(pid: pid_t, _ mode: SpatialMode) -> [UInt8] {
        withUnsafeBytes(of: UInt32(pid).littleEndian, Array.init) + [mode == .headTracked ? 1 : 0, mode == .off ? 0 : 1, 0, 0]
    }
}
