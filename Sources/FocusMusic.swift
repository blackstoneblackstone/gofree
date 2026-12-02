import AppKit
import AVFoundation
import Foundation
import Observation
import UniformTypeIdentifiers

/// 播放循环模式
enum MusicLoopMode: String, CaseIterable, Identifiable {
    case list
    case single
    case shuffle

    var id: String { rawValue }

    var label: String {
        switch self {
        case .list: return "列表循环"
        case .single: return "单曲循环"
        case .shuffle: return "随机播放"
        }
    }

    var icon: String {
        switch self {
        case .list: return "repeat"
        case .single: return "repeat.1"
        case .shuffle: return "shuffle"
        }
    }

    var next: MusicLoopMode {
        switch self {
        case .list: return .single
        case .single: return .shuffle
        case .shuffle: return .list
        }
    }
}

/// 单首工作专注音乐条目
struct FocusTrack: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var artist: String
    var duration: TimeInterval
    var fileName: String
    var sourceURL: String?
    var addedAt: Date

    var formattedDuration: String {
        Self.formatTime(duration)
    }

    static func formatTime(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded()))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}

/// 工作专注音乐管理器：支持 YouTube 链接一键下载（yt-dlp + ffmpeg）、本地音频导入与后台播放
@MainActor
@Observable
final class FocusMusicManager {

    static let shared = FocusMusicManager()

    private(set) var tracks: [FocusTrack] = []
    private(set) var currentTrackID: String?
    private(set) var isPlaying: Bool = false
    private(set) var currentTime: TimeInterval = 0
    private(set) var duration: TimeInterval = 0

    var volume: Double {
        didSet {
            let clamped = min(1, max(0, volume))
            if clamped != volume { volume = clamped }
            player?.volume = Float(clamped)
            AppSettings.shared.musicVolume = clamped
        }
    }

    var loopMode: MusicLoopMode {
        didSet {
            AppSettings.shared.musicLoopMode = loopMode
        }
    }

    // 下载状态
    private(set) var isDownloading: Bool = false
    private(set) var downloadProgress: Double?
    private(set) var downloadStatus: String?
    private(set) var downloadError: String?

    private var player: AVAudioPlayer?
    private var delegateProxy: AudioDelegateProxy?
    private var progressTimer: Timer?
    private var activeProcess: Process?

    private static let supportedExtensions: Set<String> = ["m4a", "mp3", "aac", "wav", "flac", "aiff", "caf"]

    var currentTrack: FocusTrack? {
        if let id = currentTrackID, let found = tracks.first(where: { $0.id == id }) {
            return found
        }
        return tracks.first
    }

    var musicDirectory: URL {
        AppPaths.directory("Music")
    }

    private var indexFileURL: URL {
        musicDirectory.appendingPathComponent("tracks.json")
    }

    private init() {
        volume = AppSettings.shared.musicVolume
        loopMode = AppSettings.shared.musicLoopMode
        reloadLibrary()
    }

    // MARK: - 曲库扫描与持久化

