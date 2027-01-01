import Flutter
import MetricKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let crashes = CrashHistory()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // المشترك وحده يُسلَّم تقارير النظام.
    MXMetricManager.shared.add(crashes)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // خرج صاحب الحساب: إشعاراته وشارتها لا تبقى لمن يمسك الجهاز بعده.
    FlutterMethodChannel(
      name: "lynomia/notifications",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "clearDelivered" else {
        result(FlutterMethodNotImplemented)
        return
      }
      UNUserNotificationCenter.current().removeAllDeliveredNotifications()
      UIApplication.shared.applicationIconBadgeNumber = 0
      result(nil)
    }
    FlutterMethodChannel(
      name: "lynomia/crashes",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "list" || call.method == "trace" else {
        result(FlutterMethodNotImplemented)
        return
      }
      // الأثر قد يكبر: خارج خيط الواجهة، والرد عليه.
      let id = call.arguments as? String
      let wantsList = call.method == "list"
      DispatchQueue.global(qos: .utility).async {
        let all = CrashHistory.list()
        let reply: Any?
        if wantsList {
          reply = all.map { $0.fields }
        } else {
          reply = all.first { $0.id == id }.map { FlutterStandardTypedData(bytes: $0.stack()) }
        }
        DispatchQueue.main.async { result(reply) }
      }
    }
  }
}

/// أعطال التطبيق وتجمده كما سلّمها النظام (`MetricKit`): يحفظها هو ولا نكتبها.
/// يُعاد الرقم والسبب والإطارات وحدها، لا `terminationReason` ولا خريطة الذاكرة.
/// والوقت مدة التقرير لا لحظة العطل.
final class CrashHistory: NSObject, MXMetricManagerSubscriber {
  struct Entry {
    let id: String
    let fields: [String: Any]
    /// يُكتب عند طلبه وحده.
    let stack: () -> Data
  }

  func didReceive(_ payloads: [MXMetricPayload]) {}
  func didReceive(_ payloads: [MXDiagnosticPayload]) {}

  static func list() -> [Entry] {
    MXMetricManager.shared.pastDiagnosticPayloads.flatMap { payload -> [Entry] in
      let from = ms(payload.timeStampBegin)
      let to = ms(payload.timeStampEnd)
      func entry(_ reason: String, _ index: Int, _ of: MXDiagnostic, _ stack: MXCallStackTree,
                 _ more: [String: Any]) -> Entry {
        let id = "\(from)-\(to)-\(reason)-\(index)"
        var fields: [String: Any] = [
          "id": id, "reason": reason, "at_from": from, "at_to": to,
          "release": of.applicationVersion,
          "os": of.metaData.osVersion,
          "device_model": of.metaData.deviceType,
        ]
        fields.merge(more) { _, new in new }
        return Entry(id: id, fields: fields, stack: { stack.jsonRepresentation() })
      }
      let crashes = (payload.crashDiagnostics ?? []).enumerated().map { index, one -> Entry in
        var more: [String: Any] = [:]
        if let signal = one.signal { more["signal"] = signal }
        if let type = one.exceptionType { more["exception_type"] = type }
        if let code = one.exceptionCode { more["exception_code"] = code }
        return entry("crash", index, one, one.callStackTree, more)
      }
      let hangs = (payload.hangDiagnostics ?? []).enumerated().map { index, one -> Entry in
        let long = Int(one.hangDuration.converted(to: .milliseconds).value)
        return entry("hang", index, one, one.callStackTree, ["hang_ms": long])
      }
      return crashes + hangs
    }
  }

  private static func ms(_ date: Date) -> Int { Int(date.timeIntervalSince1970 * 1000) }
}
