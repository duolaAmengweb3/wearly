import UIKit
import Vision
import CoreImage

/// On-device background removal (iOS 17 subject lifting). Falls back to the original image if it fails.
enum Cutout {
    static func lift(_ image: UIImage) -> UIImage {
        guard let cg = image.cgImage else { return image }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: cg, orientation: cgOrientation(image.imageOrientation))
        do {
            try handler.perform([request])
            guard let result = request.results?.first else { return image }
            let mask = try result.generateMaskedImage(ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: true)
            let ci = CIImage(cvPixelBuffer: mask)
            let ctx = CIContext()
            guard let out = ctx.createCGImage(ci, from: ci.extent) else { return image }
            return UIImage(cgImage: out)
        } catch { return image }
    }
    private static func cgOrientation(_ o: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch o {
        case .up: return .up; case .down: return .down; case .left: return .left; case .right: return .right
        case .upMirrored: return .upMirrored; case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored; case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
