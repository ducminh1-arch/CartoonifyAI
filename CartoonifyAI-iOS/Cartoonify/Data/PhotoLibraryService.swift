import Foundation
import Photos
import UIKit

public enum PhotoLibrarySaveError: LocalizedError, Equatable {
    case permissionDenied
    case saveFailed(String)

    public var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Photo Library access is denied. Please allow Add Photos Only in Settings."
        case .saveFailed(let message):
            return "Could not save photo: \(message)"
        }
    }
}

public protocol PhotoLibrarySaving {
    func saveImage(_ image: UIImage) async throws
}

public final class PhotoLibraryService: PhotoLibrarySaving {
    public init() {}

    public func saveImage(_ image: UIImage) async throws {
        let currentStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        let status: PHAuthorizationStatus
        if currentStatus == .notDetermined {
            status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        } else {
            status = currentStatus
        }

        guard status == .authorized || status == .limited else {
            throw PhotoLibrarySaveError.permissionDenied
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                if let error {
                    continuation.resume(throwing: PhotoLibrarySaveError.saveFailed(error.localizedDescription))
                } else if !success {
                    continuation.resume(throwing: PhotoLibrarySaveError.saveFailed("Unknown Photos error"))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }
}
