//
//  ImageProcessor.swift
//  FirebaseStorageKit
//
//  Created by Jotaro Sugiyama on 2025/11/29.
//

import UIKit

public struct ImageProcessOptions: Sendable {
    public let maxDimension: CGFloat
    public let compressionQuality: CGFloat

    public init(maxDimension: CGFloat = 1536, compressionQuality: CGFloat = 0.8) {
        self.maxDimension = maxDimension
        self.compressionQuality = compressionQuality
    }
}

public enum ImageProcessError: Error {
    case compressionFailed
}

struct ImageProcessor: Sendable {
    static func process(_ image: UIImage, options: ImageProcessOptions) throws -> Data {
        let scale = min(options.maxDimension / image.size.width, options.maxDimension / image.size.height, 1.0)
        let targetSize = CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let resizedImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }

        guard let data = resizedImage.jpegData(compressionQuality: options.compressionQuality) else {
            throw ImageProcessError.compressionFailed
        }

        return data
    }
}
