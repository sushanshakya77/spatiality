import Testing

@testable import Spatiality

@Suite struct SpatialMenuTests {
    /// The bytes macOS 27.0 accepts from an app that plays spatial audio.
    @Test func theAnnouncementMatchesTheObservedBytes() {
        #expect(SpatialMenu.message(pid: 28129, .spatial) == [225, 109, 0, 0, 109, 99, 112, 108, 4, 2, 0, 1])
    }

    /// Process, head tracking, spatial audio and two zeros.
    @Test(arguments: [(SpatialMode.fixed, [0, 1]), (.headTracked, [1, 1]), (.off, [0, 0])])
    func aRequestNamesTheMode(mode: SpatialMode, expected: [UInt8]) {
        #expect(SpatialMenu.request(pid: 28129, mode) == [225, 109, 0, 0] + expected + [0, 0])
    }

    @Test(arguments: [
        (1, 0, SpatialMode.fixed), (1, 1, .headTracked), (2, 0, .fixed), (2, 1, .headTracked),
        (3, 0, .off), (3, 1, .off), (0, 0, .off), (0, 1, .off),
    ])
    func readsTheChoice(mode: UInt32, headTracked: UInt32, expected: SpatialMode) {
        #expect(SpatialMenu.mode(mode, headTracked: headTracked) == expected)
    }
}
