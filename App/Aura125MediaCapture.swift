// SPDX-License-Identifier: AGPL-3.0-only
import AVFoundation
import Foundation
import MediaPlayer

/// An optional local accessibility-style mapping of the iOS media command; does not receive
/// dashboard packets. Never modifies the vehicle or any CarPlay authentication state.
@MainActor
final class Aura125MediaCapture {
    var onPress: (() -> Void)?
    var onInterrupted: (() -> Void)?

    private var player: AVAudioPlayer?
    private var targets: [(command: MPRemoteCommand, token: Any, wasEnabled: Bool)] = []
    private var observer: NSObjectProtocol?
    private var previousCategory: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?
    private var previousNowPlaying: [String: Any]?
    private var generation = UUID()
    private static let nowPlayingTitle = "125 AURA 手把选择"

    /// Do not interrupt a call or Siri, and don't change an input-bearing audio mode.
    func start() -> Bool {
        guard player == nil else { return true }
        let session = AVAudioSession.sharedInstance()
        let safeCategories: [AVAudioSession.Category] = [.ambient, .soloAmbient, .playback]
        guard session.mode == .default, safeCategories.contains(session.category) else { return false }
        do {
            let sound = try AVAudioPlayer(data: Self.silence)
            previousCategory = (session.category, session.mode, session.categoryOptions)
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            sound.numberOfLoops = -1
            sound.volume = 0
            guard sound.play() else { stop(); return false }
            player = sound
        } catch {
            stop()
            return false
        }

        let center = MPRemoteCommandCenter.shared()
        let currentGeneration = generation
        for command in [center.playCommand, center.pauseCommand, center.togglePlayPauseCommand] {
            let wasEnabled = command.isEnabled
            let token = command.addTarget { [weak self] _ in
                DispatchQueue.main.async {
                    guard let self, self.generation == currentGeneration, self.player?.isPlaying == true else { return }
                    self.onPress?()
                }
                return .success
            }
            command.isEnabled = true
            targets.append((command, token, wasEnabled))
        }
        let nowPlaying = MPNowPlayingInfoCenter.default()
        previousNowPlaying = nowPlaying.nowPlayingInfo
        nowPlaying.nowPlayingInfo = [
            MPMediaItemPropertyTitle: Self.nowPlayingTitle,
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: 1.0,
        ]
        observer = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: session, queue: .main
        ) { [weak self] note in
            guard note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue else { return }
            DispatchQueue.main.async { self?.onInterrupted?() }
        }
        return true
    }

    func stop() {
        generation = UUID()
        for target in targets {
            target.command.removeTarget(target.token)
            target.command.isEnabled = target.wasEnabled
        }
        targets.removeAll()
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        player?.stop()
        player = nil

        let nowPlaying = MPNowPlayingInfoCenter.default()
        if let title = nowPlaying.nowPlayingInfo?[MPMediaItemPropertyTitle] as? String,
           title == Self.nowPlayingTitle {
            nowPlaying.nowPlayingInfo = previousNowPlaying
        }
        previousNowPlaying = nil

        let session = AVAudioSession.sharedInstance()
        if let (category, mode, options) = previousCategory,
           session.category == .playback, session.mode == .default, session.categoryOptions.isEmpty {
            try? session.setCategory(category, mode: mode, options: options)
            // Projection's keep-alive and CarPlay audio may share this session; do not deactivate it.
        }
        previousCategory = nil
    }

    private static let silence: Data = {
        let rate: UInt32 = 8_000
        let size = rate * 2
        var wav = Data()
        func ascii(_ text: String) { wav.append(contentsOf: text.utf8) }
        func le<T: FixedWidthInteger>(_ value: T) {
            var bytes = value.littleEndian
            withUnsafeBytes(of: &bytes) { wav.append(contentsOf: $0) }
        }
        ascii("RIFF"); le(size + 36); ascii("WAVEfmt "); le(UInt32(16))
        le(UInt16(1)); le(UInt16(1)); le(rate); le(rate * 2); le(UInt16(2)); le(UInt16(16))
        ascii("data"); le(size); wav.append(Data(count: Int(size)))
        return wav
    }()
}
