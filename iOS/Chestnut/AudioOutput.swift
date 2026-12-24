import AVFoundation

final class AudioOutput {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var pcmScratch = [Int16](repeating: 0, count: 4096 * 2)
    var isMuted = false

    func start() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
        let node = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let frames = min(Int(frameCount), self.pcmScratch.count / 2)
            let got = Int(self.pcmScratch.withUnsafeMutableBufferPointer { buf in
                lt_ios_pull_pcm(buf.baseAddress, UInt32(frames * 2), nil)
            })
            let validFrames = max(0, min(got, frames))
            guard abl.count >= 2,
                  let left = abl[0].mData?.assumingMemoryBound(to: Float.self),
                  let right = abl[1].mData?.assumingMemoryBound(to: Float.self) else {
                return noErr
            }
            if self.isMuted || validFrames == 0 {
                memset(left, 0, Int(frameCount) * MemoryLayout<Float>.size)
                memset(right, 0, Int(frameCount) * MemoryLayout<Float>.size)
                return noErr
            }
            let scale: Float = 1.0 / 32768.0
            for i in 0..<validFrames {
                left[i] = Float(self.pcmScratch[i * 2]) * scale
                right[i] = Float(self.pcmScratch[i * 2 + 1]) * scale
            }
            if validFrames < Int(frameCount) {
                let rem = Int(frameCount) - validFrames
                memset(left.advanced(by: validFrames), 0, rem * MemoryLayout<Float>.size)
                memset(right.advanced(by: validFrames), 0, rem * MemoryLayout<Float>.size)
            }
            return noErr
        }
        sourceNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        try? engine.start()
    }

    func stop() {
        engine.stop()
    }
}
