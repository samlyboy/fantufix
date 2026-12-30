import SwiftUI
import PhotosUI

/// PHPickerViewController 的 SwiftUI 包装（iOS 14+ 可用）。
/// 替代 iOS 16+ 才有的 SwiftUI `PhotosPicker`，让 App 能在 iOS 15.x 上启动。
struct PhotoPicker: UIViewControllerRepresentable {
    /// 回调：按选择器返回顺序给出 assetIdentifier 列表（拿不到 id 的会被丢弃）
    let onPicked: ([String]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPicked: onPicked) }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .any(of: [.images, .videos])
        config.selectionLimit = 0
        config.preferredAssetRepresentationMode = .current
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        private let onPicked: ([String]) -> Void

        init(onPicked: @escaping ([String]) -> Void) {
            self.onPicked = onPicked
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true) {
                let ids = results.compactMap { $0.assetIdentifier }
                self.onPicked(ids)
            }
        }
    }
}
