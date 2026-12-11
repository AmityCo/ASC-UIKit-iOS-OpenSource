//
//  CameraPermission.swift
//  AmityUIKit4
//

import SwiftUI
import UIKit
import AVFoundation

/// Checks camera access before opening the camera. Asks the user when access
/// has not been decided yet. Calls back on the main thread.
enum CameraPermission {
    static func request(_ completion: @escaping (Bool) -> Void) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async { completion(granted) }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
}

// MARK: - Camera denied alert

extension CameraPermission {
    /// The "Camera access denied" alert with an Open Settings button.
    /// Use it directly in a page that already has an `.alert(item:)`, because two alerts on one view clash.
    static func deniedAlert() -> Alert {
        Alert(
            title: Text(AmityLocalizedStringSet.Chat.ComposerCamera.deniedTitle.localizedString),
            message: Text(AmityLocalizedStringSet.Chat.ComposerCamera.deniedMessage.localizedString),
            primaryButton: .default(Text(AmityLocalizedStringSet.Chat.ComposerCamera.openSettings.localizedString), action: {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }),
            secondaryButton: .cancel()
        )
    }
}

extension View {
    /// Shows `CameraPermission.deniedAlert()` when `isPresented` is true.
    func cameraPermissionDeniedAlert(isPresented: Binding<Bool>) -> some View {
        background(
            Color.clear
                .alert(isPresented: isPresented) {
                    CameraPermission.deniedAlert()
                }
        )
    }
}
