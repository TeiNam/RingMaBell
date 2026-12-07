import Foundation

/// 벨소리로 잘라낼 구간(초 단위) 입력을 검증한다.
enum RingtoneRange {
    /// iPhone 벨소리 최대 길이
    static let maxLength: TimeInterval = 40
    /// 0.1초 단위 입력을 빼고 더할 때 생기는 부동소수점 오차 허용치
    private static let tolerance: TimeInterval = 0.001

    enum Problem: Error, Equatable {
        case notANumber
        case endNotAfterStart
        case tooLong

        var message: String {
            switch self {
            case .notANumber: String(localized: "Enter the start and end as numbers of seconds.")
            case .endNotAfterStart: String(localized: "The end must come after the start.")
            case .tooLong: String(localized: "Ringtones can be up to \(Int(RingtoneRange.maxLength)) seconds long.")
            }
        }
    }

    /// 입력값을 곡 길이 안으로 맞춘 뒤 내보낼 구간을 돌려준다.
    static func validate(
        start: String, end: String, duration: TimeInterval
    ) -> Result<ClosedRange<TimeInterval>, Problem> {
        guard let start = seconds(from: start), let end = seconds(from: end) else {
            return .failure(.notANumber)
        }
        // 표시 반올림 때문에 곡 길이보다 살짝 큰 끝 시간을 적어도 곡 끝까지로 본다
        let lower = max(start, 0)
        let upper = min(end, duration)
        guard upper > lower else { return .failure(.endNotAfterStart) }
        guard upper - lower <= maxLength + tolerance else { return .failure(.tooLong) }
        return .success(lower...upper)
    }

    /// 트림 손잡이끼리 이만큼은 떨어져 있게 한다 (입력·표시 단위)
    static let minLength: TimeInterval = 0.1

    enum TrimEdge { case start, end }

    /// 파형의 트림 손잡이를 끌었을 때의 새 구간. 반대쪽 손잡이를 넘거나 최대 길이·곡 길이를 벗어나지 않게 맞춘다.
    static func trimmed(
        _ range: ClosedRange<TimeInterval>, moving edge: TrimEdge, to time: TimeInterval, duration: TimeInterval
    ) -> ClosedRange<TimeInterval> {
        switch edge {
        case .start:
            let lower = max(0, range.upperBound - maxLength)
            let upper = max(lower, range.upperBound - minLength)
            return min(max(time, lower), upper)...range.upperBound
        case .end:
            let lower = range.lowerBound + minLength
            let upper = max(lower, min(duration, range.lowerBound + maxLength))
            return range.lowerBound...min(max(time, lower), upper)
        }
    }

    /// 노란 상자를 통째로 끌었을 때의 새 구간. 길이는 그대로 두고 곡 처음·끝을 넘지 않게 맞춘다.
    static func moved(
        _ range: ClosedRange<TimeInterval>, by offset: TimeInterval, duration: TimeInterval
    ) -> ClosedRange<TimeInterval> {
        let length = range.upperBound - range.lowerBound
        let start = min(max(range.lowerBound + offset, 0), max(0, duration - length))
        return start...(start + length)
    }

    /// 화면과 입력창에 쓰는 초 표기 (소수 첫째 자리, 항상 '.' 소수점)
    static func format(_ seconds: TimeInterval) -> String {
        String(format: "%.1f", seconds)
    }

    private static func seconds(from text: String) -> TimeInterval? {
        // 소수점으로 쉼표를 쓰는 지역 설정 입력도 받아 준다
        let normalized = text.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value.isFinite else { return nil }
        return value
    }
}
