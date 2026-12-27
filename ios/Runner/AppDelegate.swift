import AVFoundation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let takbirPreview = TakbirPreview()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Show alerts while the app is in the foreground too.
    UNUserNotificationCenter.current().delegate = self
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = registrar(forPlugin: "TakbirPreview") {
      FlutterMethodChannel(
        name: "noor/takbir_preview", binaryMessenger: registrar.messenger()
      ).setMethodCallHandler { [takbirPreview] call, result in
        takbirPreview.handle(call, result: result)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

/// Plays a prayer alert recording inside the app. Used by lib/core/takbir_preview.dart.
private final class TakbirPreview: NSObject, AVAudioPlayerDelegate {
  private var player: AVAudioPlayer?
  /// Answered when the recording ends, so that the app can show it as playing until then.
  private var pending: FlutterResult?

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "play":
      play(call.arguments as? String ?? "", result: result)
    case "stop":
      stop()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func play(_ voice: String, result: @escaping FlutterResult) {
    stop()
    guard let url = Bundle.main.url(forResource: voice, withExtension: "caf"),
      let next = try? AVAudioPlayer(contentsOf: url)
    else {
      result(FlutterError(code: "playback", message: "Cannot play \(voice)", details: nil))
      return
    }
    // Can be heard while the phone is on silent.
    try? AVAudioSession.sharedInstance().setCategory(.playback)
    next.delegate = self
    guard next.play() else {
      result(FlutterError(code: "playback", message: "Cannot play \(voice)", details: nil))
      return
    }
    player = next
    pending = result
  }

  private func stop() {
    player?.stop()
    player = nil
    pending?(nil)
    pending = nil
  }

  func audioPlayerDidFinishPlaying(_ finished: AVAudioPlayer, successfully flag: Bool) {
    // A recording that was replaced must not end the one that replaced it.
    if finished === player { stop() }
  }
}