    func reloadLibrary() {
        var loaded: [FocusTrack] = []
        if let data = try? Data(contentsOf: indexFileURL),
           let decoded = try? JSONDecoder().decode([FocusTrack].self, from: data) {
            loaded = decoded
        }

        let fm = FileManager.default
        let dir = musicDirectory
        let files = (try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.creationDateKey], options: [.skipsHiddenFiles])) ?? []

        // 过滤掉已不存在的文件
        let existingNames = Set(files.map { $0.lastPathComponent })
        loaded.removeAll { !existingNames.contains($0.fileName) }

        // 自动发现新下载/放入的音频文件（含 yt-dlp 写出的 .info.json 元数据）
        let knownNames = Set(loaded.map { $0.fileName })
        for fileURL in files {
            let ext = fileURL.pathExtension.lowercased()
            guard Self.supportedExtensions.contains(ext) else { continue }
            let name = fileURL.lastPathComponent
            if knownNames.contains(name) { continue }

            let stem = fileURL.deletingPathExtension().lastPathComponent
            let infoURL = dir.appendingPathComponent("\(stem).info.json")

            var title = stem
            var artist = "本地音频"
            var dur: TimeInterval = 0
            var sourceURL: String? = nil

            if let infoData = try? Data(contentsOf: infoURL),
               let obj = try? JSONSerialization.jsonObject(with: infoData) as? [String: Any] {
                if let t = obj["title"] as? String, !t.isEmpty { title = t }
                if let u = obj["uploader"] as? String, !u.isEmpty {
                    artist = u
                } else if let c = obj["channel"] as? String, !c.isEmpty {
                    artist = c
                }
                if let d = obj["duration"] as? Double { dur = d }
                if let w = obj["webpage_url"] as? String { sourceURL = w }
            }

            if dur <= 0, let probe = try? AVAudioPlayer(contentsOf: fileURL) {
                dur = probe.duration
            }

            let created = (try? fileURL.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
            let track = FocusTrack(
                id: stem,
                title: title,
                artist: artist,
                duration: dur,
                fileName: name,
                sourceURL: sourceURL,
                addedAt: created
            )
            loaded.insert(track, at: 0)
        }

        tracks = loaded
        if currentTrackID == nil || !tracks.contains(where: { $0.id == currentTrackID }) {
            currentTrackID = tracks.first?.id
            duration = currentTrack?.duration ?? 0
            currentTime = 0
        }
        saveIndex()
    }

    private func saveIndex() {
        if let data = try? JSONEncoder().encode(tracks) {
            try? data.write(to: indexFileURL, options: .atomic)
        }
    }

    // MARK: - 播放控制

    func play(_ track: FocusTrack) {
        let url = musicDirectory.appendingPathComponent(track.fileName)
        guard FileManager.default.fileExists(atPath: url.path) else {
            reloadLibrary()
            return
        }

        do {
            player?.stop()
            let audioPlayer = try AVAudioPlayer(contentsOf: url)
            let proxy = AudioDelegateProxy { [weak self] in
                Task { @MainActor in
                    self?.handleTrackFinished()
                }
            }
            audioPlayer.delegate = proxy
            audioPlayer.volume = Float(volume)
            audioPlayer.prepareToPlay()
            audioPlayer.play()

            self.player = audioPlayer
            self.delegateProxy = proxy
            self.currentTrackID = track.id
            self.duration = audioPlayer.duration
            self.currentTime = 0
            self.isPlaying = true
            startProgressTimer()
        } catch {
            downloadError = "无法播放该音频：\(error.localizedDescription)"
            isPlaying = false
        }
    }

    func togglePlayPause() {
        if let player {
            if player.isPlaying {
                player.pause()
                isPlaying = false
                stopProgressTimer()
            } else {
                player.play()
                isPlaying = true
                startProgressTimer()
            }
            return
        }
        if let track = currentTrack {
            play(track)
        }
    }

    func seek(to seconds: TimeInterval) {
        let clamped = min(max(0, seconds), max(0, duration))
        currentTime = clamped
        player?.currentTime = clamped
    }

    func nextTrack() {
        guard !tracks.isEmpty else { return }
        if loopMode == .shuffle, tracks.count > 1 {
            let candidates = tracks.filter { $0.id != currentTrackID }
            if let picked = candidates.randomElement() {
                play(picked)
            }
            return
        }
        if let idx = tracks.firstIndex(where: { $0.id == currentTrackID }) {
            let nextIdx = (idx + 1) % tracks.count
            play(tracks[nextIdx])
        } else if let first = tracks.first {
            play(first)
        }
    }

    func previousTrack() {
        guard !tracks.isEmpty else { return }
        if currentTime > 5, player != nil {
            seek(to: 0)
            return
        }
        if let idx = tracks.firstIndex(where: { $0.id == currentTrackID }) {
            let prevIdx = (idx - 1 + tracks.count) % tracks.count
            play(tracks[prevIdx])
        } else if let first = tracks.first {
            play(first)
        }
    }

    func cycleLoopMode() {
        loopMode = loopMode.next
    }

    func deleteTrack(_ track: FocusTrack) {
        if currentTrackID == track.id {
            player?.stop()
            player = nil
            isPlaying = false
            stopProgressTimer()
            currentTime = 0
            duration = 0
        }
        let fm = FileManager.default
        let audioURL = musicDirectory.appendingPathComponent(track.fileName)
        let stem = audioURL.deletingPathExtension().lastPathComponent
        let infoURL = musicDirectory.appendingPathComponent("\(stem).info.json")
        try? fm.removeItem(at: audioURL)
        try? fm.removeItem(at: infoURL)
        tracks.removeAll { $0.id == track.id }
        if currentTrackID == track.id {
            currentTrackID = tracks.first?.id
            duration = currentTrack?.duration ?? 0
        }
        saveIndex()
    }

    private func handleTrackFinished() {
        guard !tracks.isEmpty else {
            isPlaying = false
            stopProgressTimer()
            return
        }
        switch loopMode {
        case .single:
            if let track = currentTrack {
                play(track)
            }
        case .list, .shuffle:
            nextTrack()
        }
    }

    private func startProgressTimer() {
        progressTimer?.invalidate()
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let player = self.player else { return }
                self.currentTime = player.currentTime
                self.duration = player.duration
                if !player.isPlaying, self.isPlaying {
                    self.isPlaying = false
                }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        progressTimer = timer
    }

    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }

    // MARK: - 本地音频导入与目录打开

    func importLocalFiles() {
        let panel = NSOpenPanel()
        panel.title = "选择工作专注音频"
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio]

        if panel.runModal() == .OK {
            let fm = FileManager.default
            for srcURL in panel.urls {
                let destName = srcURL.lastPathComponent
                let destURL = musicDirectory.appendingPathComponent(destName)
                if !fm.fileExists(atPath: destURL.path) {
                    try? fm.copyItem(at: srcURL, to: destURL)
                }
            }
            reloadLibrary()
        }
    }

    func openMusicFolder() {
        NSWorkspace.shared.open(musicDirectory)
    }

    // MARK: - YouTube 音频下载（yt-dlp + ffmpeg）

    func downloadFromYouTube(_ rawURL: String) {
        let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard !isDownloading else { return }

        guard let ytdlpPath = Self.findExecutable("yt-dlp") else {
            downloadError = "未找到 yt-dlp，请先在终端安装：brew install yt-dlp ffmpeg"
            return
        }
        let ffmpegDir = Self.findExecutable("ffmpeg").map { URL(fileURLWithPath: $0).deletingLastPathComponent().path }

        isDownloading = true
        downloadProgress = 0
        downloadStatus = "正在解析链接…"
        downloadError = nil

        let outputTemplate = musicDirectory.appendingPathComponent("%(id)s.%(ext)s").path

        Task {
            let result = await runYTDLP(
                ytdlpPath: ytdlpPath,
                ffmpegDir: ffmpegDir,
                outputTemplate: outputTemplate,
                url: trimmed
            )

            self.activeProcess = nil
            self.isDownloading = false
            self.downloadProgress = nil

            if result.success {
                self.downloadStatus = "下载完成，已加入歌单"
                self.downloadError = nil
                self.reloadLibrary()
                if let downloadedID = result.videoID,
                   let track = self.tracks.first(where: { $0.id == downloadedID }) {
                    self.play(track)
                }
            } else if !result.cancelled {
                self.downloadStatus = nil
                self.downloadError = result.errorMessage ?? "下载失败，请检查链接或网络代理"
            } else {
                self.downloadStatus = "已取消下载"
            }
        }
    }

    func cancelDownload() {
        activeProcess?.terminate()
        activeProcess = nil
        isDownloading = false
        downloadProgress = nil
        downloadStatus = "已取消下载"
    }

    private struct DownloadOutcome: Sendable {
        let success: Bool
        let cancelled: Bool
        let videoID: String?
        let errorMessage: String?
    }

    private func runYTDLP(
        ytdlpPath: String,
        ffmpegDir: String?,
        outputTemplate: String,
        url: String
    ) async -> DownloadOutcome {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: ytdlpPath)
        var args = [
            "--newline",
            "--no-playlist",
            "-f", "bestaudio[ext=m4a]/bestaudio",
            "-x",
            "--audio-format", "m4a",
            "--audio-quality", "0",
            "--write-info-json",
            "-o", outputTemplate,
            url
        ]
        if let ffmpegDir {
            args.insert(contentsOf: ["--ffmpeg-location", ffmpegDir], at: 2)
        }
        proc.arguments = args

        var env = ProcessInfo.processInfo.environment
        let extraPath = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
        env["PATH"] = extraPath + ":" + (env["PATH"] ?? "")
        proc.environment = env

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        proc.standardOutput = stdoutPipe
        proc.standardError = stderrPipe

        self.activeProcess = proc

        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try proc.run()
                } catch {
                    continuation.resume(returning: DownloadOutcome(
                        success: false, cancelled: false, videoID: nil,
                        errorMessage: "无法启动 yt-dlp：\(error.localizedDescription)"
                    ))
                    return
                }

                var detectedID: String?
                let outHandle = stdoutPipe.fileHandleForReading
                var buffer = Data()

                while true {
                    let chunk = outHandle.availableData
                    if chunk.isEmpty { break }
                    buffer.append(chunk)
                    while let nlIndex = buffer.firstIndex(of: 0x0A) {
                        let lineData = buffer.subdata(in: 0..<nlIndex)
                        buffer.removeSubrange(0...nlIndex)
                        if let line = String(data: lineData, encoding: .utf8) {
                            if let id = Self.extractVideoID(from: line) {
                                detectedID = id
                            }
                            if let pct = Self.extractDownloadPercent(from: line) {
                                Task { @MainActor in
                                    self.downloadProgress = pct / 100.0
                                    self.downloadStatus = String(format: "正在下载音频 %.1f%%…", pct)
                                }
                            } else if line.contains("[ExtractAudio]") || line.contains("[FixupM4a]") {
                                Task { @MainActor in
                                    self.downloadProgress = 0.98
                                    self.downloadStatus = "正在封装 m4a 音频…"
                                }
                            }
                        }
                    }
                }

                proc.waitUntilExit()
                let errData = stderrPipe.fileHandleForReading.readDataToEndOfFile()
                let errText = String(data: errData, encoding: .utf8)?
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                let cancelled = proc.terminationReason == .uncaughtSignal
                if proc.terminationStatus == 0 {
                    continuation.resume(returning: DownloadOutcome(
                        success: true, cancelled: false, videoID: detectedID, errorMessage: nil
                    ))
                } else {
                    let shortErr = errText?
                        .components(separatedBy: .newlines)
                        .last(where: { !$0.isEmpty })
                    continuation.resume(returning: DownloadOutcome(
                        success: false, cancelled: cancelled, videoID: detectedID, errorMessage: shortErr
                    ))
                }
            }
        }
    }

    private nonisolated static func findExecutable(_ name: String) -> String? {
        let candidates = [
            "/opt/homebrew/bin/\(name)",
            "/usr/local/bin/\(name)",
            (NSHomeDirectory() as NSString).appendingPathComponent(".local/bin/\(name)"),
            "/usr/bin/\(name)"
        ]
        for path in candidates where FileManager.default.isExecutableFile(atPath: path) {
            return path
        }
        return nil
    }

    private nonisolated static func extractDownloadPercent(from line: String) -> Double? {
        guard line.contains("[download]"), let pctRange = line.range(of: "%") else { return nil }
        let prefix = line[..<pctRange.lowerBound]
        let numStr = prefix.split(separator: " ").last.map(String.init) ?? ""
        return Double(numStr)
    }

    private nonisolated static func extractVideoID(from line: String) -> String? {
        // 匹配 "[youtube] tXCulmcPOj8: ..."
        guard line.hasPrefix("[youtube] ") else { return nil }
        let rest = line.dropFirst("[youtube] ".count)
        guard let colon = rest.firstIndex(of: ":") else { return nil }
        let candidate = String(rest[..<colon]).trimmingCharacters(in: .whitespaces)
        return candidate.isEmpty ? nil : candidate
    }

    // MARK: - 预览截图辅助

    func previewPopulateSample() {
        if tracks.isEmpty {
            let sample = FocusTrack(
                id: "tXCulmcPOj8",
                title: "Deep Focus Work Music — Ambient Lo-Fi & Chill Beats",
                artist: "YouTube Focus Mix",
                duration: 10845,
                fileName: "tXCulmcPOj8.m4a",
                sourceURL: "https://www.youtube.com/watch?v=tXCulmcPOj8",
                addedAt: Date()
            )
            tracks = [sample]
            currentTrackID = sample.id
            duration = sample.duration
            currentTime = 1428
            isPlaying = true
        } else if let first = tracks.first {
            currentTrackID = first.id
            duration = first.duration
            currentTime = min(1428, first.duration * 0.25)
            isPlaying = true
        }
    }
}

private final class AudioDelegateProxy: NSObject, AVAudioPlayerDelegate {
    private let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish()
    }
}
