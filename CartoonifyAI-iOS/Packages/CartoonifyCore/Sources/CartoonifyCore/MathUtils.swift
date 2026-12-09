import Foundation

@inline(__always)
internal func jsRound(_ x: Double) -> Int {
    return Int(Foundation.floor(x + 0.5))
}

@inline(__always)
internal func clampByte(_ v: Int) -> UInt8 {
    if v <= 0 { return 0 }
    if v >= 255 { return 255 }
    return UInt8(v)
}

