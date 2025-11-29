//
//  StorageClient.swift
//  FirebaseStorageKit
//
//  Created by Jotaro Sugiyama on 2025/11/29.
//

import Foundation
import UIKit
@preconcurrency import FirebaseStorage

private struct SendableImage: @unchecked Sendable {
    let uiImage: UIImage
}

public actor StorageClient {
    private let storage: Storage

    public init(bucketURL: String? = nil) {
        if let url = bucketURL {
            self.storage = Storage.storage(url: url)
        } else {
            self.storage = Storage.storage()
        }
    }

    // MARK: - Image Upload

    public func uploadImage(
        _ image: UIImage,
        to path: String,
        options: ImageProcessOptions = ImageProcessOptions(),
        metadata: [String: String]? = nil
    ) async throws -> String {

        let sendableImage = SendableImage(uiImage: image)

        let processedResult = try await Task.detached(priority: .userInitiated) {
            try ImageProcessor.process(sendableImage.uiImage, options: options)
        }.value

        let storageMetadata = StorageMetadata()
        storageMetadata.contentType = processedResult.contentType
        if let customMeta = metadata {
            storageMetadata.customMetadata = customMeta
        }

        let ref = storage.reference().child(path)

        _ = try await ref.putDataAsync(processedResult.data, metadata: storageMetadata)

        return ref.fullPath
    }

    // MARK: - File/Video Upload

    public func uploadFile(
        from localURL: URL,
        to path: String,
        contentType: String = "application/octet-stream"
    ) async throws -> String {
        let storageMetadata = StorageMetadata()
        storageMetadata.contentType = contentType

        let ref = storage.reference().child(path)
        _ = try await ref.putFileAsync(from: localURL, metadata: storageMetadata)

        let downloadURL = try await ref.downloadURL()
        return downloadURL.absoluteString
    }

    // MARK: - Operations

    public func delete(at path: String) async throws {
        let ref = storage.reference().child(path)
        try await ref.delete()
    }

    public func getDownloadURL(for path: String) async throws -> URL {
        let ref = storage.reference().child(path)
        return try await ref.downloadURL()
    }
}
