# FirebaseStorageKit

`FirebaseStorageKit`は、Firebase Storage SDKをモダンなasync/awaitベースでラップしたSwiftライブラリです。画像のアップロード、画像処理（リサイズ、圧縮）、ストレージアイテムの管理を簡素化します。

## 特徴

- **モダンなAPI**: Swiftのasync/awaitで構築され、クリーンで並行処理に適したコードを実現します。
- **画像処理**: アップロード前に画像を自動でリサイズ、圧縮、変換します。
- **ファイル管理**: ローカルURLから簡単にファイルをアップロードできます。
- **タイプセーフ**: `actor`を活用し、スレッドセーフな操作を保証します。
- **カスタマイズ可能**: 画像処理やストレージ設定のための柔軟なオプションを提供します。

## 要件

- iOS 15.0+
- Swift 5.5+
- Firebase SDK for iOS

## インストール

Swift Package Manager を使って `FirebaseStorageKit` をプロジェクトに追加できます。

1. Xcodeでプロジェクトを開き、 **File > Add Packages...** に移動します。
2. リポジトリのURLを入力します: `https://github.com/your-username/FirebaseStorageKit.git`
3. 使用したいバージョンを選択し、 **Add Package** をクリックします。

## 使い方

### 1. Firebaseの設定

まず、プロジェクトでFirebaseが使用できるように設定してください。公式の[Firebase iOSセットアップガイド](https://firebase.google.com/docs/ios/setup)に従い、`GoogleService-Info.plist`ファイルをプロジェクトに追加します。

### 2. StorageClientの初期化

`StorageClient`のインスタンスを作成します。オプションで、カスタムのFirebase StorageバケットURLを指定することもできます。

```swift
import FirebaseStorageKit
import UIKit

// クライアントを初期化
let storageClient = StorageClient()

// またはカスタムバケットを指定
// let storageClient = StorageClient(bucketURL: "gs://your-custom-bucket.appspot.com")
```

### 3. 画像のアップロード

`UIImage`を自動画像処理付きでアップロードします。`uploadImage`メソッドは、ストレージバケット内のアップロードされたオブジェクトへのフルパスを返します。

```swift
func uploadProfileImage(image: UIImage, userId: String) async {
    let imagePath = "profile_images/\(userId)/profile.jpg"

    do {
        // デフォルトオプション: 最大1536pxにリサイズ、圧縮率0.8、自動フォーマット
        let storagePath = try await storageClient.uploadImage(image, to: imagePath)
        print("画像のアップロードに成功しました: \(storagePath)")

        // ダウンロードURLを取得
        let downloadURL = try await storageClient.getDownloadURL(for: storagePath)
        print("画像URL: \(downloadURL)")

    } catch {
        print("画像のアップロードエラー: \(error.localizedDescription)")
    }
}
```

### 4. カスタムオプションで画像をアップロード

リサイズ、品質、フォーマットなどの画像処理オプションをカスタマイズします。

```swift
func uploadThumbnail(image: UIImage, contentId: String) async {
    let imagePath = "thumbnails/\(contentId).png"

    // カスタム処理オプション
    let options = ImageProcessOptions(
        resizeMode: .scaleToFill(size: CGSize(width: 400, height: 400)),
        compressionQuality: 0.9,
        outputFormat: .png
    )

    do {
        let storagePath = try await storageClient.uploadImage(image, to: imagePath, options: options)
        print("サムネイルのアップロードに成功しました: \(storagePath)")
    } catch {
        print("サムネイルのアップロードエラー: \(error.localizedDescription)")
    }
}
```

### 5. ファイルのアップロード

ローカルの`URL`からファイル（例：動画やドキュメント）をアップロードします。

```swift
func uploadVideo(from fileURL: URL, videoId: String) async {
    let videoPath = "videos/\(videoId).mp4"

    do {
        let downloadURLString = try await storageClient.uploadFile(
            from: fileURL,
            to: videoPath,
            contentType: "video/mp4"
        )
        print("動画のアップロードに成功しました。URL: \(downloadURLString)")
    } catch {
        print("動画のアップロードエラー: \(error.localizedDescription)")
    }
}
```

### 6. ダウンロードURLの取得

指定したパスにあるファイルのダウンロードURLを取得します。

```swift
func getFileURL(path: String) async {
    do {
        let url = try await storageClient.getDownloadURL(for: path)
        print("ダウンロードURL: \(url)")
    } catch {
        print("ダウンロードURLの取得エラー: \(error.localizedDescription)")
    }
}
```

### 7. ファイルの削除

ストレージバケットからファイルを削除します。

```swift
func deleteAsset(at path: String) async {
    do {
        try await storageClient.delete(at: path)
        print("ファイルの削除に成功しました: \(path)")
    } catch {
        print("ファイルの削除エラー: \(error.localizedDescription)")
    }
}
```

## ライセンス

このライブラリはMITライセンスの下で公開されています。詳細は[LICENSE](LICENSE)をご覧ください。

