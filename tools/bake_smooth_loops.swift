#!/usr/bin/env swift
import AVFoundation
import CoreImage
import CoreVideo
import Foundation

/// Offline loop baker for gofree RestVideos:
/// - Stationary/breathing/stretching clips -> Ping-Pong (0 -> 3s -> 0s) seamless closed loop
/// - Directional/walking/water clips -> 0.5s dissolve crossfade loop (frame[K-1] wraps seamlessly into frame[K])
/// - Audio track duration matched & soft-ramped at boundaries so unmuted playback never clicks or stalls.

let pingPongClips: Set<String> = [
    "chin-rest-step1",
    "chin-rest-step2",
    "chin-rest-step3",
    "under-desk-stretch-step1",
    "under-desk-stretch-step2",
    "under-desk-stretch-step3",
    "ambient-noise-step2",
    "ambient-noise-step3",
    "restroom-no-phone-step2",
    "stairwell-or-downstairs-step2",
    "nsdr-stage2",
    "nsdr-stage3"
]

let args = Array(CommandLine.arguments.dropFirst())
guard args.count == 2 else {
    fputs("Usage: swift tools/bake_smooth_loops.swift <raw_input_dir> <output_dir>\n", stderr)
    exit(2)
}

let inputDir = URL(fileURLWithPath: args[0], isDirectory: true)
let outputDir = URL(fileURLWithPath: args[1], isDirectory: true)
let ciContext = CIContext(options: [.useSoftwareRenderer: false])

func readAllFrames(from asset: AVAsset, width: Int, height: Int) throws -> [CVPixelBuffer] {
    guard let videoTrack = asset.tracks(withMediaType: .video).first else {
        throw NSError(domain: "LoopBaker", code: 1, userInfo: [NSLocalizedDescriptionKey: "No video track"])
    }
    let reader = try AVAssetReader(asset: asset)
    let outputSettings: [String: Any] = [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferWidthKey as String: width,
        kCVPixelBufferHeightKey as String: height
    ]
    let trackOutput = AVAssetReaderTrackOutput(track: videoTrack, outputSettings: outputSettings)
    trackOutput.alwaysCopiesSampleData = false
    reader.add(trackOutput)
    guard reader.startReading() else {
        throw reader.error ?? NSError(domain: "LoopBaker", code: 2, userInfo: nil)
    }

    var frames: [CVPixelBuffer] = []
    while let sample = trackOutput.copyNextSampleBuffer() {
        if let pb = CMSampleBufferGetImageBuffer(sample) {
            frames.append(pb)
        }
    }
    return frames
}

func blendFrames(_ fromPB: CVPixelBuffer, _ toPB: CVPixelBuffer, alpha: Double, pool: CVPixelBufferPool) -> CVPixelBuffer? {
    var outPB: CVPixelBuffer?
    guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &outPB) == kCVReturnSuccess, let dst = outPB else {
        return nil
    }
    let fromCI = CIImage(cvPixelBuffer: fromPB)
    let toCI = CIImage(cvPixelBuffer: toPB)
    guard let filter = CIFilter(name: "CIDissolveTransition") else { return nil }
    filter.setValue(fromCI, forKey: kCIInputImageKey)
    filter.setValue(toCI, forKey: kCIInputTargetImageKey)
    filter.setValue(alpha, forKey: kCIInputTimeKey)
    guard let outputCI = filter.outputImage else { return nil }
    ciContext.render(outputCI, to: dst)
    return dst
}

func copyFrame(_ srcPB: CVPixelBuffer, pool: CVPixelBufferPool) -> CVPixelBuffer? {
    var outPB: CVPixelBuffer?
    guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &outPB) == kCVReturnSuccess, let dst = outPB else {
        return nil
    }
    let ci = CIImage(cvPixelBuffer: srcPB)
    ciContext.render(ci, to: dst)
    return dst
}

