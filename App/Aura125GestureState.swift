// SPDX-License-Identifier: AGPL-3.0-only
// CarWithin 125 AURA add-on: input semantics only; no vehicle protocol changes.
import Foundation

struct Aura125GestureState {
    enum Direction: Equatable { case up, down }
    enum Action: Equatable { case select, home, exit }
    enum VolumeResult: Equatable { case originalVolume, enter, control }
    static let idleTimeout: TimeInterval = 30
    static let clickWindow: TimeInterval = 0.32
    private static let maximumGap: TimeInterval = 0.85
    private static let debounce: TimeInterval = 0.07

    private var sequence: [(Direction, TimeInterval)] = []
    private var idleDeadline: TimeInterval?
    private var lastMedia: TimeInterval?
    private var mediaCount = 0
    private var staysSelected = false
    private(set) var selecting = false
    var canTimeOut: Bool { idleDeadline != nil }

    mutating func begin(at time: TimeInterval, staysSelected: Bool = false) {
        clear()
        selecting = true
        self.staysSelected = staysSelected
        keepAlive(at: time)
    }

    mutating func clear() {
        sequence.removeAll()
        idleDeadline = nil
        selecting = false
        staysSelected = false
        lastMedia = nil
        mediaCount = 0
    }

    mutating func expire(at time: TimeInterval) -> Bool {
        guard let idleDeadline, time >= idleDeadline else { return false }
        clear()
        return true
    }

    private mutating func keepAlive(at time: TimeInterval) {
        if !staysSelected { idleDeadline = time + Self.idleTimeout }
    }

    mutating func volume(_ direction: Direction, at time: TimeInterval) -> VolumeResult {
        _ = expire(at: time)
        if selecting {
            keepAlive(at: time)
            return .control
        }
        if let (_, previous) = sequence.last,
           time < previous || time - previous > Self.maximumGap { sequence.removeAll() }
        sequence.append((direction, time))
        let target: [Direction] = [.up, .down, .up, .down]
        while !target.starts(with: sequence.map({ $0.0 })) { sequence.removeFirst() }
        if sequence.count == target.count {
            sequence.removeAll()
            return .enter
        }
        return .originalVolume
    }

    /// Returns true only for a new click; some media accessories emit both play and pause.
    mutating func mediaPress(at time: TimeInterval) -> Bool {
        guard !expire(at: time), selecting else { return false }
        if let lastMedia {
            guard time >= lastMedia + Self.debounce else { return false }
            if time >= lastMedia + Self.clickWindow { mediaCount = 0 }
        }
        lastMedia = time
        mediaCount = min(mediaCount + 1, 3)
        keepAlive(at: time)
        return true
    }

    mutating func commitMedia(at time: TimeInterval) -> Action? {
        guard !expire(at: time), selecting, let lastMedia,
              time >= lastMedia + Self.clickWindow else { return nil }
        let count = mediaCount
        self.lastMedia = nil
        mediaCount = 0
        switch count {
        case 1: return .select
        case 2: return .home
        case 3: return .exit
        default: return nil
        }
    }
}

/// A CarPlay session can automatically enter at most once; route changes,
/// transient restarts and later volume events do not clear this gate.
struct Aura125AutoEntry {
    private(set) var entered = false

    func canEnter(armed: Bool, routeReady: Bool, volume: Float) -> Bool {
        armed && routeReady && !entered && volume > 0.01 && volume < 0.99
    }

    mutating func markEntered() { entered = true }
    mutating func reset() { entered = false }
}
