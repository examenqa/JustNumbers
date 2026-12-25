import Flutter
import UIKit
import Security

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var captureProtectionChannel: FlutterMethodChannel?
  private var privateStorageChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "JustNumbersCaptureProtection"
    ) else { return }
    let channel = FlutterMethodChannel(
      name: "app.justnumbers/screen_capture_protection",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "setEnabled" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let enabled = call.arguments as? Bool else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENT",
            message: "Expected a Boolean value.",
            details: nil
          )
        )
        return
      }
      DispatchQueue.main.async {
        ScreenCaptureProtection.shared.setEnabled(enabled)
        result(true)
      }
    }
    captureProtectionChannel = channel
    let storageChannel = FlutterMethodChannel(
      name: "app.justnumbers/private_storage",
      binaryMessenger: registrar.messenger()
    )
    storageChannel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup" else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        // Directory-level flags cover SQLite WAL/SHM, rotated settings and
        // automatic safety backups, including files created after startup.
        for kind in [FileManager.SearchPathDirectory.documentDirectory,
                     FileManager.SearchPathDirectory.applicationSupportDirectory] {
          var directory = try FileManager.default.url(
            for: kind, in: .userDomainMask, appropriateFor: nil, create: true
          )
          var values = URLResourceValues()
          values.isExcludedFromBackup = true
          try directory.setResourceValues(values)
          let applied = try directory.resourceValues(forKeys: [.isExcludedFromBackupKey])
          guard applied.isExcludedFromBackup == true else {
            throw NSError(domain: "JustNumbersPrivateStorage", code: 1)
          }
        }
        // Upgrade only this app's known legacy plugin items in place. Never
        // enumerate/export keychain values or touch unrelated service entries.
        let keys = ["security.failed-counter-hmac-v1", "security.quick-ledger-key-v1",
                    "sync.ed25519.private", "sync.ed25519.public",
                    "sync.x25519.private", "sync.x25519.public"]
        for key in keys {
          let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: "flutter_secure_storage_service",
            kSecAttrAccount: key,
            kSecAttrSynchronizable: false
          ]
          let status = SecItemUpdate(query as CFDictionary,
            [kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly] as CFDictionary)
          guard status == errSecSuccess || status == errSecItemNotFound else {
            throw NSError(domain: "JustNumbersPrivateStorage", code: Int(status))
          }
        }
        result(true)
      } catch {
        result(FlutterError(code: "BACKUP_EXCLUSION_FAILED",
          message: "Private storage protection could not be applied.", details: nil))
      }
    }
    privateStorageChannel = storageChannel
  }
}