func buildAudioAsset(from srcAsset: AVAsset, targetDuration: CMTime) -> (AVComposition, AVAudioMix)? {
    guard let srcAudio = srcAsset.tracks(withMediaType: .audio).first else { return nil }
    let comp = AVMutableComposition()
    guard let compAudio = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        return nil
    }
    let srcDur = srcAudio.timeRange.duration
    guard CMTimeGetSeconds(srcDur) > 0.2 else { return nil }

    var cursor = CMTime.zero
    while CMTimeCompare(cursor, targetDuration) < 0 {
        let remain = CMTimeSubtract(targetDuration, cursor)
        let chunk = CMTimeMinimum(srcDur, remain)
        try? compAudio.insertTimeRange(CMTimeRange(start: .zero, duration: chunk), of: srcAudio, at: cursor)
        cursor = CMTimeAdd(cursor, chunk)
    }

    let params = AVMutableAudioMixInputParameters(track: compAudio)
    let fade = CMTime(seconds: 0.18, preferredTimescale: 600)
    params.setVolumeRamp(fromStartVolume: 0.0, toEndVolume: 1.0, timeRange: CMTimeRange(start: .zero, duration: fade))
    params.setVolumeRamp(
        fromStartVolume: 1.0,
        toEndVolume: 0.0,
        timeRange: CMTimeRange(start: CMTimeSubtract(targetDuration, fade), duration: fade)
    )
    let mix = AVMutableAudioMix()
    mix.inputParameters = [params]
    return (comp, mix)
}

