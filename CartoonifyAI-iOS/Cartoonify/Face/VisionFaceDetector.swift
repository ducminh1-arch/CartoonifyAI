import Foundation
import UIKit
import Vision
import CartoonifyCore

public enum VisionFaceDetector {

    public static func detectFaceLandmarks(image: UIImage, rgba: [UInt8]) -> (landmarks: FaceLandmarks, detectorName: String) {
        let upright = ImageUtils.normalizeOrientation(image)
        guard let cgImage = upright.cgImage else {
            let w = Int(upright.size.width)
            let h = Int(upright.size.height)
            return (Landmarks.estimateFacialGeometry(rgba: rgba, width: w, height: h), "Heuristic YCbCr Fallback")
        }

        let width = cgImage.width
        let height = cgImage.height

        let request = VNDetectFaceLandmarksRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up, options: [:])
        do {
            try handler.perform([request])
            if let observations = request.results, !observations.isEmpty {
                let largest = observations.max { a, b in
                    (a.boundingBox.width * a.boundingBox.height) < (b.boundingBox.width * b.boundingBox.height)
                }
                if let face = largest {
                    let vnBox = face.boundingBox
                    let box = BoundingBox(
                        x: Double(vnBox.origin.x) * Double(width),
                        y: (1.0 - Double(vnBox.origin.y) - Double(vnBox.size.height)) * Double(height),
                        width: Double(vnBox.size.width) * Double(width),
                        height: Double(vnBox.size.height) * Double(height)
                    )

                    let leftPt = averagePoint(region: face.landmarks?.leftEye, vnBox: vnBox, width: width, height: height)
                    let rightPt = averagePoint(region: face.landmarks?.rightEye, vnBox: vnBox, width: width, height: height)
                    let sortedEyes = [leftPt, rightPt].compactMap { $0 }.sorted { $0.x < $1.x }

                    let le = sortedEyes.count >= 1 ? sortedEyes[0] : nil
                    let re = sortedEyes.count >= 2 ? sortedEyes[1] : nil
                    let nose = averagePoint(region: face.landmarks?.noseCrest ?? face.landmarks?.nose, vnBox: vnBox, width: width, height: height)
                    let mouth = averagePoint(region: face.landmarks?.outerLips ?? face.landmarks?.innerLips, vnBox: vnBox, width: width, height: height)

                    let conf = face.confidence > 0 ? Double(face.confidence) : 0.96
                    let lm = Landmarks.fillMissingLandmarks(
                        bbox: box,
                        leftEye: le,
                        rightEye: re,
                        noseTip: nose,
                        mouthCenter: mouth,
                        confidence: conf
                    )
                    return (lm, "Apple Vision")
                }
            }
        } catch {
            // Fall through to heuristic fallback
        }

        let fallback = Landmarks.estimateFacialGeometry(rgba: rgba, width: width, height: height)
        return (fallback, "Heuristic YCbCr Fallback")
    }

    private static func averagePoint(
        region: VNFaceLandmarkRegion2D?,
        vnBox: CGRect,
        width: Int,
        height: Int
    ) -> Point2D? {
        guard let pts = region?.normalizedPoints, !pts.isEmpty else { return nil }
        var sumX = 0.0
        var sumY = 0.0
        for pt in pts {
            let normX = Double(vnBox.origin.x) + Double(pt.x) * Double(vnBox.size.width)
            let normY = Double(vnBox.origin.y) + Double(pt.y) * Double(vnBox.size.height)
            sumX += normX * Double(width)
            sumY += (1.0 - normY) * Double(height)
        }
        let count = Double(pts.count)
        return Point2D(x: sumX / count, y: sumY / count)
    }

    public static func alignAndCropFace(
        sourceImage: UIImage,
        landmarks: FaceLandmarks,
        targetSize: Int = 512
    ) -> UIImage {
        let transform = Landmarks.computeAlignmentTransform(landmarks: landmarks, targetSize: targetSize)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        format.opaque = false
        let size = CGSize(width: targetSize, height: targetSize)
        let renderer = UIGraphicsImageRenderer(size: size, format: format)

        return renderer.image { ctx in
            let cg = ctx.cgContext
            cg.saveGState()
            cg.translateBy(x: transform.targetCenterX, y: transform.targetCenterY)
            cg.rotate(by: -transform.angleDeg * Double.pi / 180.0)
            cg.scaleBy(x: transform.scale, y: transform.scale)
            cg.translateBy(x: -transform.eyesMidX, y: -transform.eyesMidY)
            sourceImage.draw(at: .zero)
            cg.restoreGState()
        }
    }
}

