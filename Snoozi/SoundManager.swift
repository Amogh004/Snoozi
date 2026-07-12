import AVFoundation

/// Synthesizes the tap sound directly in code — no bundled audio file needed,
/// so there's no file-format/codec failure mode at all. Produces a short,
/// soft "boing" — a downward frequency sweep with a smooth in/out envelope.
final class SoundManager {
    static let shared = SoundManager()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var tapBuffer: AVAudioPCMBuffer?
    private let sampleRate: Double = 44100

    private var isSetUp = false

    private init() {
        tapBuffer = makeTapBuffer()
        // Engine is NOT started here — kept idle until the first tap so the
        // audio hardware isn't kept "hot" for the whole session (this is
        // what was tripping the simulator's HAL overload warning).
    }

    private func setupEngineIfNeeded() {
        guard !isSetUp else { return }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return }
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.5
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            isSetUp = true
        } catch {
            print("Snoozi: audio engine failed to start — \(error)")
        }
    }

    private func makeTapBuffer() -> AVAudioPCMBuffer? {
        let duration = 0.22
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channel = buffer.floatChannelData?[0] else { return nil }

        let startFreq = 560.0
        let endFreq = 300.0

        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let progress = t / duration
            let freq = startFreq + (endFreq - startFreq) * progress
            let envelope = sin(.pi * progress) // fades in then out smoothly
            let sample = sin(2.0 * .pi * freq * t) * envelope * 0.3
            channel[frame] = Float(sample)
        }
        return buffer
    }

    func playTapSound() {
        setupEngineIfNeeded()
        guard let buffer = tapBuffer else { return }
        if !engine.isRunning {
            try? engine.start()
        }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }
}
