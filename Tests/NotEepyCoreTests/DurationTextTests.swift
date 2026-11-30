import Foundation
import Testing
@testable import NotEepyCore

@Suite struct DurationTextTests {
    @Test(arguments: [
        ("01:30:00", 5400.0), ("0:00:45", 45), ("12:05", 725), ("45", 2700), (" 2:00:00 ", 7200), ("99:59:59", 359_999),
    ])
    func parsesAcceptedShapes(text: String, seconds: Double) {
        #expect(DurationText.parse(text) == seconds)
    }

    @Test(arguments: ["", "abc", "1:60:00", "0:00:60", "00:00:00", "1::00", "-1:00:00", "100:00:00", "1:2:3:4"])
    func rejectsInvalidText(text: String) {
        #expect(DurationText.parse(text) == nil)
    }

    @Test func formatsCountdown() {
        #expect(DurationText.countdown(309) == "5:09")
        #expect(DurationText.countdown(3909) == "1:05:09")
        #expect(DurationText.countdown(0.2) == "0:01")
        #expect(DurationText.countdown(-5) == "0:00")
    }

    @Test func clockRoundTripsThroughParse() {
        #expect(DurationText.clock(5400) == "01:30:00")
        #expect(DurationText.parse(DurationText.clock(3725)) == 3725)
    }
}

@Suite struct SettingsDecodingTests {
    @Test func missingFieldsFallBackToDefaults() throws {
        let settings = try JSONDecoder().decode(NotEepySettings.self, from: Data(#"{"showsCountdownInMenuBar": false}"#.utf8))
        #expect(settings.showsCountdownInMenuBar == false)
        #expect(settings.dingle == DingleSettings())
    }

    @Test func dingleIntervalIsClampedToMinimum() throws {
        let dingle = try JSONDecoder().decode(DingleSettings.self, from: Data(#"{"interval": 1}"#.utf8))
        #expect(dingle.interval == DingleSettings.minimumInterval)
    }
}
