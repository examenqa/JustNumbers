import Flutter
import UIKit

final class ScreenCaptureProtection {
    static let shared = ScreenCaptureProtection()

    private let captureTag = 9_731_605
    private var enabled = true
    private var captureObserver: NSObjectProtocol?

    private init() {
        captureObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }
    }

    func setEnabled(_ enabled: Bool) {
        self.enabled = enabled
        refresh()
    }

    func refresh() {
        for window in appWindows() {
            let shouldHide = enabled && window.screen.isCaptured
            if shouldHide {
                addShield(to: window)
            } else {
                window.viewWithTag(captureTag)?.removeFromSuperview()
            }
        }
    }

    private func appWindows() -> [UIWindow] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
    }

    private func addShield(to window: UIWindow) {
        guard window.viewWithTag(captureTag) == nil else { return }
        let shield = UIView(frame: window.bounds)
        shield.tag = captureTag
        shield.backgroundColor = UIColor(
            red: 0.11,
            green: 0.16,
            blue: 0.15,
            alpha: 1
        )
        shield.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        let label = UILabel(frame: shield.bounds)
        label.text = "JustNumbers — screen sharing hidden"
        label.textColor = .white
        label.textAlignment = .center
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        shield.addSubview(label)
        window.addSubview(shield)
    }
}

class SceneDelegate: FlutterSceneDelegate {
    private let privacyTag = 9_731_604

    override func sceneWillResignActive(_ scene: UIScene) {
        super.sceneWillResignActive(scene)
        guard let window = (scene as? UIWindowScene)?.keyWindow,
              window.viewWithTag(privacyTag) == nil else { return }
        let shield = UIView(frame: window.bounds)
        shield.tag = privacyTag
        shield.backgroundColor = UIColor(
            red: 0.11,
            green: 0.16,
            blue: 0.15,
            alpha: 1
        )
        shield.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        let label = UILabel()
        label.text = "JustNumbers — financial details hidden"
        label.textColor = .white
        label.textAlignment = .center
        label.frame = shield.bounds
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        shield.addSubview(label)
        window.addSubview(shield)
    }

    override func sceneDidBecomeActive(_ scene: UIScene) {
        super.sceneDidBecomeActive(scene)
        (scene as? UIWindowScene)?.keyWindow?.viewWithTag(privacyTag)?
            .removeFromSuperview()
        ScreenCaptureProtection.shared.refresh()
    }
}
