import UIKit
import WebKit
import CoreMotion

/// Hosts the game (assets/index.html) and gives it native haptics and shake detection.
/// The page calls `FlipzarNative.vibrate(ms)`, the same API the Android app exposes.
final class GameViewController: UIViewController, WKScriptMessageHandler {

    private var web: WKWebView!
    private let motion = CMMotionManager()
    private var lastShake = Date.distantPast

    private let shakeG = 2.3            // force needed, in g (same as Android)
    private let shakeGap: TimeInterval = 1.2

    private let tapHaptic = UIImpactFeedbackGenerator(style: .rigid)
    private let landHaptic = UIImpactFeedbackGenerator(style: .heavy)

    override func loadView() {
        let config = WKWebViewConfiguration()
        let content = WKUserContentController()

        // Same bridge name and method as Android, so index.html needs no changes.
        let bridge = """
        window.FlipzarNative = { vibrate: function (ms) { window.webkit.messageHandlers.flipzar.postMessage(ms | 0); } };
        """
        content.addUserScript(WKUserScript(source: bridge, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        content.add(WeakHandler(self), name: "flipzar")
        config.userContentController = content
        config.allowsInlineMediaPlayback = true
        config.dataDetectorTypes = []

        web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .systemBackground
        web.scrollView.backgroundColor = .systemBackground
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never   // let CSS env(safe-area-inset-*) handle notches
        web.allowsBackForwardNavigationGestures = false
        if #available(iOS 16.4, *) { web.isInspectable = false }
        view = web
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let dir = Bundle.main.url(forResource: "assets", withExtension: nil) else {
            assertionFailure("assets folder missing from the app bundle")
            return
        }
        let page = dir.appendingPathComponent("index.html")
        web.loadFileURL(page, allowingReadAccessTo: dir)
        tapHaptic.prepare()
        landHaptic.prepare()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .default }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var prefersHomeIndicatorAutoHidden: Bool { false }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startShakeDetection()
        NotificationCenter.default.addObserver(self, selector: #selector(appActive),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appInactive),
                                               name: UIApplication.willResignActiveNotification, object: nil)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        motion.stopAccelerometerUpdates()
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func appActive() { startShakeDetection() }
    @objc private func appInactive() { motion.stopAccelerometerUpdates() }

    // MARK: Shake

    private func startShakeDetection() {
        guard motion.isAccelerometerAvailable, !motion.isAccelerometerActive else { return }
        motion.accelerometerUpdateInterval = 1.0 / 50.0
        motion.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let a = data?.acceleration else { return }
            let g = sqrt(a.x * a.x + a.y * a.y + a.z * a.z)   // already in g on iOS
            let now = Date()
            if g > self.shakeG, now.timeIntervalSince(self.lastShake) > self.shakeGap {
                self.lastShake = now
                self.web.evaluateJavaScript("window.flipzarShake && window.flipzarShake()", completionHandler: nil)
            }
        }
    }

    // MARK: Haptics (JS -> native)

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "flipzar" else { return }
        let ms = (message.body as? NSNumber)?.intValue ?? 40
        if ms <= 20 {
            tapHaptic.impactOccurred(intensity: 1.0)
            tapHaptic.prepare()
        } else {
            landHaptic.impactOccurred(intensity: 1.0)
            landHaptic.prepare()
        }
    }
}

/// WKUserContentController keeps a strong reference to its handlers; this avoids a retain cycle.
private final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        target?.userContentController(c, didReceive: m)
    }
}
