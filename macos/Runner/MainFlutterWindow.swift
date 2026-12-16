import Cocoa
import FlutterMacOS
import UserNotifications

class MainFlutterWindow: NSWindow, UNUserNotificationCenterDelegate {
  private var notificationsChannel: FlutterMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Системные уведомления macOS (Notification Center).
    let channel = FlutterMethodChannel(
      name: "tiho/notifications",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "requestPermission":
        UNUserNotificationCenter.current().requestAuthorization(
          options: [.alert, .sound, .badge]
        ) { granted, error in
          DispatchQueue.main.async {
            if let error = error {
              NSLog("Tiho notifications permission error: \(error.localizedDescription)")
            }
            result(granted)
          }
        }
      case "show":
        guard let args = call.arguments as? [String: Any],
              let title = args["title"] as? String,
              let body = args["body"] as? String else {
          result(FlutterError(
            code: "bad_args",
            message: "title and body are required",
            details: nil
          ))
          return
        }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        if let chatId = args["chatId"] as? String {
          content.userInfo = ["chatId": chatId]
        }
        let request = UNNotificationRequest(
          identifier: UUID().uuidString,
          content: content,
          trigger: nil
        )
        UNUserNotificationCenter.current().add(request) { error in
          DispatchQueue.main.async {
            if let error = error {
              result(FlutterError(
                code: "show_failed",
                message: error.localizedDescription,
                details: nil
              ))
            } else {
              result(nil)
            }
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    notificationsChannel = channel
    UNUserNotificationCenter.current().delegate = self

    super.awakeFromNib()
  }

  // Показываем уведомление, даже если окно приложения в этот момент активно.
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .sound])
  }

  // Клик по системному уведомлению — активируем приложение и открываем чат.
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if let chatId = response.notification.request.content.userInfo["chatId"] as? String {
      DispatchQueue.main.async {
        NSApp.activate(ignoringOtherApps: true)
        self.notificationsChannel?.invokeMethod(
          "notificationTap",
          arguments: ["chatId": chatId]
        )
      }
    }
    completionHandler()
  }
}
