import Foundation
import UIKit
import CoreGraphics

public struct BackgroundTemplate: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let category: String
    public let previewColors: [UInt32]
    public let description: String
}

public enum BackgroundTemplates {
    public static let all: [BackgroundTemplate] = [
        BackgroundTemplate(
            id: "none",
            name: "Original AI Background",
            category: "Clean",
            previewColors: [0x1E2230],
            description: "Keep the original neural-transferred background without template overlay."
        ),
        BackgroundTemplate(
            id: "manga_speed",
            name: "Manga Speed Lines",
            category: "Manga",
            previewColors: [0x0A0A0A],
            description: "Dynamic radial black-and-white shonen action focus lines."
        ),
        BackgroundTemplate(
            id: "tokyo_sunset",
            name: "Tokyo Sunset Sky",
            category: "Anime",
            previewColors: [0xFA709A, 0xFEE140],
            description: "Makoto Shinkai style twilight sky with luminous pink-orange clouds."
        ),
        BackgroundTemplate(
            id: "pop_starburst",
            name: "Pop-Art Starburst",
            category: "Comics",
            previewColors: [0xF83600, 0xFE8C00],
            description: "Classic American comic book retro radial burst with yellow & orange rays."
        ),
        BackgroundTemplate(
            id: "graffiti_mural",
            name: "Urban Street Graffiti",
            category: "Street Art",
            previewColors: [0x0575E6, 0x00F260],
            description: "Textured brick wall with neon splatter and spray paint stencil glow."
        ),
        BackgroundTemplate(
            id: "riviera_palms",
            name: "GTA Riviera Palms",
            category: "Game Poster",
            previewColors: [0x8A2387, 0xE94057, 0xF27121],
            description: "Miami Vice & Riviera Rush aesthetic with palm silhouettes & sunset haze."
        ),
        BackgroundTemplate(
            id: "comic_halftone",
            name: "Retro Comic Dots",
            category: "Comics",
            previewColors: [0xF7F4EA],
            description: "Vintage pulp print Ben-Day halftone dot pattern with aged paper tone."
        ),
        BackgroundTemplate(
            id: "cyber_grid",
            name: "Cyberpunk Neon Grid",
            category: "Sci-Fi",
            previewColors: [0x09090E, 0x2B1055],
            description: "Futuristic synthwave laser perspective floor grid with glowing horizon."
        )
    ]

    public static func find(id: String) -> BackgroundTemplate? {
        all.first { $0.id == id }
    }
}

public enum BackgroundRenderer {

    public static func compositeWithBackground(foreground: UIImage, templateId: String) -> UIImage {
        if templateId.isEmpty || templateId == "none" {
            return foreground
        }
        return autoreleasepool {
            guard let cgFg = foreground.cgImage else { return foreground }
            let width = cgFg.width
            let height = cgFg.height
            let size = CGSize(width: width, height: height)

            let maskedFg = createCutoutPortrait(source: foreground, width: width, height: height)

            let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1.0
            format.opaque = false
            let renderer = UIGraphicsImageRenderer(size: size, format: format)

            return renderer.image { ctx in
                let cg = ctx.cgContext
                renderTemplateBackground(cg: cg, templateId: templateId, width: width, height: height)

                // Drop shadow for cartoon sticker / cel-shaded depth
                cg.saveGState()
                cg.setShadow(
                    offset: CGSize(width: 0, height: round(CGFloat(height) * 0.015)),
                    blur: round(CGFloat(width) * 0.04),
                    color: UIColor(white: 0, alpha: 0.45).cgColor
                )
                maskedFg.draw(in: CGRect(origin: .zero, size: size))
                cg.restoreGState()

                // Crisp foreground on top
                maskedFg.draw(in: CGRect(origin: .zero, size: size))
            }
        }
    }

