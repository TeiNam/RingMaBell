// swift-tools-version: 6.2
// 6.2: Waveform 의 @concurrent 가 Swift 6.2 부터 지원된다
import PackageDescription

let package = Package(
    name: "RingMaBell",
    // build.sh 의 MIN_MACOS 와 같게 유지 (AVAssetExportSession.export(to:as:) 가 macOS 15+)
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(name: "RingMaBell"),
        .testTarget(name: "RingMaBellTests", dependencies: ["RingMaBell"]),
    ]
)
