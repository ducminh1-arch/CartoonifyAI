import Foundation

public enum StyleFilter {
    public static func applyClassicFilters(
        src: [UInt8],
        width: Int,
        height: Int,
        styleId: String,
        lineStrength: Double,
        saturation: Double,
        brightness: Double
    ) -> [UInt8] {
        var buf1 = [UInt8](repeating: 0, count: width * height * 4)
        var buf2 = [UInt8](repeating: 0, count: width * height * 4)

        Kuwahara.applyKuwaharaFilter(src: src, dst: &buf1, width: width, height: height, radius: 3)
        Kuwahara.applyKuwaharaFilter(src: buf1, dst: &buf2, width: width, height: height, radius: 2)

        let edgeMask = InkEdges.computeInkEdges(src: buf2, width: width, height: height, lineStrength: lineStrength, styleId: styleId)
        ColorGrading.applyStyleColorGrading(
            dst: &buf2,
            width: width,
            height: height,
            styleId: styleId,
            saturation: saturation,
            brightness: brightness,
            edgeMask: edgeMask
        )
        return buf2
    }
}

