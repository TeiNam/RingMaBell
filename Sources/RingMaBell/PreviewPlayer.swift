import AVFoundation
import Observation

/// 미리듣기 재생기. 화면이 읽는 재생 상태·위치를 관찰 가능한 값으로 들고 있다.
@MainActor @Observable
final class PreviewPlayer {
    let url: URL
    let duration: TimeInterval
    private(set) var isPlaying = false
    private(set) var currentTime: TimeInterval = 0
    /// 선택 구간을 페이드까지 적용해 듣는 중인지
    private(set) var isPlayingSelection = false

    @ObservationIgnored private let player: AVAudioPlayer
    /// 구간 끝에서 페이드 아웃하고 멈추는 예약 작업
    @ObservationIgnored private var selectionTask: Task<Void, Never>?
    /// 원본·결과 미리듣기가 겹쳐 들리지 않도록 지금 재생 중인 것
    private static weak var playing: PreviewPlayer?

    /// 열 수 없거나 길이가 0인 파일이면 던진다.
    init(url: URL) throws {
        self.url = url
        player = try AVAudioPlayer(contentsOf: url)
        guard player.duration > 0 else { throw CocoaError(.fileReadCorruptFile) }
        duration = player.duration
        player.prepareToPlay()
    }

    func togglePlayback() {
        if player.isPlaying {
            player.pause()
            endSelection()
        } else {
            startPlayback()
        }
        refresh()
    }

    /// 선택 구간만 내보낼 때와 같은 페이드를 걸어 들려주고 구간 끝에서 멈춘다.
    func playSelection(_ range: ClosedRange<TimeInterval>, fadeIn: Bool, fadeOut: Bool) {
        endSelection()
        let length = range.upperBound - range.lowerBound
        let fade = RingtoneExporter.fadeDuration(for: length)
        player.currentTime = range.lowerBound
        player.volume = fadeIn ? 0 : 1
        startPlayback()
        if fadeIn { player.setVolume(1, fadeDuration: fade) }
        isPlayingSelection = true
        selectionTask = Task { [weak self] in
            // 페이드 아웃이 있으면 끝나기 fade 초 전부터 줄인다
            let untilFadeOut = fadeOut ? length - fade : length
            guard (try? await Task.sleep(for: .seconds(untilFadeOut))) != nil else { return }
            if fadeOut {
                self?.player.setVolume(0, fadeDuration: fade)
                guard (try? await Task.sleep(for: .seconds(fade))) != nil else { return }
            }
            self?.finishSelection()
        }
        refresh()
    }

    func seek(to time: TimeInterval) {
        // 손으로 위치를 옮기면 구간 미리듣기는 끝나고 보통 재생으로 돌아간다
        endSelection()
        player.currentTime = time
        refresh()
    }

    func stop() {
        player.stop()
        endSelection()
        refresh()
    }

    /// AVAudioPlayer 는 위치 변화나 재생 끝을 알려 주지 않으므로 재생 중에는 화면이 주기적으로 부른다.
    func refresh() {
        isPlaying = player.isPlaying
        currentTime = player.currentTime
    }

    private func startPlayback() {
        if Self.playing !== self { Self.playing?.stop() }
        Self.playing = self
        player.play()
    }

    private func finishSelection() {
        player.pause()
        endSelection()
        refresh()
    }

    /// 예약 작업을 취소하고 볼륨을 되돌린다. 멈춘 뒤에 불러야 끝부분이 원래 볼륨으로 새지 않는다.
    private func endSelection() {
        selectionTask?.cancel()
        selectionTask = nil
        isPlayingSelection = false
        player.setVolume(1, fadeDuration: 0)
    }
}
