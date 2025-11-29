//
//  ImageProcessor.swift
//  FirebaseStorageKit
//
//  Created by Jotaro Sugiyama on 2025/11/29.
//

import UIKit
import AVFoundation

public struct ImageProcessOptions: Sendable {
    public enum ResizeMode: Sendable {
        case aspectRatioPreserving(maxDimension: CGFloat)
        case scaleToFit(size: CGSize, backgroundColor: UIColor)
        case scaleToFill(size: CGSize)
    }

    public let resizeMode: ResizeMode
    public let compressionQuality: CGFloat

    public init(maxDimension: CGFloat = 1536, compressionQuality: CGFloat = 0.8) {
        self.resizeMode = .aspectRatioPreserving(maxDimension: maxDimension)
        self.compressionQuality = compressionQuality
    }

    public init(resizeMode: ResizeMode, compressionQuality: CGFloat = 0.8) {
        self.resizeMode = resizeMode
        self.compressionQuality = compressionQuality
    }
}

public enum ImageProcessError: Error {
    case compressionFailed
}

struct ImageProcessor: Sendable {
    static func process(_ image: UIImage, options: ImageProcessOptions) throws -> Data {
        let resizedImage: UIImage

        switch options.resizeMode {
        case .aspectRatioPreserving(let maxDimension):
            resizedImage = resizeWithAspectRatio(image, maxDimension: maxDimension)
        case .scaleToFit(let size, let backgroundColor):
            resizedImage = resizeToFit(image, targetSize: size, backgroundColor: backgroundColor)
        case .scaleToFill(let size):
            resizedImage = resizeToFill(image, targetSize: size)
        }

        guard let data = resizedImage.jpegData(compressionQuality: options.compressionQuality) else {
            throw ImageProcessError.compressionFailed
        }

        return data
    }

    private static func resizeWithAspectRatio(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let scale = min(maxDimension / image.size.width, maxDimension / image.size.height, 1.0)
        let targetSize = CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    private static func resizeToFit(_ image: UIImage, targetSize: CGSize, backgroundColor: UIColor) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { context in
            backgroundColor.setFill()
            context.fill(CGRect(origin: .zero, size: targetSize))

            let rect = AVMakeRect(aspectRatio: image.size, insideRect: CGRect(origin: .zero, size: targetSize))
            image.draw(in: rect)
        }
    }

    private static func resizeToFill(_ image: UIImage, targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            let imageAspectRatio = image.size.width / image.size.height
            let targetAspectRatio = targetSize.width / targetSize.height

            var drawRect = CGRect.zero
            if imageAspectRatio > targetAspectRatio {
                drawRect.size.height = targetSize.height
                drawRect.size.width = targetSize.height * imageAspectRatio
                drawRect.origin.x = (targetSize.width - drawRect.size.width) / 2
                drawRect.origin.y = 0
            } else {
                drawRect.size.width = targetSize.width
                drawRect.size.height = targetSize.width / imageAspectRatio
                drawRect.origin.x = 0
                drawRect.origin.y = (targetSize.height - drawRect.size.height) / 2
            }

            image.draw(in: drawRect)
        }
    }
}
