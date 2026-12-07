import SwiftUI

/// 오디오 끌어 놓기 → 파형에서 구간 고르기 → .m4r 만들기 → 결과 아이콘 끌어 내기.
/// 화면 문구는 영어 원문이고, 한국어는 Resources/ko.lproj/Localizable.strings 의 번역을 쓴다.
struct ContentView: View {
    /// 원본 미리듣기 (원본 파일 경로도 여기서 얻는다)
    @ViewState private var preview: PreviewPlayer?
    @ViewState private var startText = ""
    @ViewState private var endText = ""
    @ViewState private var shouldFadeIn = false
    @ViewState private var shouldFadeOut = false
    /// 만들어진 벨소리 — 결과 미리듣기와 끌어 내기에 함께 쓴다
    @ViewState private var result: PreviewPlayer?
    @ViewState private var isExporting = false
    @ViewState private var errorMessage: String?
    @ViewState private var isImporterPresented = false
    @ViewState private var isDropTargeted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let preview {
                editor(preview)
            } else {
                dropZone
            }
            if let result { resultSection(result) }
            if let errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
            }
        }
        .padding(20)
        .frame(width: 600)
        // 파일을 연 뒤에도 창 어디에나 다른 파일을 끌어다 놓을 수 있다
        .overlay {
            if isDropTargeted, preview != nil {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.accentColor, lineWidth: 3)
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .navigationTitle(preview?.url.lastPathComponent ?? "RingMaBell")
        .navigationSubtitle("Ringtone Maker")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Open File", systemImage: "folder") { isImporterPresented = true }
                    .keyboardShortcut("o")
                    .help("Open an audio file (⌘O)")
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first else { return false }
            load(url)
            return true
        } isTargeted: { isDropTargeted = $0 }
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.audio]) { result in
            switch result {
            case .success(let url): load(url)
            case .failure(let error): errorMessage = error.localizedDescription
            }
        }
        // Dock 아이콘에 끌어 놓기·Finder "다음으로 열기"로 받은 파일을 새 창 대신 이 창에서 연다
        .onOpenURL { load($0) }
        .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
    }

    /// 파일이 없을 때만 보이는 첫 화면
    private var dropZone: some View {
        VStack(spacing: 10) {
            Image(systemName: "waveform")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(isDropTargeted ? Color.accentColor : .secondary)
                .accessibilityHidden(true)
            Text("Drop an audio file here")
                .font(.title3.weight(.semibold))
            Text("Pick a part of a song and turn it into an iPhone ringtone (.m4r)")
                .font(.callout)
                .foregroundStyle(.secondary)
            Button("Open File…") { isImporterPresented = true }
                .controlSize(.large)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, minHeight: 240)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(isDropTargeted ? Color.accentColor.opacity(0.08) : Color.clear)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(
                    isDropTargeted ? Color.accentColor : Color.secondary.opacity(0.5),
                    style: StrokeStyle(lineWidth: 2, dash: [7, 5])
                )
        }
    }

    private func editor(_ preview: PreviewPlayer) -> some View {
        let selection = RingtoneRange.validate(start: startText, end: endText, duration: preview.duration)
        return VStack(alignment: .leading, spacing: 14) {
            WaveformView(preview: preview, selection: try? selection.get()) { range in
                // shortcut: 입력칸과 같은 0.1초 단위로 맞춰 아주 짧은 곡에선 손잡이가 몇 pt씩 움직인다, 더 촘촘해야 하면 구간을 Double 상태로 들 것
                startText = RingtoneRange.format(range.lowerBound)
                endText = RingtoneRange.format(range.upperBound)
            }
            PlayerControls(preview: preview)
            rangeEditor(preview, selection: selection)
        }
        // 제목 막대에 원본 파일 아이콘을 띄워 Finder 처럼 문서를 다루게 한다
        .navigationDocument(preview.url)
    }

    private func rangeEditor(
        _ preview: PreviewPlayer, selection: Result<ClosedRange<TimeInterval>, RingtoneRange.Problem>
    ) -> some View {
        let isValid = (try? selection.get()) != nil
        let maxFade = Int(RingtoneExporter.maxFadeDuration)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 20) {
                timeField(
                    "Start", text: $startText, preview: preview,
                    help: "Use the current playback position as the start", label: "Set Start to Current Time"
                )
                timeField(
                    "End", text: $endText, preview: preview,
                    help: "Use the current playback position as the end", label: "Set End to Current Time"
                )
            }
            HStack(spacing: 16) {
                Toggle("Fade In", isOn: $shouldFadeIn)
                    .help("Gradually raise the volume over up to the first \(maxFade) seconds")
                Toggle("Fade Out", isOn: $shouldFadeOut)
                    .help("Gradually lower the volume over up to the last \(maxFade) seconds")
                Spacer()
                selectionSummary(selection)
            }
            HStack(spacing: 12) {
                selectionPreviewButton(preview, selection: selection)
                Spacer()
                if isExporting { ProgressView().controlSize(.small) }
                Button("Make Ringtone", systemImage: "bell.badge.fill") {
                    if case .success(let range) = selection { export(range) }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isExporting || !isValid)
            }
        }
    }

    /// 구간 길이, 또는 입력이 잘못됐을 때 그 이유
    @ViewBuilder
    private func selectionSummary(_ selection: Result<ClosedRange<TimeInterval>, RingtoneRange.Problem>) -> some View {
        switch selection {
        case .success(let range):
            Text("Length: \(RingtoneRange.format(range.upperBound - range.lowerBound)) s")
                .foregroundStyle(.secondary)
                .monospacedDigit()
        case .failure(let problem):
            Label(problem.message, systemImage: "exclamationmark.circle.fill")
                .foregroundStyle(.red)
        }
    }

    /// 만들기 전에 선택 구간을 페이드까지 적용해 들어 본다
    private func selectionPreviewButton(
        _ preview: PreviewPlayer, selection: Result<ClosedRange<TimeInterval>, RingtoneRange.Problem>
    ) -> some View {
        let title: LocalizedStringKey = preview.isPlayingSelection ? "Stop Preview" : "Preview Selection"
        return Button(title, systemImage: preview.isPlayingSelection ? "stop.fill" : "play.fill") {
            if preview.isPlayingSelection {
                preview.stop()
            } else if case .success(let range) = selection {
                preview.playSelection(range, fadeIn: shouldFadeIn, fadeOut: shouldFadeOut)
            }
        }
        .disabled((try? selection.get()) == nil)
        .help("Listen to the selection with the fade settings applied")
    }

    private func timeField(
        _ title: LocalizedStringKey, text: Binding<String>, preview: PreviewPlayer,
        help: LocalizedStringKey, label: LocalizedStringKey
    ) -> some View {
        HStack(spacing: 6) {
            Text(title)
            TextField(title, text: text)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .frame(width: 64)
            Text("s")
            Button("Current Time") { text.wrappedValue = RingtoneRange.format(preview.currentTime) }
                .help(help)
                .accessibilityLabel(label)
        }
    }

    private func resultSection(_ result: PreviewPlayer) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            HStack(spacing: 14) {
                FileDragSource(url: result.url)
                    .frame(width: 56, height: 56)
                    .accessibilityLabel("Ringtone file \(result.url.lastPathComponent)")
                VStack(alignment: .leading, spacing: 3) {
                    Text(result.url.lastPathComponent)
                        .font(.headline)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text("\(RingtoneRange.format(result.duration)) s · Drag the icon to Finder or the Music app")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                // 끌어 놓기를 못 쓰는 키보드·VoiceOver 사용자를 위한 대체 경로
                Button("Save…") { save(result.url) }
                    .keyboardShortcut("s")
            }
            // 만들어진 파일(페이드 포함)을 그대로 들어 본다
            PlayerControls(preview: result)
        }
    }

    private func load(_ url: URL) {
        do {
            guard url.isFileURL else { throw CocoaError(.fileReadUnsupportedScheme) }
            let newPreview = try PreviewPlayer(url: url)
            preview?.stop()
            result?.stop()
            preview = newPreview
            result = nil
            startText = RingtoneRange.format(0)
            endText = RingtoneRange.format(min(newPreview.duration, RingtoneRange.maxLength))
            errorMessage = nil
        } catch {
            errorMessage = String(localized: "Can't open the audio file: \(url.lastPathComponent)")
        }
    }

    private func export(_ range: ClosedRange<TimeInterval>) {
        guard let source = preview?.url else { return }
        isExporting = true
        result?.stop()
        result = nil
        errorMessage = nil
        Task {
            defer { isExporting = false }
            do {
                let output = try await RingtoneExporter.export(
                    source: source, range: range, fadeIn: shouldFadeIn, fadeOut: shouldFadeOut
                )
                // 내보내는 사이 다른 파일을 열었으면 이전 파일의 결과는 보여 주지 않는다
                guard preview?.url == source else { return }
                result = try PreviewPlayer(url: output)
            } catch {
                errorMessage = String(localized: "Couldn't make the ringtone: \(error.localizedDescription)")
            }
        }
    }

    private func save(_ url: URL) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = url.lastPathComponent
        guard panel.runModal() == .OK, let destination = panel.url else { return }
        do {
            // 원자적 쓰기: 덮어쓰기 도중 실패해도 기존 파일이 깨진 채 남지 않는다
            try Data(contentsOf: url).write(to: destination, options: .atomic)
        } catch {
            errorMessage = String(localized: "Couldn't save: \(error.localizedDescription)")
        }
    }
}
