// 앱 아이콘(소리 물결을 내는 금색 종 + 8분음표)을 코드로 그려 iconutil 이 읽는 .iconset 폴더를 만든다.
// 사용법: swift scripts/make-icon.swift <출력 폴더.iconset>
// SF Symbols 는 라이선스상 앱 아이콘에 쓸 수 없어 종과 음표를 직접 그린다.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// 디자인 좌표계 한 변 — macOS 아이콘 템플릿(1024pt) 기준, 원점은 왼쪽 아래
let canvas: CGFloat = 1024

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("make-icon: \(message)\n".utf8))
    exit(1)
}

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat(hex >> 16 & 0xFF) / 255,
        green: CGFloat(hex >> 8 & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

/// macOS 아이콘 그리드: 캔버스 가운데 824pt 둥근 사각형에 대각선 그라데이션
func drawBackground(in context: CGContext) {
    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
    context.addPath(CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil))
    context.clip()
    let colors = [color(0xB34DFF), color(0x5B5BFF)] as CFArray
    guard let gradient = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0, 1]
    ) else { fail("그라데이션을 만들 수 없습니다") }
    context.drawLinearGradient(
        gradient,
        start: CGPoint(x: tile.minX, y: tile.maxY),
        end: CGPoint(x: tile.maxX, y: tile.minY),
        options: []
    )
}

/// 기둥 꼭대기에서 오른쪽 아래로 휘어 내려가는 깃발
func flagPath(stemTopRight top: CGPoint, stemWidth: CGFloat) -> CGPath {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: top.x - stemWidth, y: top.y))
    path.addCurve(
        to: CGPoint(x: top.x + 165, y: top.y - 340),
        control1: CGPoint(x: top.x + 10, y: top.y - 120),
        control2: CGPoint(x: top.x + 215, y: top.y - 180)
    )
    path.addCurve(
        to: CGPoint(x: top.x, y: top.y - 200),
        control1: CGPoint(x: top.x + 175, y: top.y - 270),
        control2: CGPoint(x: top.x + 50, y: top.y - 225)
    )
    path.closeSubpath()
    return path
}

/// 8분음표 조각(기울어진 머리 + 기둥 + 깃발). 캔버스 기준 크기이며 가운데는 대략 (500, 515)
func eighthNoteParts() -> [CGPath] {
    let head = CGPoint(x: 425, y: 315)
    let radiusX: CGFloat = 135, radiusY: CGFloat = 100, tilt = CGFloat.pi / 9
    let stemWidth: CGFloat = 46
    // 기둥을 기울어진 타원의 가장 오른쪽 점(접선이 수직인 곳)에서 시작해야 이음매에 턱이 생기지 않는다
    let rightmostX = (pow(radiusX * cos(tilt), 2) + pow(radiusY * sin(tilt), 2)).squareRoot()
    let rightmostY = (radiusX * radiusX - radiusY * radiusY) * sin(tilt) * cos(tilt) / rightmostX
    let stemRight = head.x + rightmostX
    let stemBottom = head.y + rightmostY
    let stemTop = head.y + 500

    var headTransform = CGAffineTransform(translationX: head.x, y: head.y).rotated(by: tilt)
    return [
        CGPath(
            ellipseIn: CGRect(x: -radiusX, y: -radiusY, width: radiusX * 2, height: radiusY * 2),
            transform: &headTransform
        ),
        CGPath(
            rect: CGRect(x: stemRight - stemWidth, y: stemBottom, width: stemWidth, height: stemTop - stemBottom),
            transform: nil
        ),
        flagPath(stemTopRight: CGPoint(x: stemRight, y: stemTop), stemWidth: stemWidth),
    ]
}

/// 종이 타일 가운데에 오도록 아래로 내리는 거리 (손잡이 꼭대기 ~ 추 아래 끝의 가운데를 512 에 맞춘다)
let bellDrop: CGFloat = 37
/// 소리 물결이 퍼져 나가는 중심 (종 몸체 가운데)
let bellCenter = CGPoint(x: 512, y: 560 - bellDrop)

