# FirebaseStorageKit

`FirebaseStorageKit` is a Swift library that provides a modern, async/await-based wrapper around the Firebase Storage SDK. It simplifies uploading images and files, handling image processing (resizing, compression), and managing storage items.

## Features

- **Modern API**: Built with Swift's async/await for clean, concurrent code.
- **Image Processing**: Automatically resize, compress, and convert images before uploading.
- **File Management**: Easily upload files from local URLs.
- **Type Safe**: Leverages `actor` for thread-safe operations.
- **Customizable**: Flexible options for image processing and storage configuration.

## Requirements

- iOS 15.0+
- Swift 5.5+
- Firebase SDK for iOS

## Installation

You can add `FirebaseStorageKit` to your project using Swift Package Manager.

1. In Xcode, open your project and navigate to **File > Add Packages...**
2. Enter the repository URL: `https://github.com/your-username/FirebaseStorageKit.git`
3. Choose the version you want to use and click **Add Package**.

## Usage

### 1. Configure Firebase

First, ensure your project is configured to use Firebase. Follow the official [Firebase iOS setup guide](https://firebase.google.com/docs/ios/setup) to add the `GoogleService-Info.plist` file to your project.

### 2. Initialize StorageClient

Create an instance of `StorageClient`. You can optionally specify a custom Firebase Storage bucket URL.

```swift
import FirebaseStorageKit
import UIKit

// Initialize the client
let storageClient = StorageClient()

// Or with a custom bucket
// let storageClient = StorageClient(bucketURL: "gs://your-custom-bucket.appspot.com")
```

### 3. Upload an Image

Upload a `UIImage` with automatic image processing. The `uploadImage` method returns the full path to the uploaded object in your storage bucket.

```swift
func uploadProfileImage(image: UIImage, userId: String) async {
    let imagePath = "profile_images/\(userId)/profile.jpg"

    do {
        // Default options: resizes to max 1536px, 0.8 compression, automatic format
        let storagePath = try await storageClient.uploadImage(image, to: imagePath)
        print("Successfully uploaded image to: \(storagePath)")

        // You can now get the download URL
        let downloadURL = try await storageClient.getDownloadURL(for: storagePath)
        print("Image URL: \(downloadURL)")

    } catch {
        print("Error uploading image: \(error.localizedDescription)")
    }
}
```

### 4. Upload an Image with Custom Options

Customize the image processing options for resizing, quality, and format.

```swift
func uploadThumbnail(image: UIImage, contentId: String) async {
    let imagePath = "thumbnails/\(contentId).png"

    // Custom processing options
    let options = ImageProcessOptions(
        resizeMode: .scaleToFill(size: CGSize(width: 400, height: 400)),
        compressionQuality: 0.9,
        outputFormat: .png
    )

    do {
        let storagePath = try await storageClient.uploadImage(image, to: imagePath, options: options)
        print("Successfully uploaded thumbnail to: \(storagePath)")
    } catch {
        print("Error uploading thumbnail: \(error.localizedDescription)")
    }
}
```

### 5. Upload a File

Upload a file (e.g., a video or a document) from a local `URL`.

```swift
func uploadVideo(from fileURL: URL, videoId: String) async {
    let videoPath = "videos/\(videoId).mp4"

    do {
        let downloadURLString = try await storageClient.uploadFile(
            from: fileURL,
            to: videoPath,
            contentType: "video/mp4"
        )
        print("Successfully uploaded video. URL: \(downloadURLString)")
    } catch {
        print("Error uploading video: \(error.localizedDescription)")
    }
}
```

### 6. Get Download URL

Fetch the download URL for a file at a specific path.

```swift
func getFileURL(path: String) async {
    do {
        let url = try await storageClient.getDownloadURL(for: path)
        print("Download URL is: \(url)")
    } catch {
        print("Error getting download URL: \(error.localizedDescription)")
    }
}
```

### 7. Delete a File

Delete a file from your storage bucket.

```swift
func deleteAsset(at path: String) async {
    do {
        try await storageClient.delete(at: path)
        print("Successfully deleted file at: \(path)")
    } catch {
        print("Error deleting file: \(error.localizedDescription)")
    }
}
```

## License

This library is released under the MIT license. See [LICENSE](LICENSE) for details.

