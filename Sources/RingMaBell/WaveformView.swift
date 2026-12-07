import SwiftUI

/// 원본 전체의 음량 파형. 선택 구간을 노란 상자로 감싸 손잡이로 늘이거나 상자째 옮기게 하고,
/// 파형을 누르면(상자 밖은 끌어도) 그 위치로 이동한다.
struct WaveformView: View {
    let preview: PreviewPlayer
    /// 입력이 올바른 구간일 때만 손잡이를 보여 준다
    let selection: ClosedRange<TimeInterval>?
    /// 트림 손잡이나 상자 끌기로 바꾼 구간
    let onSelectionChange: (ClosedRange<TimeInterval>) -> Void

    @ViewState private var levels: [Float] = []
    @ViewState private var failure: String?
    /// 끌기 시작할 때 손잡이가 있던 시각. 잡은 지점의 오프셋을 지켜 손잡이가 포인터 아래로 튀지 않게 한다.
    @ViewState private var grabbedTime: TimeInterval?
    /// 상자를 끌기 시작할 때의 구간 — 손잡이와 같은 이유로 끄는 내내 이 구간에서 얼마나 옮겼는지로 계산한다
    @ViewState private var grabbedRange: ClosedRange<TimeInterval>?

    private static let space = "waveform"
    /// 이만큼은 움직여야 상자를 끄는 것으로 보고, 그보다 짧으면 클릭(재생 위치 이동)으로 본다
    private static let moveThreshold: CGFloat = 3
    private static let barCount = 200
    private static let height: CGFloat = 80
    private static let handleWidth: CGFloat = 10
    /// 보이는 손잡이보다 넓게 잡히도록 하는 클릭 영역
    private static let handleHitWidth: CGFloat = 24

    var body: some View {
        // Canvas 는 화면에 그릴 때 따로 불리므로 관찰 값은 여기(body)서 읽어 넘겨야 재생 중에 다시 그려진다
        let drawing = WaveformDrawing(
            levels: levels, selection: selection, currentTime: preview.currentTime, duration: preview.duration
        )
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                Canvas { context, size in drawing.draw(in: context, size: size) }
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                        let ratio = min(max(drag.location.x / geometry.size.width, 0), 1)
                        preview.seek(to: ratio * preview.duration)
                    })
                if let selection {
                    // 손잡이를 상자보다 위에 둬서 가장자리를 잡으면 길이 조절이 먼저다
                    selectionMover(selection, width: geometry.size.width)
                    trimHandle(.start, selection: selection, width: geometry.size.width)
                    trimHandle(.end, selection: selection, width: geometry.size.width)
                }
            }
            .coordinateSpace(.named(Self.space))
        }
        .frame(height: Self.height)
        .background(RoundedRectangle(cornerRadius: 8).fill(.quaternary))
        .overlay {
            if let failure {
                Text(failure).foregroundStyle(.secondary)
            } else if levels.isEmpty {
                ProgressView().controlSize(.small)
            }
        }
        // 이동·구간 지정은 슬라이더와 입력칸으로도 할 수 있어 VoiceOver 에서는 건너뛴다
        .accessibilityHidden(true)
        .task(id: preview.url) {
            // 끌기가 취소되면 onEnded 가 불리지 않아 잡은 값이 남는다 — 다른 파일로 넘어갈 때 비운다
            grabbedTime = nil
            grabbedRange = nil
            await loadLevels()
        }
    }

    /// 구간 바깥쪽에 붙어 구간 안의 파형을 가리지 않는 손잡이
    private func trimHandle(
        _ edge: RingtoneRange.TrimEdge, selection: ClosedRange<TimeInterval>, width: CGFloat
    ) -> some View {
        let time = edge == .start ? selection.lowerBound : selection.upperBound
        let outward = edge == .start ? -Self.handleWidth / 2 : Self.handleWidth / 2
        return RoundedRectangle(cornerRadius: 3)
            .fill(.yellow)
            .overlay {
                Image(systemName: edge == .start ? "chevron.compact.left" : "chevron.compact.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.black.opacity(0.55))
            }
            .frame(width: Self.handleWidth, height: Self.height)
            .frame(width: Self.handleHitWidth, height: Self.height)
            .contentShape(Rectangle())
            .position(x: CGFloat(time / preview.duration) * width + outward, y: Self.height / 2)
            .gesture(trimGesture(edge, from: time, selection: selection, width: width))
            .pointerStyle(.columnResize)
    }

    private func trimGesture(
        _ edge: RingtoneRange.TrimEdge, from time: TimeInterval, selection: ClosedRange<TimeInterval>, width: CGFloat
    ) -> some Gesture {
        // 손잡이 자체가 움직이므로 끈 거리는 움직이지 않는 전역 좌표로 잰다
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { drag in
                let origin = grabbedTime ?? time
                if grabbedTime == nil { grabbedTime = time }
                let target = origin + Double(drag.translation.width / width) * preview.duration
                onSelectionChange(RingtoneRange.trimmed(selection, moving: edge, to: target, duration: preview.duration))
            }
            .onEnded { _ in grabbedTime = nil }
    }

    /// 상자 안쪽. 끌면 구간이 길이 그대로 통째로 움직이고(✋ → ✊), 짧게 누르면 그 위치로 재생 위치를 옮긴다.
    private func selectionMover(_ selection: ClosedRange<TimeInterval>, width: CGFloat) -> some View {
        let start = CGFloat(selection.lowerBound / preview.duration) * width
        let end = CGFloat(selection.upperBound / preview.duration) * width
        let move = DragGesture(minimumDistance: Self.moveThreshold, coordinateSpace: .global)
            .onChanged { drag in
                let origin = grabbedRange ?? selection
                if grabbedRange == nil { grabbedRange = selection }
                let offset = Double(drag.translation.width / width) * preview.duration
                onSelectionChange(RingtoneRange.moved(origin, by: offset, duration: preview.duration))
            }
            .onEnded { _ in grabbedRange = nil }
        let tap = SpatialTapGesture(coordinateSpace: .named(Self.space)).onEnded { tap in
            preview.seek(to: min(max(tap.location.x / width, 0), 1) * preview.duration)
        }
        return Color.clear
            .contentShape(Rectangle())
            .frame(width: max(0, end - start), height: Self.height)
            .position(x: (start + end) / 2, y: Self.height / 2)
            // 끌기가 먼저 판정되고, 끌지 않고 놓으면 클릭으로 넘어간다
            .gesture(move.exclusively(before: tap))
            .pointerStyle(grabbedRange == nil ? .grabIdle : .grabActive)
    }

    private func loadLevels() async {
        levels = []
        failure = nil
        do {
            levels = try await Waveform.levels(of: preview.url, count: Self.barCount)
        } catch is CancellationError {
            // 다른 파일을 열어 취소됨 — 새 파일의 작업이 다시 그린다
        } catch {
            failure = String(localized: "Can't draw the waveform")
        }
    }
}