/// 종 조각: 아래로 벌어지는 몸체 + 테두리 띠 + 꼭대기 손잡이 + 아래 추
func bellParts() -> [CGPath] {
    var drop = CGAffineTransform(translationX: 0, y: -bellDrop)
    let body = CGMutablePath()
    body.move(to: CGPoint(x: 322, y: 400))
    body.addCurve(to: CGPoint(x: 392, y: 640), control1: CGPoint(x: 352, y: 440), control2: CGPoint(x: 362, y: 570))
    body.addCurve(to: CGPoint(x: 512, y: 770), control1: CGPoint(x: 418, y: 720), control2: CGPoint(x: 458, y: 770))
    body.addCurve(to: CGPoint(x: 632, y: 640), control1: CGPoint(x: 566, y: 770), control2: CGPoint(x: 606, y: 720))
    body.addCurve(to: CGPoint(x: 702, y: 400), control1: CGPoint(x: 662, y: 570), control2: CGPoint(x: 672, y: 440))
    body.closeSubpath()
    return [
        body.copy(using: &drop) ?? body,
        CGPath(
            roundedRect: CGRect(x: 282, y: 360, width: 460, height: 56), cornerWidth: 28, cornerHeight: 28,
            transform: &drop
        ),
        CGPath(ellipseIn: CGRect(x: 512 - 30, y: 792 - 30, width: 60, height: 60), transform: &drop),
        CGPath(ellipseIn: CGRect(x: 512 - 46, y: 322 - 46, width: 92, height: 92), transform: &drop),
    ]
}

/// 금색 종. 몸체에 8분음표를 뚫어 배경이 비치게 해 '음악으로 만든 벨소리'를 나타낸다
func drawBell(in context: CGContext) {
    let gold = [color(0xFFE88A), color(0xF7B731)] as CFArray
    guard let gradient = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: gold, locations: [0, 1]
    ) else { fail("종 그라데이션을 만들 수 없습니다") }
    // 조각마다 그림자가 서로 겹쳐 비치지 않도록 한 레이어로 묶어 그림자를 한 번만 드리운다
    context.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: color(0x000000, alpha: 0.28))
    context.beginTransparencyLayer(auxiliaryInfo: nil)
    for part in bellParts() {
        context.saveGState()
        context.addPath(part)
        context.clip()
        context.drawLinearGradient(
            gradient, start: CGPoint(x: 512, y: 830 - bellDrop), end: CGPoint(x: 512, y: 270 - bellDrop), options: []
        )
        context.restoreGState()
    }
    // 음표 자리를 지워 레이어에 구멍을 낸다 (그림자는 구멍까지 반영된 모양으로 진다)
    var noteTransform = CGAffineTransform(translationX: 512, y: 578 - bellDrop)
        .scaledBy(x: 0.3, y: 0.3)
        .translatedBy(x: -500, y: -515)
    context.setBlendMode(.clear)
    for part in eighthNoteParts() {
        context.addPath(part.copy(using: &noteTransform) ?? part)
        context.fillPath()
    }
    context.setBlendMode(.normal)
    context.endTransparencyLayer()
}

/// 종 양옆으로 퍼지는 소리 물결 — 안쪽은 진하게, 바깥은 옅게
func drawSoundWaves(in context: CGContext) {
    let spread = CGFloat.pi * 25 / 180
    context.setLineWidth(30)
    context.setLineCap(.round)
    for (radius, alpha) in [(CGFloat(300), CGFloat(0.95)), (375, 0.55)] {
        context.setStrokeColor(color(0xFFFFFF, alpha: alpha))
        for middle in [CGFloat.pi, 0] {
            context.addArc(
                center: bellCenter, radius: radius, startAngle: middle - spread, endAngle: middle + spread, clockwise: false
            )
            context.strokePath()
        }
    }
}

func renderPNG(pixels: Int, to url: URL) {
    guard let sRGB = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
              space: sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
          )
    else { fail("\(pixels)px 비트맵을 만들 수 없습니다") }
    context.scaleBy(x: CGFloat(pixels) / canvas, y: CGFloat(pixels) / canvas)
    drawBackground(in: context)
    drawSoundWaves(in: context)
    drawBell(in: context)
    guard let image = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { fail("PNG 를 만들 수 없습니다: \(url.path)") }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { fail("PNG 를 저장할 수 없습니다: \(url.path)") }
}

guard CommandLine.arguments.count == 2 else { fail("사용법: swift scripts/make-icon.swift <출력 폴더.iconset>") }
let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
do {
    try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
} catch {
    fail("출력 폴더를 만들 수 없습니다: \(error.localizedDescription)")
}
// iconutil 이 요구하는 파일 이름과 크기 (pt 크기 + @2x)
for points in [16, 32, 128, 256, 512] {
    renderPNG(pixels: points, to: output.appending(path: "icon_\(points)x\(points).png"))
    renderPNG(pixels: points * 2, to: output.appending(path: "icon_\(points)x\(points)@2x.png"))
}
