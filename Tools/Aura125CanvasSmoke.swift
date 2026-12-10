// SPDX-License-Identifier: AGPL-3.0-only

@main
struct Aura125CanvasSmoke {
    static func main() {
        typealias Size = Aura125CanvasStartup.Size
        let preset = Size(width: 1024, height: 516)
        let reported = Size(width: 1280, height: 640)

        var same = Aura125CanvasStartup(fallback: preset)
        precondition(same.negotiate(preset) == .matched(preset))
        precondition(same.timeOut() == nil, "successful negotiation must cancel the fallback logically")

        var larger = Aura125CanvasStartup(fallback: preset)
        precondition(larger.negotiate(reported) == .matched(reported), "render at the negotiated size, not the preset")
        precondition(larger.negotiate(preset) == nil, "a later report must not start a second session")

        var smaller = Aura125CanvasStartup(fallback: preset)
        let compact = Size(width: 800, height: 400)
        precondition(smaller.negotiate(compact) == .matched(compact), "follow smaller and larger sizes equally")

        var invalid = Aura125CanvasStartup(fallback: preset)
        for size in [Size(width: 1024, height: 515), .init(width: 0, height: 516), .init(width: -2, height: 800),
                     .init(width: 3840, height: 3840), .init(width: Int.max, height: Int.max)] {
            precondition(invalid.negotiate(size) == nil, "bad reports do not consume the one-shot decision")
        }
        precondition(invalid.negotiate(reported) == .matched(reported))

        var noReport = Aura125CanvasStartup(fallback: preset)
        precondition(noReport.timeOut() == .fallback(preset))
        precondition(noReport.negotiate(reported) == nil, "late reports must not disrupt a running CarPlay session")
        precondition(noReport.timeOut() == nil)
        var newStart = Aura125CanvasStartup(fallback: preset)
        precondition(newStart.negotiate(reported) == .matched(reported), "each start negotiates anew")
        print("PASS: Aura 125 canvas — unchanged, larger, smaller, invalid, late, timeout, fresh start")
    }
}