    public static func createCutoutPortrait(source: UIImage, width: Int, height: Int) -> UIImage {
        let size = CGSize(width: width, height: height)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        format.opaque = false

        let maskRenderer = UIGraphicsImageRenderer(size: size, format: format)
        let maskImage = maskRenderer.image { ctx in
            let cg = ctx.cgContext
            let w = CGFloat(width)
            let h = CGFloat(height)
            let cx = w * 0.5
            let cy = h * 0.48
            let rx = w * 0.48
            let ry = h * 0.52

            let colors = [
                UIColor(white: 1, alpha: 1.0).cgColor,
                UIColor(white: 1, alpha: 0.95).cgColor,
                UIColor(white: 1, alpha: 0.45).cgColor,
                UIColor(white: 1, alpha: 0.0).cgColor
            ] as CFArray
            let locs: [CGFloat] = [0.0, 0.75, 0.92, 1.0]

            cg.saveGState()
            cg.addEllipse(in: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2))
            cg.clip()
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: locs) {
                cg.drawRadialGradient(
                    grad,
                    startCenter: CGPoint(x: cx, y: cy),
                    startRadius: rx * 0.35,
                    endCenter: CGPoint(x: cx, y: cy),
                    endRadius: rx,
                    options: [.drawsAfterEndLocation]
                )
            }
            cg.restoreGState()

