import Foundation
import UIKit
import CoreGraphics

public enum OverlayRenderer {

    public static func applyStyleOverlay(
        source: UIImage,
        styleId: String,
        overlayPosterBadge: Bool = true,
        overlayActionBox: Bool = true
    ) -> UIImage {
        guard let cgSrc = source.cgImage else { return source }
        let width = cgSrc.width
        let height = cgSrc.height
        let size = CGSize(width: width, height: height)

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)

        return renderer.image { ctx in
            source.draw(in: CGRect(origin: .zero, size: size))
            let cg = ctx.cgContext

            switch styleId {
            case "game_poster":
                if overlayPosterBadge {
                    drawGamePosterBadges(cg: cg, width: width, height: height)
                }
            case "action_figure":
                if overlayActionBox {
                    drawActionFigureBox(cg: cg, width: width, height: height)
                }
            case "street_art":
                drawStreetArtSplatter(cg: cg, width: width, height: height)
            case "comic_book":
                drawComicBook(cg: cg, width: width, height: height)
            case "cyberpunk":
                drawCyberpunk(cg: cg, width: width, height: height)
            case "caricature":
                drawCaricatureBadge(cg: cg, width: width, height: height)
            case "pixar3d":
                draw3DPixarBadge(cg: cg, width: width, height: height)
            case "anime":
                drawAnimeBadge(cg: cg, width: width, height: height)
            case "claymation":
                drawClaymationBadge(cg: cg, width: width, height: height)
            case "shinkai":
                drawShinkai(cg: cg, width: width, height: height)
            default:
                break
            }
        }
    }

    private static func drawTextMiddle(
        _ text: String,
        x: CGFloat,
        centerY: CGFloat,
        font: UIFont,
        color: UIColor,
        align: NSTextAlignment = .center,
        strokeColor: UIColor? = nil,
        strokeWidthPercent: CGFloat = 0
    ) {
        var attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        if let sc = strokeColor, strokeWidthPercent != 0 {
            attrs[.strokeColor] = sc
            attrs[.strokeWidth] = strokeWidthPercent
        }
        let attrStr = NSAttributedString(string: text, attributes: attrs)
        let sz = attrStr.size()
        let drawX: CGFloat
        switch align {
        case .center:
            drawX = x - sz.width / 2.0
        case .right:
            drawX = x - sz.width
        default:
            drawX = x
        }
        let drawY = centerY - sz.height / 2.0
        attrStr.draw(at: CGPoint(x: drawX, y: drawY))
    }

    public static func drawGamePosterBadges(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let bannerY = h * 0.12
        let rivieraFont = UIFont.systemFont(ofSize: round(w * 0.09), weight: .black)
        let rushFont = UIFont.systemFont(ofSize: round(w * 0.08), weight: .black)

        // Drop shadow
        drawTextMiddle("RIVIERA", x: w * 0.5 + 4, centerY: bannerY - 14 + 4, font: rivieraFont, color: .black)
        drawTextMiddle("RUSH", x: w * 0.5 + 4, centerY: bannerY + 28 + 4, font: rushFont, color: .black)

        // Black stroke
        drawTextMiddle("RIVIERA", x: w * 0.5, centerY: bannerY - 14, font: rivieraFont, color: .black, strokeColor: .black, strokeWidthPercent: 8.0)
        drawTextMiddle("RUSH", x: w * 0.5, centerY: bannerY + 28, font: rushFont, color: .black, strokeColor: .black, strokeWidthPercent: 8.0)

        // Gradient fill via transparency layer
        cg.saveGState()
        cg.beginTransparencyLayer(auxiliaryInfo: nil)
        drawTextMiddle("RIVIERA", x: w * 0.5, centerY: bannerY - 14, font: rivieraFont, color: .white)
        drawTextMiddle("RUSH", x: w * 0.5, centerY: bannerY + 28, font: rushFont, color: .white)
        cg.setBlendMode(.sourceIn)
        let colors = [UIColor.white.cgColor, uiColor(hex: 0xFFE600).cgColor, uiColor(hex: 0xFF3B30).cgColor] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 0.5, 1.0]) {
            cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: bannerY - 30), end: CGPoint(x: 0, y: bannerY + 40), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        cg.endTransparencyLayer()
        cg.restoreGState()

        // Next-Gen PS5 Badge top-left
        let psW = round(w * 0.22)
        let psH = round(h * 0.038)
        let psX = w * 0.04
        let psY = h * 0.03
        cg.setFillColor(uiColor(hex: 0x003791).cgColor)
        cg.fill(CGRect(x: psX, y: psY, width: psW, height: psH))

        let psFont = UIFont.systemFont(ofSize: round(psH * 0.55), weight: .heavy)
        drawTextMiddle("PS5 • 4K 60FPS", x: psX + psW / 2.0, centerY: psY + psH * 0.55, font: psFont, color: .white)

        // ESRB / Game Rating Badge bottom left
        let badgeSize = round(w * 0.09)
        let badgeX = w * 0.06
        let badgeY = h * 0.88
        let badgeRect = CGRect(x: badgeX, y: badgeY, width: badgeSize, height: badgeSize * 1.2)
        cg.setFillColor(UIColor.white.cgColor)
        cg.fill(badgeRect)
        cg.setStrokeColor(UIColor.black.cgColor)
        cg.setLineWidth(3.0)
        cg.stroke(badgeRect)

        let mFont = UIFont.systemFont(ofSize: round(badgeSize * 0.65), weight: .black)
        drawTextMiddle("M", x: badgeX + badgeSize * 0.5, centerY: badgeY + badgeSize * 0.6, font: mFont, color: .black)
    }

    public static func drawActionFigureBox(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let margin = round(w * 0.04)

        // Outer blister card border
        cg.setStrokeColor(uiColor(hex: 0xFFCC00).cgColor)
        cg.setLineWidth(8.0)
        cg.stroke(CGRect(x: margin, y: margin, width: w - margin * 2, height: h - margin * 2))

        // Vintage Branding Card Header
        let headerH = h * 0.14
        cg.setFillColor(uiColor(hex: 0xE63946).cgColor)
        cg.fill(CGRect(x: margin, y: margin, width: w - margin * 2, height: headerH))

        // Top hanger slot
        let slotW = w * 0.22
        let slotH: CGFloat = 14.0
        let slotX = (w - slotW) / 2.0
        let slotY = margin + 12.0
        let slotPath = UIBezierPath(roundedRect: CGRect(x: slotX, y: slotY, width: slotW, height: slotH), cornerRadius: 7.0)
        cg.setFillColor(uiColor(hex: 0x111111).cgColor)
        cg.addPath(slotPath.cgPath)
        cg.fillPath()

        let titleFont = UIFont.systemFont(ofSize: round(w * 0.075), weight: .black)
        drawTextMiddle("ACTION FIGURE", x: w / 2.0, centerY: margin + h * 0.07, font: titleFont, color: .white)

        let subFont = UIFont.systemFont(ofSize: round(w * 0.035), weight: .bold)
        drawTextMiddle("LIMITED COLLECTOR EDITION • 100% ARTICULATED", x: w / 2.0, centerY: margin + h * 0.11, font: subFont, color: uiColor(hex: 0xFFD166))

        // Plastic Bubble Highlight Glare
        let glareRect = CGRect(x: margin + 6, y: margin + headerH, width: w - margin * 2 - 12, height: h * 0.72)
        cg.saveGState()
        cg.clip(to: glareRect)
        let glareColors = [
            UIColor(white: 1, alpha: 0.28).cgColor,
            UIColor(white: 1, alpha: 0.06).cgColor,
            UIColor(white: 1, alpha: 0.0).cgColor,
            UIColor(white: 1, alpha: 0.15).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: glareColors, locations: [0.0, 0.15, 0.5, 0.85]) {
            cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: h * 0.2), end: CGPoint(x: w, y: h * 0.8), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        cg.restoreGState()

        // Bottom Name Plate
        let plateH = h * 0.09
        cg.setFillColor(uiColor(hex: 0x1D3557).cgColor)
        cg.fill(CGRect(x: margin, y: h - margin - plateH, width: w - margin * 2, height: plateH))

        let plateFont = UIFont.systemFont(ofSize: round(w * 0.05), weight: .heavy)
        drawTextMiddle("THE CARTOON HERO // VINTAGE SERIES", x: w / 2.0, centerY: h - margin - h * 0.045, font: plateFont, color: uiColor(hex: 0xF1FAEE))
    }

    public static func drawStreetArtSplatter(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let colors: [UIColor] = [
            uiColor(hex: 0x00F2FE),
            uiColor(hex: 0x4FACFE),
            uiColor(hex: 0xFF007F),
            uiColor(hex: 0xFFE600),
            uiColor(hex: 0x38EF7D)
        ]

        let splatters: [(CGFloat, CGFloat, CGFloat, Int)] = [
            (w * 0.12, h * 0.15, 14, 0),
            (w * 0.88, h * 0.18, 18, 2),
            (w * 0.10, h * 0.84, 16, 3),
            (w * 0.90, h * 0.82, 20, 1),
            (w * 0.25, h * 0.08, 10, 4),
            (w * 0.78, h * 0.90, 12, 2)
        ]

        for s in splatters {
            cg.setFillColor(colors[s.3].cgColor)
            cg.fillEllipse(in: CGRect(x: s.0 - s.2, y: s.1 - s.2, width: s.2 * 2, height: s.2 * 2))
            let r1 = s.2 * 0.45
            cg.fillEllipse(in: CGRect(x: s.0 - r1, y: s.1 + s.2 * 1.6 - r1, width: r1 * 2, height: r1 * 2))
            let r2 = s.2 * 0.28
            cg.fillEllipse(in: CGRect(x: s.0 + 1 - r2, y: s.1 + s.2 * 2.6 - r2, width: r2 * 2, height: r2 * 2))
        }

        // Stencil graffiti badge in bottom-right
        let tagW = round(w * 0.44)
        let tagH = round(h * 0.055)
        let tagX = w - tagW - w * 0.05
        let tagY = h - tagH - h * 0.05

        cg.saveGState()
        cg.translateBy(x: tagX + tagW / 2.0, y: tagY + tagH / 2.0)
        cg.rotate(by: -0.06)
        let rect = CGRect(x: -tagW / 2.0, y: -tagH / 2.0, width: tagW, height: tagH)
        cg.setFillColor(UIColor(white: 0, alpha: 0.75).cgColor)
        cg.fill(rect)
        cg.setStrokeColor(uiColor(hex: 0x00F2FE).cgColor)
        cg.setLineWidth(2.0)
        cg.stroke(rect)

        let tagFont = UIFont.systemFont(ofSize: round(tagH * 0.52), weight: .black)
        drawTextMiddle("★ STREET ART AI ★", x: 0, centerY: 1, font: tagFont, color: uiColor(hex: 0xFFE600))
        cg.restoreGState()
    }

    public static func drawComicBook(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)

        // Ben-Day Halftone screen dot pattern overlay
        let dotStep = 18
        cg.setFillColor(uiColor(hex: 0xFFE600, alpha: 0.09).cgColor)
        var y = 10
        while y < height {
            var x = 10
            while x < width {
                cg.fillEllipse(in: CGRect(x: CGFloat(x) - 3, y: CGFloat(y) - 3, width: 6, height: 6))
                x += dotStep
            }
            y += dotStep
        }

        // Heavy Black Comic Book Frame
        cg.setStrokeColor(uiColor(hex: 0x111111).cgColor)
        cg.setLineWidth(14.0)
        cg.stroke(CGRect(x: 7, y: 7, width: w - 14, height: h - 14))

        // Inner White Line
        cg.setStrokeColor(UIColor.white.cgColor)
        cg.setLineWidth(2.0)
        cg.stroke(CGRect(x: 15, y: 15, width: w - 30, height: h - 30))

        // 1. Narration Box in top-left: "MEANWHILE..."
        let boxW = round(w * 0.36)
        let boxH = round(h * 0.048)
        let boxRect = CGRect(x: 20, y: 20, width: boxW, height: boxH)
        cg.setFillColor(uiColor(hex: 0xFFE600).cgColor)
        cg.fill(boxRect)
        cg.setStrokeColor(UIColor.black.cgColor)
        cg.setLineWidth(3.0)
        cg.stroke(boxRect)

        let narrFont = UIFont.systemFont(ofSize: round(boxH * 0.48), weight: .black)
        drawTextMiddle("MEANWHILE...", x: 20 + boxW / 2.0, centerY: 20 + boxH / 2.0, font: narrFont, color: .black)

        // 2. Action Starburst in top-right: "POW!"
        let burstCX = w - w * 0.16
        let burstCY = h * 0.14
        let outerR = round(w * 0.13)
        let innerR = round(w * 0.075)
        let spikes = 14

        cg.saveGState()
        cg.translateBy(x: burstCX, y: burstCY)
        cg.rotate(by: -0.1)

        cg.beginPath()
        for i in 0..<(spikes * 2) {
            let r = (i % 2 == 0) ? outerR : innerR
            let angle = (Double(i) * Double.pi) / Double(spikes)
            let px = CGFloat(cos(angle)) * r
            let py = CGFloat(sin(angle)) * r
            if i == 0 { cg.move(to: CGPoint(x: px, y: py)) }
            else { cg.addLine(to: CGPoint(x: px, y: py)) }
        }
        cg.closePath()
        cg.setFillColor(uiColor(hex: 0xFF3B30).cgColor)
        cg.setStrokeColor(UIColor.black.cgColor)
        cg.setLineWidth(4.0)
        cg.drawPath(using: .fillStroke)

        cg.beginPath()
        for i in 0..<(spikes * 2) {
            let r = ((i % 2 == 0) ? outerR : innerR) * 0.78
            let angle = (Double(i) * Double.pi) / Double(spikes)
            let px = CGFloat(cos(angle)) * r
            let py = CGFloat(sin(angle)) * r
            if i == 0 { cg.move(to: CGPoint(x: px, y: py)) }
            else { cg.addLine(to: CGPoint(x: px, y: py)) }
        }
        cg.closePath()
        cg.setFillColor(uiColor(hex: 0xFFE600).cgColor)
        cg.fillPath()

        let powFont = UIFont.systemFont(ofSize: round(outerR * 0.65), weight: .black)
        drawTextMiddle("POW!", x: 0, centerY: 0, font: powFont, color: uiColor(hex: 0xFF3B30), strokeColor: .black, strokeWidthPercent: -6.0)
        cg.restoreGState()
    }

    public static func drawCyberpunk(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let horizonY = h * 0.72

        // Horizon laser grid at bottom 30%
        let gridPath = CGMutablePath()
        let numHLines = 8
        for i in 1...numHLines {
            let progress = CGFloat(pow(Double(i) / Double(numHLines), 1.8))
            let py = horizonY + progress * (h - horizonY)
            gridPath.move(to: CGPoint(x: 0, y: py))
            gridPath.addLine(to: CGPoint(x: w, y: py))
        }
        let centerX = w * 0.5
        let numVLines = 12
        for i in -numVLines...numVLines {
            let bottomX = centerX + (CGFloat(i) * w) / (CGFloat(numVLines) * 0.75)
            gridPath.move(to: CGPoint(x: centerX, y: horizonY))
            gridPath.addLine(to: CGPoint(x: bottomX, y: h))
        }
        cg.saveGState()
        cg.addPath(gridPath)
        cg.setLineWidth(1.5)
        cg.replacePathWithStrokedPath()
        cg.clip()
        let gridColors = [uiColor(hex: 0xFF007F, alpha: 0.25).cgColor, uiColor(hex: 0x00F2FE, alpha: 0.45).cgColor] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gridColors, locations: [0.0, 1.0]) {
            cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: horizonY), end: CGPoint(x: 0, y: h), options: [])
        }
        cg.restoreGState()

        // Horizon neon line
        cg.saveGState()
        cg.setStrokeColor(uiColor(hex: 0x00F2FE).cgColor)
        cg.setLineWidth(3.0)
        cg.setShadow(offset: .zero, blur: 12.0, color: uiColor(hex: 0x00F2FE).cgColor)
        cg.move(to: CGPoint(x: 0, y: horizonY))
        cg.addLine(to: CGPoint(x: w, y: horizonY))
        cg.strokePath()

        // HUD crosshair reticle top-right
        let retX = w * 0.88
        let retY = h * 0.12
        let retR = round(w * 0.055)
        cg.setLineWidth(2.0)
        cg.setShadow(offset: .zero, blur: 8.0, color: uiColor(hex: 0x00F2FE).cgColor)
        cg.strokeEllipse(in: CGRect(x: retX - retR, y: retY - retR, width: retR * 2, height: retR * 2))
        cg.move(to: CGPoint(x: retX - retR * 1.4, y: retY))
        cg.addLine(to: CGPoint(x: retX + retR * 1.4, y: retY))
        cg.move(to: CGPoint(x: retX, y: retY - retR * 1.4))
        cg.addLine(to: CGPoint(x: retX, y: retY + retR * 1.4))
        cg.strokePath()
        cg.restoreGState()

        // Top-left HUD telemetry banner
        let hudRect = CGRect(x: w * 0.05, y: h * 0.04, width: w * 0.50, height: h * 0.04)
        cg.setFillColor(uiColor(hex: 0x0A0C18, alpha: 0.75).cgColor)
        cg.fill(hudRect)
        cg.setStrokeColor(uiColor(hex: 0xFF007F).cgColor)
        cg.setLineWidth(1.5)
        cg.stroke(hudRect)

        let hudFont = UIFont.monospacedSystemFont(ofSize: round(h * 0.022), weight: .heavy)
        drawTextMiddle("SYS.NEON // OVERDRIVE 2099", x: w * 0.07, centerY: hudRect.midY, font: hudFont, color: uiColor(hex: 0x00F2FE), align: .left)
    }

    public static func drawCaricatureBadge(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let sealR = round(w * 0.09)
        let sealX = w * 0.13
        let sealY = h * 0.88

        cg.saveGState()
        cg.translateBy(x: sealX, y: sealY)
        cg.setFillColor(uiColor(hex: 0xFFCC00).cgColor)
        cg.fillEllipse(in: CGRect(x: -sealR, y: -sealR, width: sealR * 2, height: sealR * 2))
        cg.setStrokeColor(uiColor(hex: 0xB8860B).cgColor)
        cg.setLineWidth(4.0)
        cg.strokeEllipse(in: CGRect(x: -sealR, y: -sealR, width: sealR * 2, height: sealR * 2))

        let innerR = sealR * 0.84
        cg.setStrokeColor(uiColor(hex: 0x7A5800).cgColor)
        cg.setLineWidth(2.0)
        cg.strokeEllipse(in: CGRect(x: -innerR, y: -innerR, width: innerR * 2, height: innerR * 2))

        let emojiFont = UIFont.systemFont(ofSize: round(sealR * 0.65), weight: .black)
        drawTextMiddle("😆", x: 0, centerY: -sealR * 0.12, font: emojiFont, color: uiColor(hex: 0x222222))

        let labelFont = UIFont.systemFont(ofSize: round(sealR * 0.28), weight: .heavy)
        drawTextMiddle("BIG HEAD", x: 0, centerY: sealR * 0.48, font: labelFont, color: uiColor(hex: 0x7A5800))
        cg.restoreGState()

        let baseSigFont = UIFont(name: "Georgia-BoldItalic", size: round(w * 0.035))
            ?? UIFont.italicSystemFont(ofSize: round(w * 0.035))
        drawTextMiddle("- Caricature Studio AI -", x: w * 0.94, centerY: h * 0.95, font: baseSigFont, color: UIColor(white: 1, alpha: 0.7), align: .right)
    }

    public static func draw3DPixarBadge(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let pillW = round(w * 0.48)
        let pillH = round(h * 0.048)
        let pillX = w - pillW - w * 0.04
        let pillY = h * 0.03
        let rect = CGRect(x: pillX, y: pillY, width: pillW, height: pillH)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: pillH / 2.0)

        cg.setFillColor(UIColor(red: 20.0 / 255.0, green: 24.0 / 255.0, blue: 40.0 / 255.0, alpha: 0.75).cgColor)
        cg.addPath(path.cgPath)
        cg.fillPath()

        cg.saveGState()
        cg.setStrokeColor(uiColor(hex: 0x92EFFD, alpha: 0.8).cgColor)
        cg.setLineWidth(2.0)
        cg.setShadow(offset: .zero, blur: 10.0, color: uiColor(hex: 0x4E65FF).cgColor)
        cg.addPath(path.cgPath)
        cg.strokePath()
        cg.restoreGState()

        let font = UIFont.systemFont(ofSize: round(pillH * 0.48), weight: .heavy)
        drawTextMiddle("✨ DISNEY 3D AVATAR", x: pillX + pillW / 2.0, centerY: pillY + pillH / 2.0, font: font, color: uiColor(hex: 0x92EFFD))
    }

    public static func drawAnimeBadge(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let pillW = round(w * 0.44)
        let pillH = round(h * 0.048)
        let pillX = w * 0.04
        let pillY = h * 0.03
        let rect = CGRect(x: pillX, y: pillY, width: pillW, height: pillH)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: pillH / 2.0)

        cg.setFillColor(UIColor(red: 28.0 / 255.0, green: 12.0 / 255.0, blue: 35.0 / 255.0, alpha: 0.75).cgColor)
        cg.addPath(path.cgPath)
        cg.fillPath()

        cg.saveGState()
        cg.setStrokeColor(uiColor(hex: 0xFF6B8B, alpha: 0.8).cgColor)
        cg.setLineWidth(2.0)
        cg.setShadow(offset: .zero, blur: 10.0, color: uiColor(hex: 0xFF6B8B).cgColor)
        cg.addPath(path.cgPath)
        cg.strokePath()
        cg.restoreGState()

        let font = UIFont.systemFont(ofSize: round(pillH * 0.48), weight: .heavy)
        drawTextMiddle("🌸 ANIME AI • 日本", x: pillX + pillW / 2.0, centerY: pillY + pillH / 2.0, font: font, color: uiColor(hex: 0xFFB3C6))

        func drawSparkle(x: CGFloat, y: CGFloat, r: CGFloat) {
            let dotR = r * 0.3
            cg.setFillColor(UIColor.white.cgColor)
            cg.fillEllipse(in: CGRect(x: x - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2))
            cg.setStrokeColor(uiColor(hex: 0xFFE600).cgColor)
            cg.setLineWidth(1.5)
            cg.move(to: CGPoint(x: x - r, y: y))
            cg.addLine(to: CGPoint(x: x + r, y: y))
            cg.move(to: CGPoint(x: x, y: y - r))
            cg.addLine(to: CGPoint(x: x, y: y + r))
            cg.strokePath()
        }

        drawSparkle(x: w * 0.90, y: h * 0.12, r: 10)
        drawSparkle(x: w * 0.85, y: h * 0.20, r: 6)
        drawSparkle(x: w * 0.12, y: h * 0.80, r: 8)
    }

    public static func drawClaymationBadge(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let pillW = round(w * 0.44)
        let pillH = round(h * 0.048)
        let pillX = w - pillW - w * 0.04
        let pillY = h * 0.03
        let rect = CGRect(x: pillX, y: pillY, width: pillW, height: pillH)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: pillH / 2.0)

        cg.setFillColor(UIColor(red: 60.0 / 255.0, green: 25.0 / 255.0, blue: 25.0 / 255.0, alpha: 0.75).cgColor)
        cg.addPath(path.cgPath)
        cg.fillPath()

        cg.setStrokeColor(uiColor(hex: 0xFF5858).cgColor)
        cg.setLineWidth(2.0)
        cg.addPath(path.cgPath)
        cg.strokePath()

        let font = UIFont.systemFont(ofSize: round(pillH * 0.48), weight: .heavy)
        drawTextMiddle("🧸 CLAYMATION 3D", x: pillX + pillW / 2.0, centerY: pillY + pillH / 2.0, font: font, color: uiColor(hex: 0xFFD166))
    }

    public static func drawShinkai(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let barH = round(h * 0.045)

        cg.setFillColor(UIColor.black.cgColor)
        cg.fill(CGRect(x: 0, y: 0, width: w, height: barH))
        cg.fill(CGRect(x: 0, y: h - barH, width: w, height: barH))

        let pillW = round(w * 0.44)
        let pillH = round(h * 0.042)
        let pillX = w * 0.04
        let pillY = barH + 6.0
        let rect = CGRect(x: pillX, y: pillY, width: pillW, height: pillH)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: pillH / 2.0)

        cg.setFillColor(UIColor(red: 10.0 / 255.0, green: 20.0 / 255.0, blue: 35.0 / 255.0, alpha: 0.8).cgColor)
        cg.addPath(path.cgPath)
        cg.fillPath()

        cg.setStrokeColor(uiColor(hex: 0x4FACFE).cgColor)
        cg.setLineWidth(1.5)
        cg.addPath(path.cgPath)
        cg.strokePath()

        let font = UIFont.systemFont(ofSize: round(pillH * 0.48), weight: .heavy)
        drawTextMiddle("🎬 SHINKAI CINEMA AI", x: pillX + pillW / 2.0, centerY: pillY + pillH / 2.0, font: font, color: uiColor(hex: 0xA0E9FF))

        let flareY = h * 0.35
        let flareRect = CGRect(x: 0, y: flareY - 2, width: w, height: 4)
        cg.saveGState()
        cg.clip(to: flareRect)
        let flareColors = [
            uiColor(hex: 0x00F2FE, alpha: 0.0).cgColor,
            uiColor(hex: 0x00F2FE, alpha: 0.1).cgColor,
            UIColor(white: 1, alpha: 0.35).cgColor,
            uiColor(hex: 0x4FACFE, alpha: 0.1).cgColor,
            uiColor(hex: 0x00F2FE, alpha: 0.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: flareColors, locations: [0.0, 0.3, 0.5, 0.7, 1.0]) {
            cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: flareY), end: CGPoint(x: w, y: flareY), options: [])
        }
        cg.restoreGState()
    }

    private static func uiColor(hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }
}