func processClip(inputURL: URL, outputURL: URL) throws {
    let clipName = inputURL.deletingPathExtension().lastPathComponent
    let isPingPong = pingPongClips.contains(clipName)

    let asset = AVURLAsset(url: inputURL)
    guard let vTrack = asset.tracks(withMediaType: .video).first else { return }
    let size = vTrack.naturalSize.applying(vTrack.preferredTransform)
    let width = max(2, Int(abs(size.width)))
    let height = max(2, Int(abs(size.height)))
    let fps: Int32 = 24

    let srcFrames = try readAllFrames(from: asset, width: width, height: height)
    guard srcFrames.count >= 30 else {
        throw NSError(domain: "LoopBaker", code: 3, userInfo: [NSLocalizedDescriptionKey: "Too few frames: \(srcFrames.count)"])
    }

    let tempURL = outputURL.deletingLastPathComponent().appendingPathComponent(".tmp_\(clipName).mp4")
    try? FileManager.default.removeItem(at: tempURL)

    let writer = try AVAssetWriter(outputURL: tempURL, fileType: .mp4)
    let videoSettings: [String: Any] = [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: width,
        AVVideoHeightKey: height,
        AVVideoCompressionPropertiesKey: [
            AVVideoAverageBitRateKey: 1_650_000,
            AVVideoMaxKeyFrameIntervalKey: 24,
            AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
        ]
    ]
    let vInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
    vInput.expectsMediaDataInRealTime = false
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
        assetWriterInput: vInput,
        sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ]
    )
    writer.add(vInput)

    let n = srcFrames.count
    let overlap = 12 // 0.5s @ 24fps
    let outFrameCount = isPingPong ? (2 * n - 2) : (n - overlap)
    let targetDuration = CMTime(value: Int64(outFrameCount), timescale: fps)

    // Optional matched-duration audio reader/writer
    var audioReader: AVAssetReader?
    var audioReaderOutput: AVAssetReaderAudioMixOutput?
    var aInput: AVAssetWriterInput?
    if let (audioComp, audioMix) = buildAudioAsset(from: asset, targetDuration: targetDuration),
       let compTrack = audioComp.tracks(withMediaType: .audio).first {
        let ar = try AVAssetReader(asset: audioComp)
        let pcmSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false
        ]
        let aro = AVAssetReaderAudioMixOutput(audioTracks: [compTrack], audioSettings: pcmSettings)
        aro.audioMix = audioMix
        ar.add(aro)

        let aacSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 2,
            AVEncoderBitRateKey: 96_000
        ]
        let ai = AVAssetWriterInput(mediaType: .audio, outputSettings: aacSettings)
        ai.expectsMediaDataInRealTime = false
        if writer.canAdd(ai) {
            writer.add(ai)
            audioReader = ar
            audioReaderOutput = aro
            aInput = ai
        }
    }

    guard writer.startWriting() else {
        throw writer.error ?? NSError(domain: "LoopBaker", code: 4, userInfo: nil)
    }
    writer.startSession(atSourceTime: .zero)
    _ = audioReader?.startReading()

    guard let pool = adaptor.pixelBufferPool else {
        throw NSError(domain: "LoopBaker", code: 5, userInfo: [NSLocalizedDescriptionKey: "Missing pixelBufferPool"])
    }

    // Interleave video and audio writing so AVAssetWriter never deadlocks on internal buffers
    var audioDone = (aInput == nil || audioReaderOutput == nil)
    func pumpAudioIfPossible() {
        guard !audioDone, let aInput, let audioReaderOutput else { return }
        while aInput.isReadyForMoreMediaData {
            if let sample = audioReaderOutput.copyNextSampleBuffer() {
                aInput.append(sample)
            } else {
                aInput.markAsFinished()
                audioDone = true
                break
            }
        }
    }

    for outIdx in 0..<outFrameCount {
        try autoreleasepool {
            while !vInput.isReadyForMoreMediaData {
                pumpAudioIfPossible()
                Thread.sleep(forTimeInterval: 0.002)
            }
            let pts = CMTime(value: Int64(outIdx), timescale: fps)
            let pb: CVPixelBuffer?
            if isPingPong {
                let srcIdx = (outIdx < n) ? outIdx : (2 * n - 2 - outIdx)
                pb = copyFrame(srcFrames[srcIdx], pool: pool)
            } else {
                // Output starts at srcFrames[overlap] so end wraps smoothly into srcFrames[overlap]
                let bodyCount = n - 2 * overlap
                if outIdx < bodyCount {
                    pb = copyFrame(srcFrames[overlap + outIdx], pool: pool)
                } else {
                    let j = outIdx - bodyCount // 0 ..< overlap
                    let alpha = Double(j + 1) / Double(overlap + 1)
                    pb = blendFrames(srcFrames[n - overlap + j], srcFrames[j], alpha: alpha, pool: pool)
                }
            }
            guard let validPB = pb, adaptor.append(validPB, withPresentationTime: pts) else {
                throw writer.error ?? NSError(domain: "LoopBaker", code: 6, userInfo: nil)
            }
            pumpAudioIfPossible()
        }
    }
    vInput.markAsFinished()

    while !audioDone {
        pumpAudioIfPossible()
        if !audioDone {
            Thread.sleep(forTimeInterval: 0.002)
        }
    }

    let sema = DispatchSemaphore(value: 0)
    writer.finishWriting { sema.signal() }
    sema.wait()

    if writer.status != .completed {
        throw writer.error ?? NSError(domain: "LoopBaker", code: 7, userInfo: nil)
    }

    try? FileManager.default.removeItem(at: outputURL)
    try FileManager.default.moveItem(at: tempURL, to: outputURL)
    let modeLabel = isPingPong ? "ping-pong" : "crossfade"
    print(String(format: "✓ %-28s [%-9s] -> %.2fs (%d frames)", (clipName as NSString).utf8String!, (modeLabel as NSString).utf8String!, Double(outFrameCount) / Double(fps), outFrameCount))
}

let files = try FileManager.default.contentsOfDirectory(at: inputDir, includingPropertiesForKeys: nil)
    .filter { $0.pathExtension.lowercased() == "mp4" }
    .sorted { $0.lastPathComponent < $1.lastPathComponent }

print("Baking \(files.count) smooth loop clips...")
for f in files {
    let out = outputDir.appendingPathComponent(f.lastPathComponent)
    try processClip(inputURL: f, outputURL: out)
}
print("All \(files.count) clips baked successfully.")
