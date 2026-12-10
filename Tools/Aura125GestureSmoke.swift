// SPDX-License-Identifier: AGPL-3.0-only
import Foundation

@main
struct Aura125GestureSmoke {
    static func main() {
        var s = Aura125GestureState()
        precondition(s.volume(.down, at: 0) == .originalVolume)
        precondition(s.volume(.up, at: 0.1) == .originalVolume)
        precondition(s.volume(.up, at: 0.2) == .originalVolume)
        precondition(s.volume(.down, at: 0.4) == .originalVolume)
        precondition(s.volume(.up, at: 0.6) == .originalVolume)
        precondition(s.volume(.down, at: 0.8) == .enter && !s.selecting)

        s.begin(at: 1)
        precondition(s.volume(.up, at: 1.2) == .control)
        precondition(s.mediaPress(at: 2))
        precondition(!s.mediaPress(at: 2.03), "duplicate media event")
        precondition(s.commitMedia(at: 2.2) == nil)
        precondition(s.commitMedia(at: 2.34) == .select)
        precondition(s.commitMedia(at: 2.6) == nil, "don't emit a duplicate")
        precondition(s.mediaPress(at: 3))
        precondition(s.mediaPress(at: 3.2))
        precondition(s.commitMedia(at: 3.55) == .home)
        precondition(s.mediaPress(at: 4))
        precondition(s.mediaPress(at: 4.12))
        precondition(s.mediaPress(at: 4.24))
        precondition(s.commitMedia(at: 4.58) == .exit)
        s.clear()
        precondition(!s.selecting && !s.mediaPress(at: 5))

        precondition(s.volume(.up, at: 6) == .originalVolume)
        precondition(s.volume(.down, at: 7) == .originalVolume, "a long gap resets the gesture")
        precondition(s.volume(.up, at: 7.1) == .originalVolume)
        precondition(s.volume(.down, at: 7.2) == .originalVolume)
        s.begin(at: 10)
        precondition(!s.expire(at: 39.9))
        precondition(s.volume(.down, at: 39.99) == .control)
        precondition(!s.expire(at: 40))
        precondition(s.expire(at: 70))
        precondition(s.volume(.down, at: 71) == .originalVolume)
        s.begin(at: 72)
        precondition(s.mediaPress(at: 73))
        s.clear()
        precondition(s.commitMedia(at: 74) == nil, "stop/disconnect discards pending SET")
        print("PASS: Aura 125 input reducer — gesture, volume passthrough, media debounce, SET actions, timeout and disconnect")
    }
}