            // Solid mask for lower torso area
            cg.setFillColor(UIColor.white.cgColor)
            cg.fill(CGRect(x: w * 0.1, y: h * 0.65, width: w * 0.8, height: h * 0.35))
        }

        let resRenderer = UIGraphicsImageRenderer(size: size, format: format)
        return resRenderer.image { _ in
            source.draw(in: CGRect(origin: .zero, size: size))
            maskImage.draw(in: CGRect(origin: .zero, size: size), blendMode: .destinationIn, alpha: 1.0)
        }
    }

    public static func renderTemplateBackground(cg: CGContext, templateId: String, width: Int, height: Int) {
        switch templateId {
        case "manga_speed":
            renderMangaSpeedLines(cg: cg, width: width, height: height)
        case "tokyo_sunset":
            renderTokyoSunset(cg: cg, width: width, height: height)
        case "pop_starburst":
            renderPopStarburst(cg: cg, width: width, height: height)
        case "graffiti_mural":
            renderGraffitiMural(cg: cg, width: width, height: height)
        case "riviera_palms":
            renderRivieraPalms(cg: cg, width: width, height: height)
        case "comic_halftone":
            renderComicHalftone(cg: cg, width: width, height: height)
        case "cyber_grid":
            renderCyberGrid(cg: cg, width: width, height: height)
        default:
            cg.setFillColor(uiColor(hex: 0x12141E).cgColor)
            cg.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    // 1. Manga Action Speed Lines
    public static func renderMangaSpeedLines(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        cg.setFillColor(UIColor.white.cgColor)
        cg.fill(CGRect(x: 0, y: 0, width: w, height: h))

        let cx = w * 0.5
        let cy = h * 0.42
        let maxR = hypot(w, h)
        let innerR = w * 0.22
        let rayCount = 80

        cg.setFillColor(uiColor(hex: 0x0A0C14).cgColor)
        for i in 0..<rayCount {
            let angle = (Double(i) / Double(rayCount)) * Double.pi * 2.0
            let angleW = (Double.pi * 2.0 / Double(rayCount)) * (0.35 + Double(i % 3) * 0.15)

            let x1 = cx + CGFloat(cos(angle - angleW)) * maxR
            let y1 = cy + CGFloat(sin(angle - angleW)) * maxR
            let x2 = cx + CGFloat(cos(angle + angleW)) * maxR
            let y2 = cy + CGFloat(sin(angle + angleW)) * maxR

            let rOffset = innerR * CGFloat(0.85 + Double(i % 4) * 0.15)
            let inX = cx + CGFloat(cos(angle)) * rOffset
            let inY = cy + CGFloat(sin(angle)) * rOffset

            cg.beginPath()
            cg.move(to: CGPoint(x: inX, y: inY))
            cg.addLine(to: CGPoint(x: x1, y: y1))
            cg.addLine(to: CGPoint(x: x2, y: y2))
            cg.closePath()
            cg.fillPath()
        }
    }

    // 2. Tokyo Sunset Anime Sky
    public static func renderTokyoSunset(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let cs = CGColorSpaceCreateDeviceRGB()

        let skyColors = [
            uiColor(hex: 0x1C1B3D).cgColor,
            uiColor(hex: 0x49235E).cgColor,
            uiColor(hex: 0xB83B5E).cgColor,
            uiColor(hex: 0xF08A5D).cgColor,
            uiColor(hex: 0xFEE140).cgColor
        ] as CFArray
        let skyLocs: [CGFloat] = [0.0, 0.35, 0.65, 0.85, 1.0]
        if let grad = CGGradient(colorsSpace: cs, colors: skyColors, locations: skyLocs) {
            cg.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: h), options: [.drawsAfterEndLocation])
        }

        let sunColors = [
            UIColor(red: 1.0, green: 1.0, blue: 220.0 / 255.0, alpha: 0.7).cgColor,
            UIColor(red: 1.0, green: 170.0 / 255.0, blue: 70.0 / 255.0, alpha: 0.4).cgColor,
            UIColor(red: 1.0, green: 120.0 / 255.0, blue: 50.0 / 255.0, alpha: 0.0).cgColor
        ] as CFArray
        let sunLocs: [CGFloat] = [0.0, 0.4, 1.0]
        if let sunGrad = CGGradient(colorsSpace: cs, colors: sunColors, locations: sunLocs) {
            let center = CGPoint(x: w * 0.5, y: h * 0.65)
            cg.drawRadialGradient(sunGrad, startCenter: center, startRadius: 0, endCenter: center, endRadius: w * 0.45, options: [])
        }

        cg.setFillColor(UIColor(red: 24.0 / 255.0, green: 16.0 / 255.0, blue: 45.0 / 255.0, alpha: 0.75).cgColor)
        let bldgWidth = w / 18.0
        for i in 0..<20 {
            let bH = CGFloat(0.15 + sin(Double(i) * 3.7) * 0.1 + Double(i % 3) * 0.05) * h
            cg.fill(CGRect(x: CGFloat(i) * bldgWidth - 10, y: h * 0.85 - bH, width: bldgWidth + 2, height: bH + h * 0.2))
        }
    }

    // 3. Pop-Art Starburst
    public static func renderPopStarburst(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let cx = w * 0.5
        let cy = h * 0.45
        let cs = CGColorSpaceCreateDeviceRGB()

        let bgColors = [uiColor(hex: 0xFFD200).cgColor, uiColor(hex: 0xFF6A00).cgColor] as CFArray
        if let grad = CGGradient(colorsSpace: cs, colors: bgColors, locations: [0.0, 1.0]) {
            cg.drawRadialGradient(grad, startCenter: CGPoint(x: cx, y: cy), startRadius: 0, endCenter: CGPoint(x: cx, y: cy), endRadius: w * 0.8, options: [.drawsAfterEndLocation])
        }

        let maxR = hypot(w, h)
        let rays = 28
        cg.setFillColor(uiColor(hex: 0xEE0979).cgColor)
        var i = 0
        while i < rays {
            let a1 = (Double(i) / Double(rays)) * Double.pi * 2.0
            let a2 = (Double(i + 1) / Double(rays)) * Double.pi * 2.0
            cg.beginPath()
            cg.move(to: CGPoint(x: cx, y: cy))
            cg.addLine(to: CGPoint(x: cx + CGFloat(cos(a1)) * maxR, y: cy + CGFloat(sin(a1)) * maxR))
            cg.addLine(to: CGPoint(x: cx + CGFloat(cos(a2)) * maxR, y: cy + CGFloat(sin(a2)) * maxR))
            cg.closePath()
            cg.fillPath()
            i += 2
        }
    }

    // 4. Urban Graffiti Brick Wall
    public static func renderGraffitiMural(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        cg.setFillColor(uiColor(hex: 0x1C1F2B).cgColor)
        cg.fill(CGRect(x: 0, y: 0, width: w, height: h))

        cg.setStrokeColor(UIColor(white: 1, alpha: 0.06).cgColor)
        cg.setLineWidth(1.5)
        let rowH: CGFloat = 18.0
        let brickW: CGFloat = 42.0

        var y: CGFloat = 0
        while y < h {
            cg.move(to: CGPoint(x: 0, y: y))
            cg.addLine(to: CGPoint(x: w, y: y))
            cg.strokePath()

            let offset = CGFloat(Int(floor(y / rowH)) % 2) * (brickW / 2.0)
            var x = offset
            while x < w {
                cg.move(to: CGPoint(x: x, y: y))
                cg.addLine(to: CGPoint(x: x, y: y + rowH))
                cg.strokePath()
                x += brickW
            }
            y += rowH
        }

        let splatters: [(CGFloat, CGFloat, CGFloat, UIColor)] = [
            (w * 0.2, h * 0.25, w * 0.25, UIColor(red: 0, green: 242.0 / 255.0, blue: 254.0 / 255.0, alpha: 0.35)),
            (w * 0.8, h * 0.35, w * 0.28, UIColor(red: 1, green: 0, blue: 127.0 / 255.0, alpha: 0.35)),
            (w * 0.5, h * 0.8, w * 0.32, UIColor(red: 56.0 / 255.0, green: 239.0 / 255.0, blue: 125.0 / 255.0, alpha: 0.25))
        ]
        let cs = CGColorSpaceCreateDeviceRGB()
        for s in splatters {
            let colors = [s.3.cgColor, UIColor.clear.cgColor] as CFArray
            if let grad = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 1.0]) {
                let c = CGPoint(x: s.0, y: s.1)
                cg.drawRadialGradient(grad, startCenter: c, startRadius: 0, endCenter: c, endRadius: s.2, options: [])
            }
        }
    }

    // 5. GTA Riviera Palms
    public static func renderRivieraPalms(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let cs = CGColorSpaceCreateDeviceRGB()

        let colors = [
            uiColor(hex: 0x3A1C71).cgColor,
            uiColor(hex: 0xD76D77).cgColor,
            uiColor(hex: 0xFFAF7B).cgColor,
            uiColor(hex: 0xF9D423).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 0.4, 0.75, 1.0]) {
            cg.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: h), options: [.drawsAfterEndLocation])
        }

        drawPalmTree(cg: cg, rootX: w * 0.08, rootY: h, reachX: w * 0.35, reachY: h * 0.65)
        drawPalmTree(cg: cg, rootX: w * 0.92, rootY: h, reachX: -w * 0.35, reachY: h * 0.60)
    }

    public static func drawPalmTree(cg: CGContext, rootX: CGFloat, rootY: CGFloat, reachX: CGFloat, reachY: CGFloat) {
        let palmColor = UIColor(red: 25.0 / 255.0, green: 12.0 / 255.0, blue: 38.0 / 255.0, alpha: 0.85).cgColor
        cg.setFillColor(palmColor)
        cg.beginPath()
        cg.move(to: CGPoint(x: rootX - 10, y: rootY))
        cg.addQuadCurve(
            to: CGPoint(x: rootX + reachX, y: rootY - reachY),
            control: CGPoint(x: rootX + reachX * 0.4, y: rootY - reachY * 0.5)
        )
        cg.addQuadCurve(
            to: CGPoint(x: rootX + 10, y: rootY),
            control: CGPoint(x: rootX + reachX * 0.4, y: rootY - reachY * 0.5)
        )
        cg.fillPath()

        let topX = rootX + reachX
        let topY = rootY - reachY
        let frondCount = 6
        cg.setStrokeColor(palmColor)
        cg.setLineWidth(6.0)
        for i in 0..<frondCount {
            let angle = (Double(i) / Double(frondCount)) * Double.pi - Double.pi * 0.2
            let fLen: CGFloat = 90.0
            cg.beginPath()
            cg.move(to: CGPoint(x: topX, y: topY))
            cg.addQuadCurve(
                to: CGPoint(x: topX + CGFloat(cos(angle)) * fLen, y: topY - CGFloat(sin(angle)) * fLen + 20),
                control: CGPoint(x: topX + CGFloat(cos(angle)) * fLen * 0.8, y: topY - CGFloat(sin(angle)) * fLen * 0.4)
            )
            cg.strokePath()
        }
    }

    // 6. Retro Comic Halftone
    public static func renderComicHalftone(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        cg.setFillColor(uiColor(hex: 0xF6F0DC).cgColor)
        cg.fill(CGRect(x: 0, y: 0, width: w, height: h))

        let dotSpacing = 16
        let cx = w * 0.5
        let cy = h * 0.45
        let maxD = hypot(w, h) * 0.5
        cg.setFillColor(uiColor(hex: 0xE63946).cgColor)

        var y = 0
        while y < height {
            var x = 0
            while x < width {
                let dist = hypot(CGFloat(x) - cx, CGFloat(y) - cy)
                let radius = max(1.0, (1.0 - dist / maxD) * 5.5)
                cg.fillEllipse(in: CGRect(x: CGFloat(x) - radius, y: CGFloat(y) - radius, width: radius * 2, height: radius * 2))
                x += dotSpacing
            }
            y += dotSpacing
        }
    }

    // 7. Cyberpunk Grid & Horizon
    public static func renderCyberGrid(cg: CGContext, width: Int, height: Int) {
        let w = CGFloat(width)
        let h = CGFloat(height)
        let cs = CGColorSpaceCreateDeviceRGB()

        let skyColors = [uiColor(hex: 0x0A0618).cgColor, uiColor(hex: 0x2C0B4D).cgColor] as CFArray
        cg.saveGState()
        cg.clip(to: CGRect(x: 0, y: 0, width: w, height: h * 0.65))
        if let skyGrad = CGGradient(colorsSpace: cs, colors: skyColors, locations: [0.0, 1.0]) {
            cg.drawLinearGradient(skyGrad, start: .zero, end: CGPoint(x: 0, y: h * 0.65), options: [])
        }
        cg.restoreGState()

        let sunR = w * 0.22
        let sunY = h * 0.55
        cg.saveGState()
        cg.addEllipse(in: CGRect(x: w * 0.5 - sunR, y: sunY - sunR, width: sunR * 2, height: sunR * 2))
        cg.clip()
        let sunColors = [uiColor(hex: 0xFF007F).cgColor, uiColor(hex: 0xFFD200).cgColor] as CFArray
        if let sunGrad = CGGradient(colorsSpace: cs, colors: sunColors, locations: [0.0, 1.0]) {
            cg.drawLinearGradient(sunGrad, start: CGPoint(x: 0, y: sunY - sunR), end: CGPoint(x: 0, y: sunY + sunR), options: [])
        }
        cg.restoreGState()

        let floorY = h * 0.62
        cg.setFillColor(uiColor(hex: 0x06030C).cgColor)
        cg.fill(CGRect(x: 0, y: floorY, width: w, height: h - floorY))

        cg.setStrokeColor(uiColor(hex: 0x00F2FE).cgColor)
        cg.setLineWidth(1.5)

        let vanishX = w * 0.5
        let vanishY = floorY
        let rayCols = 16
        for i in -rayCols...rayCols {
            let bottomX = vanishX + CGFloat(i) * (w / 10.0)
            cg.move(to: CGPoint(x: vanishX, y: vanishY))
            cg.addLine(to: CGPoint(x: bottomX, y: h))
            cg.strokePath()
        }

        for i in 1...8 {
            let py = floorY + CGFloat(pow(Double(i) / 8.0, 2.2)) * (h - floorY)
            cg.move(to: CGPoint(x: 0, y: py))
            cg.addLine(to: CGPoint(x: w, y: py))
            cg.strokePath()
        }
    }

    private static func uiColor(hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }
}