/// 한 번 그리는 데 필요한 값 묶음
private struct WaveformDrawing {
    let levels: [Float]
    let selection: ClosedRange<TimeInterval>?
    let currentTime: TimeInterval
    let duration: TimeInterval

    /// 손잡이와 이어지는 구간 위아래 테두리 두께
    private static let frameThickness: CGFloat = 2

    func draw(in context: GraphicsContext, size: CGSize) {
        drawBars(in: context, size: size)
        if let selection {
            drawSelectionFrame(selection, in: context, size: size)
        }
        context.fill(
            Path(roundedRect: CGRect(x: x(currentTime, size) - 1, y: 0, width: 2, height: size.height), cornerRadius: 1),
            with: .color(.accentColor)
        )
    }

    /// 구간 안 막대는 선명하게, 바깥은 흐리게 해서 고른 부분이 먼저 보이게 한다
    private func drawBars(in context: GraphicsContext, size: CGSize) {
        guard !levels.isEmpty else { return }
        let slot = size.width / CGFloat(levels.count)
        let barWidth = max(1, slot * 0.6)
        var inside = Path()
        var outside = Path()
        for (index, level) in levels.enumerated() {
            let height = max(barWidth, CGFloat(level) * size.height * 0.8)
            let bar = CGRect(x: CGFloat(index) * slot, y: (size.height - height) / 2, width: barWidth, height: height)
            let time = (Double(index) + 0.5) / Double(levels.count) * duration
            if selection?.contains(time) ?? true {
                inside.addRoundedRect(in: bar, cornerSize: CGSize(width: barWidth / 2, height: barWidth / 2))
            } else {
                outside.addRoundedRect(in: bar, cornerSize: CGSize(width: barWidth / 2, height: barWidth / 2))
            }
        }
        context.fill(outside, with: .color(.secondary.opacity(0.45)))
        context.fill(inside, with: .color(.primary))
    }

    private func drawSelectionFrame(_ selection: ClosedRange<TimeInterval>, in context: GraphicsContext, size: CGSize) {
        // 구간 안을 칠하면 막대가 탁해지므로 QuickTime 처럼 테두리와 막대 밝기 차이로만 구간을 보여 준다
        let start = x(selection.lowerBound, size)
        let width = x(selection.upperBound, size) - start
        let thickness = Self.frameThickness
        context.fill(Path(CGRect(x: start, y: 0, width: width, height: thickness)), with: .color(.yellow))
        context.fill(
            Path(CGRect(x: start, y: size.height - thickness, width: width, height: thickness)), with: .color(.yellow)
        )
    }

    private func x(_ time: TimeInterval, _ size: CGSize) -> CGFloat {
        CGFloat(time / duration) * size.width
    }
}
