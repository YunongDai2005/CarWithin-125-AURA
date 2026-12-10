// SPDX-License-Identifier: AGPL-3.0-only
// Copyright (c) 2026 CarWithin contributors

/// Local CarPlay must know the canvas before the first /info response. PXC has
/// already validated and even-aligned the media size; additionally enforce the
/// local receiver's canvas limits here, without clamping or changing the stream.
struct Aura125CanvasStartup {
    struct Size: Equatable {
        let width: Int
        let height: Int

        var isValid: Bool {
            (320...3840).contains(width) && (320...3840).contains(height)
                && width.isMultiple(of: 2) && height.isMultiple(of: 2)
                && width * height <= 3840 * 2160
        }

        var description: String { "\(width)×\(height)" }
    }

    enum Decision: Equatable {
        case matched(Size)
        case fallback(Size)
    }

    let fallback: Size
    private var decision: Decision?

    init(fallback: Size) {
        self.fallback = fallback
    }

    mutating func negotiate(_ size: Size) -> Decision? {
        guard decision == nil, size.isValid else { return nil }
        return finish(.matched(size))
    }

    mutating func timeOut() -> Decision? {
        guard decision == nil else { return nil }
        return finish(.fallback(fallback))
    }

    private mutating func finish(_ result: Decision) -> Decision {
        decision = result
        return result
    }
}
