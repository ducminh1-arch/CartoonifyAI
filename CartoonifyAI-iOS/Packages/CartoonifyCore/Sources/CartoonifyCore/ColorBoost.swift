import Foundation

public enum ColorBoost {
    public static func applyCartoonColorBoost(
        rgba: [UInt8],
        width: Int,
        height: Int,
        styleId: String
    ) -> [UInt8] {
        var out = rgba
        let satBoost: Double
        switch styleId {
        case "game_poster":
            satBoost = 1.45
        case "anime":
            satBoost = 1.35
        default:
            satBoost = 1.25
        }
        let brightBoost = (styleId == "anime") ? 1.08 : 1.04

        let totalBytes = width * height * 4
        out.withUnsafeMutableBufferPointer { buf in
            var i = 0
            while i < totalBytes {
                var r = Double(buf[i])
                var g = Double(buf[i + 1])
                var b = Double(buf[i + 2])

                let gray = 0.299 * r + 0.587 * g + 0.114 * b
                r = gray + (r - gray) * satBoost
                g = gray + (g - gray) * satBoost
                b = gray + (b - gray) * satBoost

                r *= brightBoost
                g *= brightBoost
                b *= brightBoost

                if styleId == "anime" {
                    r = r * 1.04 + 6.0
                    b = b * 0.96 + 4.0
                }

                buf[i] = clampByte(jsRound(r))
                buf[i + 1] = clampByte(jsRound(g))
                buf[i + 2] = clampByte(jsRound(b))
                i += 4
            }
        }
        return out
    }
}

