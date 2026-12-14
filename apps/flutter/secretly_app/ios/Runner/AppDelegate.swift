import AVFAudio
import AudioToolbox
import AVFoundation
import AVKit
import CallKit
import CoreImage
import FirebaseCore
import FirebaseMessaging
import Flutter
import MediaPlayer
import PDFKit
import Photos
import Network
import os
import PushKit
import QuickLook
import Security
import Speech
import StoreKit
import UIKit
import UserNotifications
import Vision
import WebRTC
// Умные правки на устройстве (29.11.2026): фреймворка нет ниже iOS 26 —
// компоновщик сам делает его слабым (LC_LOAD_WEAK_DYLIB), запуск не падает.
#if canImport(FoundationModels)
import FoundationModels
#endif

private let slyDiagLog = OSLog(subsystem: "com.secretly.secretly_app", category: "Sly/Diag")

private let secretlyMessageCategoryId = "secretly_chat_message_actions_v1"
private let secretlyMessageReplyActionId = "secretly_msg_reply_v1"
private let secretlyMessageMarkReadActionId = "secretly_msg_mark_read_v1"

private func secretlyLocalized(_ key: String, _ fallback: String) -> String {
  NSLocalizedString(key, tableName: nil, bundle: .main, value: fallback, comment: "")
}

private func secretlyConversationId(from userInfo: [AnyHashable: Any]) -> String? {
  let keys = ["convo_id", "convoId", "room_id"]
  for key in keys {
    if let value = userInfo[key] as? String {
      let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
      if !normalized.isEmpty {
        return normalized
      }
    }
  }
  return nil
}

/// Отметка пути нажатия на уведомление (13.11.2026, проверка Т10): время,
/// откуда пришло нажатие и что с ним стало. Без текста; от чата — первые 8
/// символов. Читается снятием настроек приложения с устройства.
/// Отметки картинки в картинке (13.11.2026, проверка Т10 на iOS 27: окно не
/// появлялось). Время и событие, без имён и текста.
func secretlyPipBreadcrumb(_ event: String) {
  let line = "\(Int(Date().timeIntervalSince1970 * 1000))|\(event)"
  var trail = UserDefaults.standard.stringArray(forKey: "secretly_diag_pip_v1") ?? []
  trail.append(line)
  UserDefaults.standard.set(Array(trail.suffix(16)), forKey: "secretly_diag_pip_v1")
}

private func secretlyNotifTapBreadcrumb(_ source: String, _ convoId: String?, _ outcome: String) {
  let pfx = String((convoId ?? "").replacingOccurrences(of: "-", with: "").prefix(8))
  let line = "\(Int(Date().timeIntervalSince1970 * 1000))|\(source)|\(pfx)|\(outcome)"
  var trail = UserDefaults.standard.stringArray(forKey: "secretly_diag_notif_tap_v1") ?? []
  trail.append(line)
  UserDefaults.standard.set(Array(trail.suffix(12)), forKey: "secretly_diag_notif_tap_v1")
}

private func secretlyMessageNotificationCategories() -> Set<UNNotificationCategory> {
  let replyAction = UNTextInputNotificationAction(
    identifier: secretlyMessageReplyActionId,
    title: secretlyLocalized("notification_reply", "Reply"),
    options: [],
    textInputButtonTitle: secretlyLocalized("notification_send", "Send"),
    textInputPlaceholder: secretlyLocalized("notification_message_placeholder", "Message")
  )
  let markReadAction = UNNotificationAction(
    identifier: secretlyMessageMarkReadActionId,
    title: secretlyLocalized("notification_mark_read", "Mark Read"),
    options: []
  )
  return [
    UNNotificationCategory(
      identifier: secretlyMessageCategoryId,
      actions: [replyAction, markReadAction],
      intentIdentifiers: [],
      options: []
    )
  ]
}

@main
@objc class AppDelegate: FlutterAppDelegate, PKPushRegistryDelegate {
  private let nativeMessageNotificationBridge = NativeMessageNotificationBridge()
  private let nativeNotificationBridge = NativeNotificationBridge()
  private let nativeMessageActionsBridge = NativeMessageActionsBridge()
  private let nativePushDiagnosticsBridge = NativePushDiagnosticsBridge()
  private let nativeCallLogBridge = NativeCallLogBridge()
  private let nativeMediaBridge = NativeMediaBridge()
  private let nativeCallBridge = NativeCallBridge()
  private let nativeNetworkPathBridge = NativeNetworkPathBridge()
  private let nativeClipboardMediaBridge = NativeClipboardMediaBridge()
  private let nativeFileOpenBridge = NativeFileOpenBridge()
  private let nativePictureInPictureBridge = NativePictureInPictureBridge()
  private var firebaseConfigured = false
  private var voipRegistry: PKPushRegistry?

  /// SEC-11: заслонка поверх окна, пока приложение не активно.
  private var screenPrivacyEnabled = false
  private var screenPrivacyCover: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 05.12.2026 (владелец): встряхивание во время набора открывало системное
    // «Отменить ввод». Окно забирало фокус у поля Flutter, и после закрытия
    // набранное больше не попадало в поле. Отмену ввода встряхиванием
    // выключаем: в Flutter-поле она всё равно не работает.
    application.applicationSupportsShakeToEdit = false
    configureFirebaseIfAvailable()
    nativePushDiagnosticsBridge.setFirebaseConfigured(firebaseConfigured)
    UNUserNotificationCenter.current().delegate = self
    UNUserNotificationCenter.current().setNotificationCategories(
      secretlyMessageNotificationCategories()
    )
    // Т10 (26–29.10.2026): движок Flutter — ЯВНЫЙ и запускается здесь, при
    // любом запуске. Со сценами окно и FlutterViewController создаёт только
    // подключившаяся сцена, а при пробуждении VoIP-пушем или пушем в фоне сцены
    // нет вовсе: неявный движок не появился бы, Dart не работал бы, и на
    // звонок с заблокированного телефона нечем было бы ответить. До сцен
    // движок поднимал сториборд при каждом запуске — так и остаётся.
    // Сцена (`SceneDelegate`, ниже) получает этот же движок.
    flutterEngine.run()
    GeneratedPluginRegistrant.register(with: flutterEngine)
    attachNativeBridges(flutterEngine)
    let messenger = flutterEngine.binaryMessenger
    attachAppIconChannel(messenger)
    attachStickerAiChannel(messenger)
    attachReliabilityChannel(messenger)
    attachScreenPrivacyChannel(messenger)
    attachNseConfigChannel(messenger)
    attachThermalStateChannel(messenger)
    attachHeatProbeChannel(messenger)
    attachSpeechTranscribeChannel(messenger)
    attachSmartEditChannel(messenger)
    attachSpellLanguagesChannel(messenger)
    attachAppReviewChannel(messenger)
    attachGalleryThumbsChannel(messenger)
    attachBackgroundTaskChannel(messenger)
    attachShareInboxChannel(messenger)
    attachPdfChannel(messenger)
    attachMusicTagsChannel(messenger)
    observeSceneLifecycle()
    dropLegacyStateRestorationArchive()
    NotificationCenter.default.addObserver(
      forName: UIApplication.protectedDataDidBecomeAvailableNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.dropLegacyStateRestorationArchive()
    }

    // CallKit ↔ WebRTC audio handoff (2026-07-08). WebRTC (flutter_webrtc) must
    // NOT auto-activate its audio unit — CallKit owns the call audio session.
    // Without manual audio, a call answered from a LOCKED / killed state
    // connects but has NO AUDIO in either direction (WebRTC started its audio
    // unit against a session CallKit had not yet handed over). We now keep the
    // WebRTC audio unit OFF until CallKit's provider(_:didActivate:) fires, then
    // turn it on there. LiveKit room calls are unaffected — they use a separate
    // WebRTC framework with its own RTCAudioSession.
    let rtcAudioSession = RTCAudioSession.sharedInstance()
    rtcAudioSession.useManualAudio = true
    rtcAudioSession.isAudioEnabled = false
    if let remoteNotification = launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
      nativeNotificationBridge.bufferLaunchNotification(userInfo: remoteNotification)
    }
    nativePushDiagnosticsBridge.markRemoteRegistrationRequested()
    application.registerForRemoteNotifications()

    // VoIP push — must be registered on the main queue; CallKit requires it.
    let registry = PKPushRegistry(queue: .main)
    registry.delegate = self
    registry.desiredPushTypes = [.voIP]
    voipRegistry = registry

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - UIScene (Т10, 26–29.10.2026)
  //
  // Приложения, собранные с SDK iOS 27 без жизненного цикла сцен, на iOS 27
  // не запускаются (Apple TN3187). Сцену ведёт `SceneDelegate` (в конце файла,
  // Info.plist) на явном движке [flutterEngine].

  /// Один движок на всё приложение: его запускает `didFinishLaunching`, к нему
  /// подключается окно сцены. Без UI (пробуждение пушем) он работает сам —
  /// `allowHeadlessExecution` у движка с именем включён.
  let flutterEngine = FlutterEngine(name: "secretly")

  /// Уведомление, с нажатия на которое подключилась сцена: со сценами оно
  /// приходит в `connectionOptions`, а не в `launchOptions`.
  func bufferSceneLaunchNotification(_ options: UIScene.ConnectionOptions) {
    if let userInfo = options.notificationResponse?.notification.request.content.userInfo {
      nativeNotificationBridge.bufferLaunchNotification(userInfo: userInfo)
    }
  }

  /// Мост совместимости. Со сценами UIKit больше не зовёт у приложения
  /// «активно / фон», а `UIApplication.shared.delegate.window` пуст. На этом
  /// держатся заслонка экрана (SEC-11), картинка в картинке и плагины,
  /// подписанные только на приложение — `local_auth` (повтор Face ID после
  /// фона, окно ошибки). Поэтому по событиям сцены:
  /// * `window` — окно сцены (старый код и плагины снова его видят);
  /// * вызываются наши же `applicationWill…/Did…`: они ставят заслонку и через
  ///   `super` раздают событие плагинам, подписанным только на приложение.
  ///   Двойной доставки нет: `app_links` и `webview` (подписаны и на сцены)
  ///   этих событий у приложения не берут.
  private func observeSceneLifecycle() {
    let center = NotificationCenter.default
    let app = UIApplication.shared
    center.addObserver(forName: UIScene.willConnectNotification, object: nil, queue: .main) {
      [weak self] note in
      self?.adoptSceneWindow(note.object)
    }
    center.addObserver(forName: UIScene.willDeactivateNotification, object: nil, queue: .main) {
      [weak self] note in
      self?.adoptSceneWindow(note.object)
      self?.applicationWillResignActive(app)
    }
    center.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: .main) {
      [weak self] note in
      self?.adoptSceneWindow(note.object)
      self?.applicationDidBecomeActive(app)
    }
    center.addObserver(forName: UIScene.didEnterBackgroundNotification, object: nil, queue: .main) {
      [weak self] _ in
      (self as UIApplicationDelegate?)?.applicationDidEnterBackground?(app)
    }
    center.addObserver(forName: UIScene.willEnterForegroundNotification, object: nil, queue: .main) {
      [weak self] note in
      self?.adoptSceneWindow(note.object)
      (self as UIApplicationDelegate?)?.applicationWillEnterForeground?(app)
    }
  }

  /// Окно сцены в `window` приложения. Окно из сториборда сцена создаёт уже
  /// после `willConnect`, поэтому берётся при каждом событии, пока не найдено.
  private func adoptSceneWindow(_ object: Any?) {
    guard let scene = object as? UIWindowScene else { return }
    if let current = window, current.windowScene === scene { return }
    let found = scene.windows.first(where: { $0.isKeyWindow })
      ?? (scene.delegate as? UIWindowSceneDelegate)?.window ?? nil
      ?? scene.windows.first
    if let found { window = found }
  }

  // MARK: - Thermal state bridge (2026-07-19, liquid glass governor)
  //
  // Streams ProcessInfo.thermalState to Dart (0 nominal / 1 fair / 2 serious /
  // 3 critical) so GPU-heavy cosmetics (the liquid-glass nav bar) can drop to
  // their classic material while the device is hot and come back when it
  // cools. Initial state is emitted on listen, changes via the system
  // notification.
  private final class ThermalStreamHandler: NSObject, FlutterStreamHandler {
    private var observer: NSObjectProtocol?

    private func rawState() -> Int {
      switch ProcessInfo.processInfo.thermalState {
      case .nominal: return 0
      case .fair: return 1
      case .serious: return 2
      case .critical: return 3
      @unknown default: return 0
      }
    }

    func onListen(
      withArguments arguments: Any?,
      eventSink events: @escaping FlutterEventSink
    ) -> FlutterError? {
      events(rawState())
      observer = NotificationCenter.default.addObserver(
        forName: ProcessInfo.thermalStateDidChangeNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        guard let self else { return }
        events(self.rawState())
      }
      return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
      if let observer {
        NotificationCenter.default.removeObserver(observer)
      }
      observer = nil
      return nil
    }
  }

  private var thermalStreamHandler: ThermalStreamHandler?

  // MARK: - In-app document reader (2026-07-29)
  //
  // Renders PDF pages with the SYSTEM engine (PDFKit) and hands Flutter PNG
  // bytes, so the reader UI is ours while parsing of an UNTRUSTED file stays in
  // the OS component Apple patches — we do not bundle a PDF engine into an E2EE
  // app. Rendering runs off the main thread; the page is drawn on white first
  // because PDF pages composite onto transparency.
  private let pdfRenderQueue = DispatchQueue(
    label: "com.secretly.pdf-render",
    qos: .userInitiated
  )

  // MARK: - Music tags (17.09.2026)
  //
  // Название и исполнитель песни. Библиотека тегов (Rust) на iPhone отключена,
  // и песни с iPhone уходили с именем файла вместо названия и без исполнителя,
  // а полученную песню нечем было подписать. Читает система (AVFoundation):
  // разбор чужого файла остаётся в системном компоненте, как у PDF. Dart:
  // `lib/media/music_tags.dart`.
  private func attachMusicTagsChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/music_tags",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "read" || call.method == "artwork" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
        let path = args["path"] as? String, !path.isEmpty
      else {
        result(FlutterError(code: "bad_args", message: "path is required", details: nil))
        return
      }
      if call.method == "artwork" {
        Task {
          let data = await SecretlyMusicTags.artwork(path: path)
          DispatchQueue.main.async {
            result(data.map { FlutterStandardTypedData(bytes: $0) })
          }
        }
        return
      }
      Task {
        let tags = await SecretlyMusicTags.read(path: path)
        DispatchQueue.main.async { result(tags) }
      }
    }
  }

  private func attachPdfChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/pdf",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      let args = call.arguments as? [String: Any]
      guard let path = args?["path"] as? String, !path.isEmpty else {
        result(FlutterError(code: "bad_args", message: "path is required", details: nil))
        return
      }
      switch call.method {
      case "pageCount":
        self.pdfRenderQueue.async {
          guard let doc = PDFDocument(url: URL(fileURLWithPath: path)) else {
            DispatchQueue.main.async {
              result(FlutterError(code: "pdf_open_failed", message: "not a readable pdf", details: nil))
            }
            return
          }
          // An encrypted PDF we cannot unlock has no renderable pages; report a
          // failure so Dart falls back to handing the file to another app.
          if doc.isLocked {
            DispatchQueue.main.async {
              result(FlutterError(code: "pdf_locked", message: "pdf is locked", details: nil))
            }
            return
          }
          let count = doc.pageCount
          DispatchQueue.main.async { result(count) }
        }

      case "renderPage":
        let index = (args?["index"] as? Int) ?? 0
        let targetWidth = min(max((args?["width"] as? Int) ?? 1080, 120), 4096)
        self.pdfRenderQueue.async {
          guard let doc = PDFDocument(url: URL(fileURLWithPath: path)),
                index >= 0, index < doc.pageCount,
                let page = doc.page(at: index)
          else {
            DispatchQueue.main.async {
              result(FlutterError(code: "pdf_render_failed", message: "page unavailable", details: nil))
            }
            return
          }
          let bounds = page.bounds(for: .mediaBox)
          guard bounds.width > 0, bounds.height > 0 else {
            DispatchQueue.main.async {
              result(FlutterError(code: "pdf_render_failed", message: "empty page", details: nil))
            }
            return
          }
          let scale = CGFloat(targetWidth) / bounds.width
          let pixelSize = CGSize(
            width: CGFloat(targetWidth),
            height: max(bounds.height * scale, 1)
          )
          let format = UIGraphicsImageRendererFormat()
          format.scale = 1
          format.opaque = true
          let image = UIGraphicsImageRenderer(size: pixelSize, format: format)
            .image { ctx in
              UIColor.white.setFill()
              ctx.fill(CGRect(origin: .zero, size: pixelSize))
              ctx.cgContext.translateBy(x: 0, y: pixelSize.height)
              ctx.cgContext.scaleBy(x: scale, y: -scale)
              page.draw(with: .mediaBox, to: ctx.cgContext)
            }
          guard let png = image.pngData() else {
            DispatchQueue.main.async {
              result(FlutterError(code: "pdf_render_failed", message: "encode failed", details: nil))
            }
            return
          }
          DispatchQueue.main.async { result(FlutterStandardTypedData(bytes: png)) }
        }

      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: - «Поделиться → Secretly» (media audit О8, 15.11.2026)
  //
  // Расширение `SecretlyShare` кладёт то, чем поделились, в общую папку
  // группы приложений: `ShareInbox/<id>/manifest.json` + файлы. Здесь папку
  // забираем — переносим файлы во временную папку приложения (общая группа
  // не должна копить чужие файлы) — и отдаём в Dart тем же событием, что
  // Android (`secretly/share_intents`: files[{path,name,mime}], text).
  // Забираем при подписке Dart, при каждом выходе на передний план и по
  // ссылке `secretly://share-inbox` от расширения.
  let shareInbox = ShareInboxStreamHandler()

  private func attachShareInboxChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterEventChannel(
      name: "secretly/share_intents",
      binaryMessenger: messenger
    ).setStreamHandler(shareInbox)
  }

  // MARK: - Background task for uploads (media audit О7, 15.11.2026)
  //
  // An upload in progress used to die the moment the app went to the
  // background: iOS suspends a backgrounded app within seconds. Dart asks for
  // a standard background task around each upload job, and iOS lets it finish
  // (usually up to ~30 s). On expiry the task is ended here, never leaked —
  // a leaked task gets the app killed.
  private var uploadBackgroundTasks: [Int: UIBackgroundTaskIdentifier] = [:]
  private var nextUploadBackgroundTaskKey = 1

  private func attachBackgroundTaskChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/background_task",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "begin":
        let key = self.nextUploadBackgroundTaskKey
        self.nextUploadBackgroundTaskKey += 1
        let id = UIApplication.shared.beginBackgroundTask(withName: "secretly.upload") {
          [weak self] in
          guard let self = self,
            let tid = self.uploadBackgroundTasks.removeValue(forKey: key)
          else { return }
          UIApplication.shared.endBackgroundTask(tid)
        }
        if id == .invalid {
          result(nil)
          return
        }
        self.uploadBackgroundTasks[key] = id
        result(key)
      case "end":
        if let key = call.arguments as? Int,
          let tid = self.uploadBackgroundTasks.removeValue(forKey: key)
        {
          UIApplication.shared.endBackgroundTask(tid)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Нативное окно оценки Apple (24.11.2026). Когда просить — решает
  /// Dart (app_review_prompt.dart); покажет ли система окно — решает Apple
  /// (не чаще трёх раз в год), поэтому ответ — только «попросили».
  private func attachAppReviewChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "secretly/app_review", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "request" else {
          result(FlutterMethodNotImplemented)
          return
        }
        DispatchQueue.main.async {
          let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
          guard let scene else {
            result(false)
            return
          }
          if #available(iOS 16.0, *) {
            AppStore.requestReview(in: scene)
          } else {
            SKStoreReviewController.requestReview(in: scene)
          }
          result(true)
        }
      }
  }

  /// Миниатюры галереи (скрепка, 25.11.2026). Плагин фототеки сжимал каждую
  /// в JPEG в главном потоке, а интерфейс Flutter живёт в нём же — первые
  /// секунды галерея дёргалась. Здесь главный поток только принимает готовую
  /// картинку, сжатие — в фоне.
  ///
  /// `thumb` {id, px, full}: full=false — быстрая, без сети; full=true —
  /// чёткая, при нужде из iCloud. Ответ {data, degraded} или nil.
  /// `prepare` {ids} — поднять снимки страницы одним запросом.
  private func attachGalleryThumbsChannel(_ messenger: FlutterBinaryMessenger) {
    let work = DispatchQueue(
      label: "secretly.gallery.thumbs", qos: .userInitiated, attributes: .concurrent)
    let assets = NSCache<NSString, PHAsset>()
    assets.countLimit = 2000
    let fetchOptions: () -> PHFetchOptions = {
      let o = PHFetchOptions()
      o.includeHiddenAssets = true
      o.includeAssetSourceTypes = [.typeUserLibrary, .typeCloudShared, .typeiTunesSynced]
      return o
    }
    FlutterMethodChannel(name: "secretly/gallery_thumbs", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        let args = call.arguments as? [String: Any]
        switch call.method {
        case "prepare":
          let ids = args?["ids"] as? [String] ?? []
          result(nil)
          work.async {
            let missing = ids.filter { assets.object(forKey: $0 as NSString) == nil }
            guard !missing.isEmpty else { return }
            PHAsset.fetchAssets(withLocalIdentifiers: missing, options: fetchOptions())
              .enumerateObjects { asset, _, _ in
                assets.setObject(asset, forKey: asset.localIdentifier as NSString)
              }
          }
        case "thumb":
          guard let id = args?["id"] as? String else {
            result(nil)
            return
          }
          let px = CGFloat((args?["px"] as? NSNumber)?.doubleValue ?? 320)
          let full = (args?["full"] as? NSNumber)?.boolValue ?? false
          work.async {
            let cached = assets.object(forKey: id as NSString)
            let found =
              cached
              ?? PHAsset.fetchAssets(withLocalIdentifiers: [id], options: fetchOptions())
              .firstObject
            guard let asset = found else {
              DispatchQueue.main.async { result(nil) }
              return
            }
            if cached == nil { assets.setObject(asset, forKey: id as NSString) }
            let options = PHImageRequestOptions()
            options.isSynchronous = false
            options.deliveryMode = full ? .highQualityFormat : .fastFormat
            options.resizeMode = .fast
            options.isNetworkAccessAllowed = full
            var replied = false
            PHImageManager.default().requestImage(
              for: asset, targetSize: CGSize(width: px, height: px),
              contentMode: .aspectFill, options: options
            ) { image, info in
              // Главный поток: один ответ, тяжёлое — в фон.
              if replied { return }
              replied = true
              guard let image else {
                result(nil)
                return
              }
              let side = min(image.size.width, image.size.height) * image.scale
              let small =
                side < px * 0.8
                && CGFloat(min(asset.pixelWidth, asset.pixelHeight)) > side
              let degraded =
                small || (info?[PHImageResultIsDegradedKey] as? NSNumber)?.boolValue ?? false
              work.async {
                let data = image.jpegData(compressionQuality: 0.8)
                DispatchQueue.main.async {
                  guard let data else {
                    result(nil)
                    return
                  }
                  result([
                    "data": FlutterStandardTypedData(bytes: data),
                    "degraded": degraded,
                  ])
                }
              }
            }
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }

  /// Словари проверки орфографии iPhone (вида «ru_RU», «en»). Движок
  /// Flutter молча пропускает язык, которого нет в этом списке, — поле
  /// ввода подбирает по нему точную запись (24.11.2026).
  private func attachSpellLanguagesChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "secretly/spell_languages", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        switch call.method {
        case "available":
          result(UITextChecker.availableLanguages)
        // Где ошибки, БЕЗ подбора вариантов: варианты и есть вся цена
        // (замер 25.11.2026: 2 000 знаков на русском у украинского словаря —
        // 1,07 с с вариантами, 5 мс без них, и так на каждую букву).
        case "check":
          guard let args = call.arguments as? [String: Any],
            let text = args["text"] as? String,
            let language = args["language"] as? String
          else {
            result(nil)
            return
          }
          let length = (text as NSString).length
          let whole = NSRange(location: 0, length: length)
          let checker = UITextChecker()
          var flat: [Int] = []
          var from = 0
          while from < length {
            let r = checker.rangeOfMisspelledWord(
              in: text, range: whole, startingAt: from, wrap: false, language: language)
            if r.location == NSNotFound || r.length == 0 { break }
            flat.append(r.location)
            flat.append(r.location + r.length)
            from = r.location + r.length
          }
          result(flat)
        case "guesses":
          guard let args = call.arguments as? [String: Any],
            let word = args["word"] as? String,
            let language = args["language"] as? String
          else {
            result(nil)
            return
          }
          let range = NSRange(location: 0, length: (word as NSString).length)
          let found =
            UITextChecker().guesses(forWordRange: range, in: word, language: language) ?? []
          result(Array(found.prefix(5)))
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }

  // Расшифровка голосовых распознаванием Apple НА ТЕЛЕФОНЕ (29.11.2026).
  // Звук не уходит никуда: у старого пути requiresOnDeviceRecognition, у
  // нового (iOS 26, SpeechAnalyzer) — только локальная модель. Если язык не
  // поддержан или распознавание отказало — Dart расшифрует сам (Whisper).
  private func attachSpeechTranscribeChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "secretly/speech_transcribe", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        let args = call.arguments as? [String: Any]
        let language = (args?["language"] as? String) ?? ""
        switch call.method {
        case "supports":
          // 🔴 Отклик приходит с фонового потока: в Flutter — только с
          // главного, иначе проверка изоляции Swift роняет приложение.
          SecretlySpeech.supports(language: language) { ok in
            DispatchQueue.main.async { result(ok) }
          }
        case "transcribe":
          guard let path = args?["path"] as? String, !language.isEmpty else {
            result(nil)
            return
          }
          SecretlySpeech.transcribe(path: path, language: language) { value in
            DispatchQueue.main.async { result(value) }
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }

  // Проба нагрева (24.11.2026): одна точка для журнала нагрева проверочных
  // сборок (HeatLog). Только чтение состояния — ничего не меняет.
  private func attachHeatProbeChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "secretly/heat_probe", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "sample" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        var usage = rusage()
        getrusage(RUSAGE_SELF, &usage)
        let cpuMs =
          Int(usage.ru_utime.tv_sec) * 1000 + Int(usage.ru_utime.tv_usec) / 1000
          + Int(usage.ru_stime.tv_sec) * 1000 + Int(usage.ru_stime.tv_usec) / 1000
        let thermal: Int
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: thermal = 0
        case .fair: thermal = 1
        case .serious: thermal = 2
        case .critical: thermal = 3
        @unknown default: thermal = 0
        }
        result([
          "thermal": thermal,
          "battery": Double(device.batteryLevel),
          "charging": device.batteryState == .charging || device.batteryState == .full,
          "cpuMs": cpuMs,
          "lowPower": ProcessInfo.processInfo.isLowPowerModeEnabled,
          "brightness": Double(UIScreen.main.brightness),
        ])
      }
  }

  private func attachThermalStateChannel(_ messenger: FlutterBinaryMessenger) {
    let handler = ThermalStreamHandler()
    thermalStreamHandler = handler
    FlutterEventChannel(
      name: "secretly/thermal_state",
      binaryMessenger: messenger
    ).setStreamHandler(handler)
  }

  // MARK: - NSE config bridge (2026-07-17, delivery-wake NSE)
  //
  // Mirrors the identity/config the Notification Service Extension needs into
  // the shared App Group so it can authenticate GET /v1/pending in the
  // background. The extension reads these keys (see SecretlyNSE); it never
  // touches flutter_secure_storage's keychain layout directly.
  //
  // 🔴 Б1 (23.10.2026): the signing seed moved from the App-Group
  // UserDefaults (a plain plist on disk, included in device backups) into the
  // keychain, shared with the NSE through the App Group access group, with
  // `AfterFirstUnlockThisDeviceOnly` — never migrated by a backup. Since С-2
  // this key also signs handshakes, so a leak would let someone impersonate
  // this device; the keychain is where it belongs.
  //
  // Migration without a gap in background delivery: the defaults copy is
  // removed ONLY after the keychain write succeeds, and the NSE reads the
  // keychain first and the defaults second (the window between an update and
  // the first launch of the new app). A failed keychain write falls back to
  // the old behaviour instead of leaving the NSE blind.
  private enum NseIdentityKeychain {
    static let service = "com.secretly.messenger.nse.identity"
    static let accessGroup = "group.com.secretly.messenger"

    private static var base: [String: Any] {
      [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccessGroup as String: accessGroup,
      ]
    }

    /// One item, bound to the current device id: stale seeds of earlier
    /// device ids (re-link, reinstall) are removed on every write.
    static func store(seedB64: String, deviceId: String) -> Bool {
      guard !seedB64.isEmpty, !deviceId.isEmpty,
        let data = seedB64.data(using: .utf8)
      else { return false }
      SecItemDelete(base as CFDictionary)
      var add = base
      add[kSecAttrAccount as String] = deviceId
      add[kSecValueData as String] = data
      add[kSecAttrAccessible as String] =
        kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
      return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }

    static func clear() {
      SecItemDelete(base as CFDictionary)
    }
  }

  private func attachNseConfigChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/nse_config",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      let defaults = UserDefaults(suiteName: "group.com.secretly.messenger")
      switch call.method {
      case "sync":
        guard let args = call.arguments as? [String: Any] else {
          result(false)
          return
        }
        defaults?.set(args["device_id"] as? String ?? "", forKey: "nse_device_id")
        defaults?.set(args["profile_id"] as? String ?? "", forKey: "nse_profile_id")
        defaults?.set(args["base_url"] as? String ?? "", forKey: "nse_base_url")
        let seedB64 = args["identity_seed_b64"] as? String ?? ""
        let deviceId = args["device_id"] as? String ?? ""
        if seedB64.isEmpty {
          // Signed out / no identity: nothing may linger in either store.
          NseIdentityKeychain.clear()
          defaults?.removeObject(forKey: "nse_identity_seed_b64")
        } else if NseIdentityKeychain.store(seedB64: seedB64, deviceId: deviceId) {
          defaults?.removeObject(forKey: "nse_identity_seed_b64")
        } else {
          // Keychain unavailable (locked before first unlock, I/O error):
          // keep the NSE working exactly as before; the next sync retries.
          defaults?.set(seedB64, forKey: "nse_identity_seed_b64")
        }
        if let seq = args["next_seq"] as? Int {
          defaults?.set(seq, forKey: "nse_next_seq")
        }
        result(true)
      case "updateCursor":
        // The app advanced its delivery cursor — keep the NSE's from_seq fresh
        // so it doesn't re-fetch already-applied rows.
        if let seq = (call.arguments as? [String: Any])?["next_seq"] as? Int {
          defaults?.set(seq, forKey: "nse_next_seq")
        }
        result(true)
      case "clearBadgeHint":
        defaults?.set(0, forKey: "nse_badge_hint")
        result(true)
      case "readStaged":
        // Return the staged NDJSON lines and clear the file. The app imports
        // them into its quarantine store on launch/resume.
        guard
          let dir = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.secretly.messenger")
        else {
          result(nil)
          return
        }
        let fileURL = dir.appendingPathComponent("nse_staged_inbox.jsonl")
        let contents = (try? String(contentsOf: fileURL, encoding: .utf8))
        try? FileManager.default.removeItem(at: fileURL)
        result(contents)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: - Delivery reliability diagnostics (2026-07-16, delivery-wake audit)
  //
  // Read-only status of the iOS settings that silently degrade message
  // delivery (Background App Refresh off, Low Power Mode, notifications
  // denied) + a deep link into this app's Settings page. Nothing is toggled
  // programmatically — iOS only allows user-driven changes.
  // MARK: - SEC-11: содержимое экрана

  /// 🔴 НА iOS СНИМОК ЭКРАНА ЗАПРЕТИТЬ НЕЛЬЗЯ — такого механизма у системы
  /// просто нет, в отличие от `FLAG_SECURE` на Android. Закрыть можно ровно
  /// одно: карточку приложения в переключателе, куда система сама снимает
  /// экран при уходе в фон.
  ///
  /// Поэтому текст настройки на iOS говорит про переключатель приложений, а не
  /// про скриншоты. Обещать здесь защиту от снимков значило бы соврать, а
  /// неверное обещание в мессенджере опаснее отсутствующей функции: человек
  /// станет вести себя смелее, чем позволяет действительность.
  private func attachScreenPrivacyChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/screen_privacy",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "setEnabled" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let args = call.arguments as? [String: Any]
      let enabled = (args?["enabled"] as? Bool) ?? false
      self?.screenPrivacyEnabled = enabled
      if !enabled {
        self?.hideScreenPrivacyCover()
      }
      result(true)
    }
  }

  /// Заслонка ставится на `willResignActive`, а НЕ на `didEnterBackground`:
  /// системный снимок для переключателя делается раньше, чем приложение уходит
  /// в фон, и на позднем событии карточка успела бы сняться с содержимым.
  ///
  /// Тот же обработчик срабатывает на шторке управления и на входящем звонке —
  /// заслонка мелькнёт. Это дешевле, чем не закрыть карточку.
  private func showScreenPrivacyCover() {
    guard screenPrivacyEnabled, let host = window, screenPrivacyCover == nil else {
      return
    }
    let cover = UIView(frame: host.bounds)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.backgroundColor = UIColor.systemBackground
    let logo = UIImageView(image: UIImage(named: "AppIcon"))
    logo.contentMode = .scaleAspectFit
    logo.translatesAutoresizingMaskIntoConstraints = false
    cover.addSubview(logo)
    NSLayoutConstraint.activate([
      logo.centerXAnchor.constraint(equalTo: cover.centerXAnchor),
      logo.centerYAnchor.constraint(equalTo: cover.centerYAnchor),
      logo.widthAnchor.constraint(equalToConstant: 96),
      logo.heightAnchor.constraint(equalToConstant: 96),
    ])
    host.addSubview(cover)
    screenPrivacyCover = cover
  }

  private func hideScreenPrivacyCover() {
    screenPrivacyCover?.removeFromSuperview()
    screenPrivacyCover = nil
  }

  override func applicationWillResignActive(_ application: UIApplication) {
    nativePictureInPictureBridge.noteWillResignActive()
    showScreenPrivacyCover()
    super.applicationWillResignActive(application)
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    hideScreenPrivacyCover()
    super.applicationDidBecomeActive(application)
  }

  private func attachReliabilityChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/reliability",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "getStatus":
        let backgroundRefresh: String
        switch UIApplication.shared.backgroundRefreshStatus {
        case .available: backgroundRefresh = "available"
        case .denied: backgroundRefresh = "denied"
        case .restricted: backgroundRefresh = "restricted"
        @unknown default: backgroundRefresh = "unknown"
        }
        let lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        UNUserNotificationCenter.current().getNotificationSettings { settings in
          let notificationsEnabled = settings.authorizationStatus == .authorized
            || settings.authorizationStatus == .provisional
          DispatchQueue.main.async {
            result([
              "backgroundRefresh": backgroundRefresh,
              "lowPowerMode": lowPower,
              "notificationsEnabled": notificationsEnabled,
            ])
          }
        }
      case "openAppSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url, options: [:]) { ok in
            result(ok)
          }
        } else {
          result(false)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: - Sticker AI cutout (on-device Vision subject mask, iOS 17+)

  private func attachStickerAiChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/sticker_ai",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "segment":
        guard let path = (call.arguments as? [String: Any])?["path"] as? String,
          !path.isEmpty
        else {
          result(FlutterError(code: "bad_args", message: "path required", details: nil))
          return
        }
        if #available(iOS 17.0, *) {
          // Vision is heavy — run off the main thread. Returns one full-frame
          // masked PNG path per detected subject instance.
          DispatchQueue.global(qos: .userInitiated).async {
            let paths = self?.stickerSegment(imagePath: path) ?? []
            DispatchQueue.main.async { result(paths) }
          }
        } else {
          // iOS < 17 has no foreground-instance mask; Dart keeps the original.
          result([String]())
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Detect every subject in the image at `imagePath` using Vision's on-device
  /// foreground-instance mask (fully on-device). Returns one **full-frame**
  /// masked PNG path per subject instance (that subject visible, the rest
  /// transparent, aligned to the source) — empty on failure. The editor lets
  /// the user pick which subjects to keep.
  @available(iOS 17.0, *)
  private func stickerSegment(imagePath: String) -> [String] {
    guard let image = UIImage(contentsOfFile: imagePath) else { return [] }
    // Normalise orientation so Vision sees upright pixels.
    let renderer = UIGraphicsImageRenderer(size: image.size)
    let normalized = renderer.image { _ in
      image.draw(in: CGRect(origin: .zero, size: image.size))
    }
    guard let cg = normalized.cgImage else { return [] }
    let request = VNGenerateForegroundInstanceMaskRequest()
    let handler = VNImageRequestHandler(cgImage: cg, orientation: .up, options: [:])
    do {
      try handler.perform([request])
      guard let observation = request.results?.first else { return [] }
      let context = CIContext(options: nil)
      let stamp = Int(Date().timeIntervalSince1970 * 1000)
      var paths: [String] = []
      var index = 0
      for instance in observation.allInstances {
        index += 1
        do {
          let masked = try observation.generateMaskedImage(
            ofInstances: IndexSet(integer: instance),
            from: handler,
            croppedToInstancesExtent: false
          )
          let ciImage = CIImage(cvPixelBuffer: masked)
          guard let outCg = context.createCGImage(ciImage, from: ciImage.extent),
            let png = UIImage(cgImage: outCg).pngData()
          else { continue }
          let outPath = (NSTemporaryDirectory() as NSString)
            .appendingPathComponent("sticker_subj_\(index)_\(stamp).png")
          try png.write(to: URL(fileURLWithPath: outPath))
          paths.append(outPath)
        } catch {
          continue
        }
      }
      return paths
    } catch {
      os_log(
        "sticker segment failed: %{public}@", log: slyDiagLog, type: .error,
        String(describing: error))
      return []
    }
  }

  // MARK: - Alternate app icons (premium feature #4)

  private func attachAppIconChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "secretly/app_icon",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "supportsAlternateIcons":
        result(UIApplication.shared.supportsAlternateIcons)
      case "getAlternateIconName":
        result(UIApplication.shared.alternateIconName)
      case "setAlternateIcon":
        guard UIApplication.shared.supportsAlternateIcons else {
          result(false)
          return
        }
        // A nil/empty name reverts to the primary (default) app icon.
        let rawName = (call.arguments as? [String: Any])?["name"] as? String
        let name = (rawName?.isEmpty ?? true) ? nil : rawName
        UIApplication.shared.setAlternateIconName(name) { error in
          if let error = error {
            os_log(
              "alt-icon set failed: %{public}@",
              log: slyDiagLog, type: .error, error.localizedDescription
            )
          }
          DispatchQueue.main.async { result(error == nil) }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: - PKPushRegistryDelegate

  func pushRegistry(
    _ registry: PKPushRegistry,
    didUpdate pushCredentials: PKPushCredentials,
    for type: PKPushType
  ) {
    guard type == .voIP else { return }
    let tokenData = pushCredentials.token
    let tokenHex = tokenData.map { String(format: "%02x", $0) }.joined()
    os_log(
      "event=voip_push.token_updated len=%d",
      log: slyDiagLog, type: .info,
      tokenHex.count
    )
    UserDefaults.standard.set(tokenHex, forKey: "secretly_voip_push_token")
  }

  func pushRegistry(
    _ registry: PKPushRegistry,
    didReceiveIncomingPushWith payload: PKPushPayload,
    for type: PKPushType,
    completion: @escaping () -> Void
  ) {
    // ── Apple VoIP push contract (iOS 13+) ────────────────────────────────
    // Every PKPushTypeVoIP push MUST result in CXProvider.reportNewIncomingCall
    // BEFORE the `completion` handler returns. If we silently early-return
    // (filter mismatch, stale push, parse error), iOS treats the app as
    // "abusing" the VoIP entitlement: it terminates the process, then
    // progressively throttles the token, and eventually stops delivering
    // VoIP pushes entirely until reinstall. Symptom in the field: «calls
    // stopped arriving on iOS».
    //
    // The fix: every rejection path goes through `reportRejectedVoipPush`,
    // which (1) reports a synthetic incoming call so the contract is
    // satisfied, then (2) immediately reports it ended with `.failed`.
    // Done within the same run-loop tick, CallKit dismisses the call
    // before any UI is rendered — so the user sees nothing, the token
    // stays alive, and the next legit push rings normally.
    guard type == .voIP else {
      nativeCallBridge.reportRejectedVoipPush(peerName: "Secretly", isVideo: false, reason: "wrong_type")
      completion()
      return
    }
    let data = payload.dictionaryPayload
    let wakeKind = ((data["wake_kind"] as? String) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let action = ((data["action"] as? String) ?? (data["call_action"] as? String) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
    let displayMode = ((data["display_mode"] as? String) ?? (data["displayMode"] as? String) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
    let payloadPeerName = ((data["peer_name"] as? String) ?? (data["peerName"] as? String) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let payloadIsVideo = (data["is_video"] as? Bool) ?? ((data["is_video"] as? String)?.lowercased() == "true") ?? false
    if !wakeKind.isEmpty && wakeKind != "call_invite_v1" {
      os_log(
        "event=voip_push.ignored_non_invite wakeKind=%{public}@ action=%{public}@ displayMode=%{public}@",
        log: slyDiagLog, type: .info,
        wakeKind, action, displayMode
      )
      nativeCallBridge.reportRejectedVoipPush(
        peerName: payloadPeerName.isEmpty ? "Secretly" : payloadPeerName,
        isVideo: payloadIsVideo,
        reason: "wrong_wake_kind"
      )
      completion()
      return
    }
    if wakeKind == "call_invite_v1" &&
      ((!action.isEmpty && action != "invite") || (!displayMode.isEmpty && displayMode != "incoming")) {
      os_log(
        "event=voip_push.ignored_non_invite action=%{public}@ displayMode=%{public}@",
        log: slyDiagLog, type: .info,
        action, displayMode
      )
      nativeCallBridge.reportRejectedVoipPush(
        peerName: payloadPeerName.isEmpty ? "Secretly" : payloadPeerName,
        isVideo: payloadIsVideo,
        reason: "wrong_action_or_display_mode"
      )
      completion()
      return
    }
    let callId = ((data["call_id"] as? String) ?? (data["callId"] as? String) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let callAttemptId = ((data["call_attempt_id"] as? String) ?? (data["callAttemptId"] as? String) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let peerName = payloadPeerName
    let isVideo = payloadIsVideo

    os_log(
      "event=voip_push.incoming_call callId=%{public}@ isVideo=%d",
      log: slyDiagLog, type: .info,
      String(callId.prefix(8)), isVideo ? 1 : 0
    )

    // Parse creation timestamp for stale-call detection (added by relay Phase 4).
    // Accept both string and numeric encodings — earlier relay builds shipped
    // it as a string, newer ones occasionally use a JSON number.
    let createdAtMsRaw = (data["created_at_ms"] as? String) ?? ""
    var createdAtMs = Int64(createdAtMsRaw) ?? 0
    if createdAtMs == 0, let numeric = data["created_at_ms"] as? NSNumber {
      createdAtMs = numeric.int64Value
    }

    // CallKit REQUIRES reportNewIncomingCall before the completion handler.
    // This wakes the app from a killed state and shows the native call UI.
    // Post-report stale validation (which always reports first, then ends
    // the call if stale) is handled inside reportVoipIncomingCall — so this
    // path is always contract-compliant.
    nativeCallBridge.reportVoipIncomingCall(
      callId: callId.isEmpty ? UUID().uuidString : callId,
      callAttemptId: callAttemptId,
      peerName: peerName.isEmpty ? secretlyLocalized("call_unknown", "Secretly") : peerName,
      isVideo: isVideo,
      createdAtMs: createdAtMs
    )
    completion()
  }

  func pushRegistry(
    _ registry: PKPushRegistry,
    didInvalidatePushTokenFor type: PKPushType
  ) {
    guard type == .voIP else { return }
    UserDefaults.standard.removeObject(forKey: "secretly_voip_push_token")
    os_log("event=voip_push.token_invalidated", log: slyDiagLog, type: .info)
  }

  // 🔴 ЗВОНОК С ЗАБЛОКИРОВАННОГО iPhone ОБРЫВАЛА САМА iOS (30.11.2026).
  //
  // Журнал iPhone (сборка 819): приложение, разбуженное пушем или VoIP-пушем
  // при заблокированном экране, не может прочитать архив восстановления
  // состояния UIKit (файл `data.data` закрыт до разблокировки) и пишет
  // «Application could not restore state when launched in background while
  // locked … terminating app». Так два запуска по пушу закончились через
  // 0,3 с, а третий — уже с принятым в CallKit звонком — UIKit завершил через
  // 16 с, когда пришёл следующий пуш. Android при этом продолжал «звонить».
  //
  // Архив заводит FlutterAppDelegate: он отвечает YES на сохранение и
  // восстановление состояния. Само восстановление нам не нужно (во Flutter
  // нет ни одного restorationScopeId), поэтому отказываемся от него, а старый
  // архив удаляем, как только данные доступны (после разблокировки).
  override func application(
    _ application: UIApplication,
    shouldSaveSecureApplicationState coder: NSCoder
  ) -> Bool {
    false
  }

  override func application(
    _ application: UIApplication,
    shouldRestoreSecureApplicationState coder: NSCoder
  ) -> Bool {
    false
  }

  override func application(
    _ application: UIApplication,
    shouldRestoreApplicationState coder: NSCoder
  ) -> Bool {
    false
  }

  /// Удаляет архив восстановления состояния UIKit (см. выше). Пока телефон
  /// заблокирован, файл закрыт — тогда ничего не делаем и повторяем по
  /// `protectedDataDidBecomeAvailable`.
  private func dropLegacyStateRestorationArchive() {
    guard UIApplication.shared.isProtectedDataAvailable else { return }
    let fm = FileManager.default
    guard let library = fm.urls(for: .libraryDirectory, in: .userDomainMask).first else {
      return
    }
    let bundleId = Bundle.main.bundleIdentifier ?? "com.secretly.messenger"
    let dir = library
      .appendingPathComponent("Saved Application State", isDirectory: true)
      .appendingPathComponent("\(bundleId).savedState", isDirectory: true)
    guard fm.fileExists(atPath: dir.path) else { return }
    do {
      try fm.removeItem(at: dir)
      os_log("event=state_restore.archive_removed", log: slyDiagLog, type: .default)
    } catch {
      os_log(
        "event=state_restore.archive_remove_failed err=%{public}@",
        log: slyDiagLog, type: .error,
        error.localizedDescription
      )
    }
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    nativePushDiagnosticsBridge.recordApnsToken(deviceToken)
    if firebaseConfigured {
      Messaging.messaging().apnsToken = deviceToken
    }
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    nativePushDiagnosticsBridge.recordApnsRegistrationFailure(error)
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let userInfo = notification.request.content.userInfo
    let typ = (userInfo["type"] as? String) ?? ""
    os_log("event=notif.will_present type=%{public}@", log: slyDiagLog, type: .info, typ)
    // Suppress message notification banners while a call is active (any phase).
    // Call notifications (type="incoming_call") still go through.
    if nativeCallBridge.isCallActive && typ != "incoming_call" {
      completionHandler([])
      return
    }
    // 27.11.2026: баннер беседы, которая сейчас открыта, не показываем — как
    // в Telegram; сообщение и так появится в чате. Только показ: данные пуша
    // и разбор почты это не трогает.
    if typ != "incoming_call", Thread.isMainThread,
       let active = NativeMessageNotificationBridge.activeConvoId,
       UIApplication.shared.applicationState == .active {
      let content = notification.request.content
      let convo = (userInfo["convo_id"] as? String) ?? ""
      if content.threadIdentifier == active || convo == active {
        completionHandler([])
        return
      }
    }
    // 27.11.2026 (владелец: двойное уведомление в открытом приложении). Пуш
    // о сообщении, пока приложение на экране: всплывает внутренний баннер, а
    // системный — без баннера и звука, только в списке (не теряется, если
    // внутренний не успел). Звонки и уведомления самого приложения — как были.
    if (userInfo["wake_kind"] as? String) == "chat_message_v1", Thread.isMainThread,
       UIApplication.shared.applicationState == .active {
      if #available(iOS 14.0, *) {
        completionHandler([.list, .badge])
      } else {
        completionHandler([.badge])
      }
      return
    }
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .list, .sound, .badge])
      return
    }
    completionHandler([.alert, .sound, .badge])
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let userInfo = response.notification.request.content.userInfo
    let convoId = (userInfo["convo_id"] as? String) ?? ""
    let convoPfx = String(convoId.replacingOccurrences(of: "-", with: "").prefix(8))
    os_log("event=notif.opened convo=%{public}@", log: slyDiagLog, type: .info, convoPfx)
    if !nativeMessageActionsBridge.handleNotificationResponse(response) {
      nativeNotificationBridge.handleNotificationResponse(response)
    }
    super.userNotificationCenter(center, didReceive: response, withCompletionHandler: completionHandler)
  }

  private func configureFirebaseIfAvailable() {
    if FirebaseApp.app() != nil {
      firebaseConfigured = true
      return
    }
    guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else {
      return
    }
    FirebaseApp.configure()
    firebaseConfigured = true
  }

  private func attachNativeBridges(_ registry: FlutterPluginRegistry) {
    if let messageNotificationRegistrar = registry.registrar(forPlugin: "SecretlyNativeMessageNotificationBridge") {
      nativeMessageNotificationBridge.attach(to: messageNotificationRegistrar.messenger())
    }
    if let notificationRegistrar = registry.registrar(forPlugin: "SecretlyNativeNotificationBridge") {
      nativeNotificationBridge.attach(to: notificationRegistrar.messenger())
    }
    if let messageActionsRegistrar = registry.registrar(forPlugin: "SecretlyNativeMessageActionsBridge") {
      nativeMessageActionsBridge.attach(to: messageActionsRegistrar.messenger())
    }
    if let pushDiagnosticsRegistrar = registry.registrar(forPlugin: "SecretlyNativePushDiagnosticsBridge") {
      nativePushDiagnosticsBridge.attach(to: pushDiagnosticsRegistrar.messenger())
    }
    if let callLogRegistrar = registry.registrar(forPlugin: "SecretlyNativeCallLogBridge") {
      nativeCallLogBridge.attach(to: callLogRegistrar.messenger())
    }
    if let mediaRegistrar = registry.registrar(forPlugin: "SecretlyNativeMediaBridge") {
      nativeMediaBridge.attach(to: mediaRegistrar.messenger())
    }
    if let callRegistrar = registry.registrar(forPlugin: "SecretlyNativeCallBridge") {
      nativeCallBridge.attach(to: callRegistrar.messenger())
    }
    if let networkPathRegistrar = registry.registrar(forPlugin: "SecretlyNativeNetworkPathBridge") {
      nativeNetworkPathBridge.attach(to: networkPathRegistrar.messenger())
    }
    if let clipboardRegistrar = registry.registrar(forPlugin: "SecretlyNativeClipboardMediaBridge") {
      nativeClipboardMediaBridge.attach(to: clipboardRegistrar.messenger())
    }
    if let fileOpenRegistrar = registry.registrar(forPlugin: "SecretlyNativeFileOpenBridge") {
      nativeFileOpenBridge.attach(to: fileOpenRegistrar.messenger())
    }
    if let pipRegistrar = registry.registrar(forPlugin: "SecretlyNativePictureInPictureBridge") {
      nativePictureInPictureBridge.attach(
        to: pipRegistrar.messenger(),
        hostViewControllerProvider: { [weak self] in
          self?.window?.rootViewController
        }
      )
    }
  }
}

private final class NativeNetworkPathBridge: NSObject, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  private var monitor: NWPathMonitor?
  private let queue = DispatchQueue(label: "secretly.network_path")

  func attach(to messenger: FlutterBinaryMessenger) {
    let eventChannel = FlutterEventChannel(
      name: "secretly/network_path",
      binaryMessenger: messenger
    )
    eventChannel.setStreamHandler(self)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    eventSink = events
    startMonitor()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stopMonitor()
    eventSink = nil
    return nil
  }

  private func startMonitor() {
    stopMonitor()
    let monitor = NWPathMonitor()
    self.monitor = monitor
    monitor.pathUpdateHandler = { [weak self] path in
      self?.emit(path: path)
    }
    monitor.start(queue: queue)
    emit(path: monitor.currentPath)
  }

  private func stopMonitor() {
    monitor?.cancel()
    monitor = nil
  }

  private func emit(path: NWPath) {
    let payload = payload(for: path)
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(payload)
    }
  }

  private func payload(for path: NWPath) -> [String: Any] {
    var transports: [String] = []
    if path.usesInterfaceType(.wifi) {
      transports.append("wifi")
    }
    if path.usesInterfaceType(.cellular) {
      transports.append("cellular")
    }
    if path.usesInterfaceType(.wiredEthernet) {
      transports.append("wired")
    }
    if path.usesInterfaceType(.other) {
      transports.append("other")
    }
    if path.status == .satisfied, transports.isEmpty {
      transports.append("other")
    }
    let available = path.status == .satisfied
    let sortedTransports = transports.sorted()
    let status: String
    switch path.status {
    case .satisfied:
      status = "satisfied"
    case .unsatisfied:
      status = "unsatisfied"
    case .requiresConnection:
      status = "requiresConnection"
    @unknown default:
      status = "unknown"
    }
    // F9 (2026-05-16, A3): include the concrete interface identifiers and
    // gateway endpoints so Wi-Fi-A → Wi-Fi-B and cellular handovers that
    // swap the underlying interface or default gateway produce a different
    // signature. Without this, both networks collapse to
    // `wifi|unmetered|...` and the Flutter recovery handler never sees
    // `forcePathChanged=true`. Gateway debug strings include the gateway IP
    // which differs between most networks (gateways API is iOS 14+; we
    // fall back to the interface tokens on iOS 13).
    let interfaceTokens = path.availableInterfaces
      .map { "\($0.name)#\($0.index)" }
      .sorted()
    let gatewayToken: String
    if #available(iOS 14.0, *) {
      gatewayToken = path.gateways
        .map { String(describing: $0) }
        .sorted()
        .joined(separator: ",")
    } else {
      gatewayToken = ""
    }
    let signature = [
      sortedTransports.joined(separator: "+"),
      path.isExpensive ? "expensive" : "unmetered",
      path.isConstrained ? "constrained" : "unconstrained",
      "status=\(status)",
      "if=\(interfaceTokens.joined(separator: ","))",
      "gw=\(gatewayToken)",
    ].joined(separator: "|")
    return [
      "available": available,
      "transports": sortedTransports,
      "expensive": path.isExpensive,
      "constrained": path.isConstrained,
      "signature": signature,
    ]
  }
}

// MARK: - Picture-in-Picture bridge
//
// Provides iOS parity with `AndroidPictureInPicture` for the Flutter side via
// the `secretly/picture_in_picture` MethodChannel. Implements the iOS 15+
// `AVPictureInPictureVideoCallViewController` API path: when a video call is
// active, the bridge mounts an invisible 1×1 host controller in the Flutter
// window. When the user backgrounds the app, iOS automatically activates PiP
// and displays the host view inside a floating system window. Audio continues
// uninterrupted via CallKit + AVAudioSession.
//
// The PiP content is a lightweight placeholder UI (peer-name label + call-active
// indicator). True WebRTC remote-track frame piping into the PiP layer would
// require deeper integration with flutter_webrtc's iOS RTCVideoTrack — this
// bridge is structured so the placeholder UIView can be swapped for an
// RTCMTLVideoView whenever the upstream plugin exposes the track reference.

private final class NativePictureInPictureBridge: NSObject {
  private var methodChannel: FlutterMethodChannel?
  private var hostProvider: (() -> UIViewController?)?
  private var enabled = false
  private var configuredPeerName: String = ""
  // iOS 15+ only — guarded by availability checks at every call site that
  // touches AVPictureInPicture* types. We hold these as `Any?` so the type
  // is erased and the bridge compiles on older minimum-deployment targets.
  private var pipController: Any?
  private var pipContentVC: UIViewController?
  /// Невидимый вид-источник: от него система «вылетает» окном PiP. Отдельно
  /// от содержимого — иначе его прозрачность становится прозрачностью окна.
  private var pipSourceView: UIView?
  private var placeholderTitleLabel: UILabel?
  private var placeholderSubtitleLabel: UILabel?

  func attach(
    to messenger: FlutterBinaryMessenger,
    hostViewControllerProvider: @escaping () -> UIViewController?
  ) {
    self.hostProvider = hostViewControllerProvider
    let channel = FlutterMethodChannel(
      name: "secretly/picture_in_picture",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
    self.methodChannel = channel
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(isSupportedNative())

    // 13.12.2026: может ли камера снимать при свёрнутом видеозвонке (окно PiP,
    // домашний экран). Да — приложение не выключает свою видеодорожку при
    // уходе в фон, собеседник продолжает видеть живую картинку.
    case "isCameraInBackgroundSupported":
      result(Self.cameraInBackgroundSupported)

    case "setAutoEnterEnabled":
      let args = call.arguments as? [String: Any] ?? [:]
      let wantsEnabled = (args["enabled"] as? Bool) ?? false
      let peerName = (args["peerName"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      DispatchQueue.main.async { [weak self] in
        guard let self = self else { result(false); return }
        if wantsEnabled {
          let ok = self.configure(peerName: peerName)
          result(ok)
        } else {
          self.teardown()
          result(true)
        }
      }

    case "enter":
      DispatchQueue.main.async { [weak self] in
        guard let self = self else { result(false); return }
        result(self.enterPiP())
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static let cameraInBackgroundSupported: Bool = {
    if #available(iOS 16.0, *) {
      return AVCaptureSession().isMultitaskingCameraAccessSupported
    }
    return false
  }()

  private func isSupportedNative() -> Bool {
    if #available(iOS 15.0, *) {
      return AVPictureInPictureController.isPictureInPictureSupported()
    }
    return false
  }

  @discardableResult
  private func configure(peerName: String) -> Bool {
    guard #available(iOS 15.0, *),
          AVPictureInPictureController.isPictureInPictureSupported(),
          let host = hostProvider?() else {
      secretlyPipBreadcrumb("configure_no_host_or_unsupported")
      return false
    }

    let displayName = peerName.isEmpty
      ? secretlyLocalized("call_unknown", "Secretly")
      : peerName
    configuredPeerName = displayName

    // If already configured, just refresh the labels and bail.
    if let titleLabel = placeholderTitleLabel {
      titleLabel.text = displayName
      placeholderSubtitleLabel?.text = secretlyLocalized(
        "call_pip_active",
        "Call in progress — tap to return"
      )
      enabled = true
      return true
    }

    let contentVC = AVPictureInPictureVideoCallViewController()
    contentVC.preferredContentSize = CGSize(width: 360, height: 640)
    contentVC.view.backgroundColor = UIColor(
      red: 0.04, green: 0.18, blue: 0.10, alpha: 1.0
    )

    let stack = UIStackView()
    stack.axis = .vertical
    stack.alignment = .center
    stack.distribution = .equalCentering
    stack.spacing = 8
    stack.translatesAutoresizingMaskIntoConstraints = false
    contentVC.view.addSubview(stack)

    let dot = UIView()
    dot.translatesAutoresizingMaskIntoConstraints = false
    dot.backgroundColor = UIColor(
      red: 0.13, green: 0.85, blue: 0.45, alpha: 1.0
    )
    dot.layer.cornerRadius = 6

    let title = UILabel()
    title.translatesAutoresizingMaskIntoConstraints = false
    title.text = displayName
    title.textColor = .white
    title.font = .systemFont(ofSize: 18, weight: .semibold)
    title.numberOfLines = 2
    title.textAlignment = .center

    let subtitle = UILabel()
    subtitle.translatesAutoresizingMaskIntoConstraints = false
    subtitle.text = secretlyLocalized(
      "call_pip_active",
      "Call in progress — tap to return"
    )
    subtitle.textColor = UIColor.white.withAlphaComponent(0.75)
    subtitle.font = .systemFont(ofSize: 12, weight: .regular)
    subtitle.numberOfLines = 2
    subtitle.textAlignment = .center

    stack.addArrangedSubview(dot)
    stack.addArrangedSubview(title)
    stack.addArrangedSubview(subtitle)
    NSLayoutConstraint.activate([
      dot.widthAnchor.constraint(equalToConstant: 12),
      dot.heightAnchor.constraint(equalToConstant: 12),
      stack.centerXAnchor.constraint(equalTo: contentVC.view.centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: contentVC.view.centerYAnchor),
      stack.leadingAnchor.constraint(
        greaterThanOrEqualTo: contentVC.view.leadingAnchor, constant: 12
      ),
      stack.trailingAnchor.constraint(
        lessThanOrEqualTo: contentVC.view.trailingAnchor, constant: -12
      ),
    ])

    placeholderTitleLabel = title
    placeholderSubtitleLabel = subtitle

    // 13.11.2026 (Т10, iOS 27). Вид-источник и содержимое — РАЗНЫЕ виды.
    // * Источник — внутри экрана и не полностью прозрачный: за краем экрана с
    //   alpha 0 UIKit считает вид скрытым, и на iOS 27 окно при сворачивании
    //   не появлялось. 2×2 точки при 1,1 % прозрачности глазу не видны.
    // * Содержимое (`contentVC`) в иерархию приложения не ставится — его
    //   показывает сама система в окне PiP. Сборка 663 использовала один вид
    //   на обе роли, и окно выходило почти прозрачным — серым.
    let sourceView = UIView(frame: CGRect(x: 0, y: 0, width: 2, height: 2))
    sourceView.alpha = 0.011
    sourceView.backgroundColor = .black
    sourceView.isUserInteractionEnabled = false
    host.view.addSubview(sourceView)
    pipSourceView = sourceView

    let source = AVPictureInPictureController.ContentSource(
      activeVideoCallSourceView: sourceView,
      contentViewController: contentVC
    )
    let controller = AVPictureInPictureController(contentSource: source)
    controller.canStartPictureInPictureAutomaticallyFromInline = true
    controller.delegate = self

    pipContentVC = contentVC
    pipController = controller
    enabled = true
    secretlyPipBreadcrumb("configured")
    os_log(
      "event=ios_pip.configured peerName=%{public}@",
      log: slyDiagLog, type: .info,
      String(displayName.prefix(32))
    )
    return true
  }

  private func teardown() {
    enabled = false
    if #available(iOS 15.0, *), let controller = pipController as? AVPictureInPictureController {
      if controller.isPictureInPictureActive {
        controller.stopPictureInPicture()
      }
      controller.canStartPictureInPictureAutomaticallyFromInline = false
    }
    pipController = nil
    pipSourceView?.removeFromSuperview()
    pipSourceView = nil
    pipContentVC = nil
    placeholderTitleLabel = nil
    placeholderSubtitleLabel = nil
    configuredPeerName = ""
    os_log("event=ios_pip.tore_down", log: slyDiagLog, type: .info)
  }

  /// Отметка в момент ухода приложения: настроено ли окно и считает ли iOS
  /// его возможным.
  func noteWillResignActive() {
    guard enabled else { return }
    if #available(iOS 15.0, *), let controller = pipController as? AVPictureInPictureController {
      secretlyPipBreadcrumb(
        "resign possible=\(controller.isPictureInPicturePossible) active=\(controller.isPictureInPictureActive)"
      )
    } else {
      secretlyPipBreadcrumb("resign no_controller")
    }
  }

  private func enterPiP() -> Bool {
    if #available(iOS 15.0, *), let controller = pipController as? AVPictureInPictureController {
      if controller.isPictureInPicturePossible && !controller.isPictureInPictureActive {
        controller.startPictureInPicture()
        return true
      }
      return controller.isPictureInPictureActive
    }
    return false
  }
}

@available(iOS 15.0, *)
extension NativePictureInPictureBridge: AVPictureInPictureControllerDelegate {
  func pictureInPictureControllerWillStartPictureInPicture(_ controller: AVPictureInPictureController) {
    secretlyPipBreadcrumb("will_start")
  }

  func pictureInPictureControllerDidStartPictureInPicture(_ controller: AVPictureInPictureController) {
    secretlyPipBreadcrumb("did_start")
  }

  func pictureInPictureController(
    _ controller: AVPictureInPictureController,
    failedToStartPictureInPictureWithError error: Error
  ) {
    let ns = error as NSError
    secretlyPipBreadcrumb("failed \(ns.domain)#\(ns.code)")
  }

  func pictureInPictureControllerDidStopPictureInPicture(_ controller: AVPictureInPictureController) {
    secretlyPipBreadcrumb("did_stop")
  }
}

private final class NativeFileOpenBridge: NSObject, QLPreviewControllerDataSource, QLPreviewControllerDelegate {
  private var previewUrl: URL?

  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/file_open",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "open":
      guard let args = call.arguments as? [String: Any],
            let rawPath = args["path"] as? String else {
        result(false)
        return
      }
      let path = rawPath.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !path.isEmpty else {
        result(false)
        return
      }
      DispatchQueue.main.async { [weak self] in
        result(self?.open(path: path) ?? false)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func open(path: String) -> Bool {
    let url = URL(fileURLWithPath: path)
    guard FileManager.default.fileExists(atPath: url.path),
          let presenter = Self.topViewController() else {
      return false
    }
    previewUrl = url
    let preview = QLPreviewController()
    preview.dataSource = self
    preview.delegate = self
    presenter.present(preview, animated: true)
    return true
  }

  func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
    previewUrl == nil ? 0 : 1
  }

  func previewController(
    _ controller: QLPreviewController,
    previewItemAt index: Int
  ) -> QLPreviewItem {
    return (previewUrl ?? URL(fileURLWithPath: NSTemporaryDirectory())) as NSURL
  }

  func previewControllerDidDismiss(_ controller: QLPreviewController) {
    previewUrl = nil
  }

  private static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    if let navigation = top as? UINavigationController {
      return navigation.visibleViewController ?? navigation
    }
    if let tab = top as? UITabBarController {
      return tab.selectedViewController ?? tab
    }
    return top
  }
}

private final class NativeClipboardMediaBridge: NSObject {
  private struct PasteboardImageType {
    let pasteboardType: String
    let mime: String
    let fileExtension: String
  }

  private static let imageTypes = [
    PasteboardImageType(pasteboardType: "public.png", mime: "image/png", fileExtension: "png"),
    PasteboardImageType(pasteboardType: "public.jpeg", mime: "image/jpeg", fileExtension: "jpg"),
    PasteboardImageType(pasteboardType: "public.tiff", mime: "image/tiff", fileExtension: "tiff"),
    PasteboardImageType(pasteboardType: "com.compuserve.gif", mime: "image/gif", fileExtension: "gif"),
    PasteboardImageType(pasteboardType: "org.webmproject.webp", mime: "image/webp", fileExtension: "webp"),
    PasteboardImageType(pasteboardType: "public.heic", mime: "image/heic", fileExtension: "heic"),
    PasteboardImageType(pasteboardType: "public.heif", mime: "image/heif", fileExtension: "heif"),
  ]

  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/clipboard_media",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "readImage":
      DispatchQueue.main.async { [weak self] in
        result(self?.readImageFromPasteboard())
      }
    case "copyUri":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func readImageFromPasteboard() -> [String: Any]? {
    let pasteboard = UIPasteboard.general
    for type in Self.imageTypes {
      if pasteboard.contains(pasteboardTypes: [type.pasteboardType]),
         let data = pasteboard.data(forPasteboardType: type.pasteboardType),
         !data.isEmpty {
        return saveImageData(data, mime: type.mime, fileExtension: type.fileExtension)
      }
    }

    if let fileUrl = pasteboard.url,
       fileUrl.isFileURL,
       let type = Self.imageType(forExtension: fileUrl.pathExtension),
       let data = try? Data(contentsOf: fileUrl),
       !data.isEmpty {
      return saveImageData(data, mime: type.mime, fileExtension: type.fileExtension)
    }

    if let image = pasteboard.image,
       let data = image.pngData(),
       !data.isEmpty {
      return saveImageData(data, mime: "image/png", fileExtension: "png")
    }

    return nil
  }

  private func saveImageData(
    _ data: Data,
    mime: String,
    fileExtension: String
  ) -> [String: Any]? {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent("secretly_clipboard_media", isDirectory: true)
    do {
      try FileManager.default.createDirectory(
        at: directory,
        withIntermediateDirectories: true,
        attributes: nil
      )
      pruneOldFiles(in: directory)
      let fileName = "clipboard_\(Int(Date().timeIntervalSince1970 * 1000))_\(UUID().uuidString).\(fileExtension)"
      let fileUrl = directory.appendingPathComponent(fileName)
      try data.write(to: fileUrl, options: [.atomic])
      return ["path": fileUrl.path, "mime": mime, "name": fileName]
    } catch {
      os_log(
        "event=clipboard_image_save_failed error=%{public}@",
        log: slyDiagLog, type: .error,
        String(describing: error)
      )
      return nil
    }
  }

  private func pruneOldFiles(in directory: URL) {
    let cutoff = Date().addingTimeInterval(-3 * 24 * 60 * 60)
    guard let files = try? FileManager.default.contentsOfDirectory(
      at: directory,
      includingPropertiesForKeys: [.contentModificationDateKey],
      options: [.skipsHiddenFiles]
    ) else {
      return
    }
    for file in files {
      let modified = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?
        .contentModificationDate
      if let modified, modified < cutoff {
        try? FileManager.default.removeItem(at: file)
      }
    }
  }

  private static func imageType(forExtension rawExtension: String) -> PasteboardImageType? {
    switch rawExtension.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "png": return imageTypes[0]
    case "jpg", "jpeg": return imageTypes[1]
    case "tif", "tiff": return imageTypes[2]
    case "gif": return imageTypes[3]
    case "webp": return imageTypes[4]
    case "heic": return imageTypes[5]
    case "heif": return imageTypes[6]
    default: return nil
    }
  }
}

private final class NativeCallLogBridge: NSObject {
  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/log",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "log":
      let raw = call.arguments as? [String: Any]
      let tag = Self.clean((raw?["tag"] as? String) ?? "Flutter", maxLength: 48)
      let msg = Self.clean((raw?["msg"] as? String) ?? "", maxLength: 240)
      // `persist` шлёт только проверочная сборка с журналами звонков:
      // уровень .default iOS сохраняет на диск, .info держит в памяти
      // минуты две (30.11.2026: разбор звонка с заблокированного iPhone
      // упёрся в то, что журнала Dart за нужные секунды уже не было).
      let persist = (raw?["persist"] as? Bool) ?? false
      os_log(
        "event=dart_call_log tag=%{public}@ msg=%{public}@",
        log: slyDiagLog, type: persist ? .default : .info,
        tag, msg
      )
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func clean(_ value: String, maxLength: Int) -> String {
    let collapsed = value
      .replacingOccurrences(of: "\n", with: " ")
      .replacingOccurrences(of: "\r", with: " ")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    if collapsed.count <= maxLength {
      return collapsed
    }
    return String(collapsed.prefix(maxLength))
  }
}

private final class NativePushDiagnosticsBridge: NSObject {
  private let stateLock = NSLock()
  private var firebaseConfigured = false
  private var remoteRegistrationRequestedAtMs = 0
  private var apnsTokenPresent = false
  private var apnsTokenRegisteredAtMs = 0
  private var apnsRegistrationError: String?

  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/push_diag",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  func setFirebaseConfigured(_ configured: Bool) {
    stateLock.lock()
    firebaseConfigured = configured
    stateLock.unlock()
  }

  func markRemoteRegistrationRequested() {
    stateLock.lock()
    remoteRegistrationRequestedAtMs = Self.nowMs()
    stateLock.unlock()
  }

  func recordApnsToken(_ deviceToken: Data) {
    stateLock.lock()
    apnsTokenPresent = !deviceToken.isEmpty
    apnsTokenRegisteredAtMs = Self.nowMs()
    apnsRegistrationError = nil
    stateLock.unlock()
  }

  func recordApnsRegistrationFailure(_ error: Error) {
    stateLock.lock()
    apnsTokenPresent = false
    apnsRegistrationError = Self.summarize(error)
    stateLock.unlock()
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getStatus":
      result(snapshot())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func snapshot() -> [String: Any] {
    stateLock.lock()
    defer { stateLock.unlock() }
    let voipToken = UserDefaults.standard.string(forKey: "secretly_voip_push_token") ?? ""
    return [
      "firebaseConfigured": firebaseConfigured,
      "remoteRegistrationRequestedAtMs": remoteRegistrationRequestedAtMs,
      "apnsTokenPresent": apnsTokenPresent,
      "apnsTokenRegisteredAtMs": apnsTokenRegisteredAtMs,
      "apnsRegistrationError": apnsRegistrationError ?? "",
      "voipPushToken": voipToken,
    ]
  }

  private static func nowMs() -> Int {
    Int(Date().timeIntervalSince1970 * 1000)
  }

  private static func summarize(_ error: Error) -> String {
    let raw = error.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
    if raw.isEmpty {
      return String(describing: type(of: error))
    }
    return raw.count <= 240 ? raw : String(raw.prefix(240))
  }
}

private final class NativeMessageNotificationBridge: NSObject {
  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/msg_notif",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "show":
      guard let raw = call.arguments as? [String: Any] else {
        result(FlutterError(code: "bad_args", message: "args are required", details: nil))
        return
      }
      let convoId = (raw["convoId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let title = (raw["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Secretly"
      let body = (raw["body"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      if convoId.isEmpty || body.isEmpty {
        result(FlutterError(code: "bad_args", message: "convoId and body are required", details: nil))
        return
      }
      let playSound = raw["playSound"] as? Bool ?? true

      let content = UNMutableNotificationContent()
      content.title = title.isEmpty ? "Secretly" : title
      content.body = body
      content.threadIdentifier = convoId
      content.userInfo = [
        "convo_id": convoId,
      ]
      if !convoId.hasPrefix("req:") {
        content.categoryIdentifier = secretlyMessageCategoryId
      }
      if playSound {
        content.sound = .default
      }

      let request = UNNotificationRequest(
        identifier: notificationId(for: convoId),
        content: content,
        trigger: nil
      )
      UNUserNotificationCenter.current().add(request) { error in
        if let error {
          result(FlutterError(code: "show_failed", message: error.localizedDescription, details: nil))
          return
        }
        result(nil)
      }

    case "clear", "cancel":
      let raw = call.arguments as? [String: Any]
      let convoId = (raw?["convoId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      guard !convoId.isEmpty else {
        result(FlutterError(code: "bad_args", message: "convoId is required", details: nil))
        return
      }
      let identifier = notificationId(for: convoId)
      let center = UNUserNotificationCenter.current()
      center.removePendingNotificationRequests(withIdentifiers: [identifier])
      center.removeDeliveredNotifications(withIdentifiers: [identifier])
      // 27.11.2026 (владелец: «уведомления не должны висеть, если я уже
      // прочитал»). Выше убирается только СВОЁ уведомление приложения. Пуш
      // от relay iOS кладёт под своим идентификатором, а беседу relay пишет
      // в `thread-id` (= `convo_id`). Убираем и их — по беседе.
      let bare = convoId.hasPrefix("req:") ? String(convoId.dropFirst(4)) : convoId
      center.getDeliveredNotifications { delivered in
        let ids = delivered.compactMap { n -> String? in
          let content = n.request.content
          let thread = content.threadIdentifier
          let fromInfo = (content.userInfo["convo_id"] as? String) ?? ""
          let match = thread == convoId || thread == bare
            || fromInfo == convoId || fromInfo == bare
          return match ? n.request.identifier : nil
        }
        if !ids.isEmpty {
          center.removeDeliveredNotifications(withIdentifiers: ids)
        }
      }
      result(nil)

    case "setBadge":
      // Set the app-icon unread badge to `count` (0 clears it). Called by the
      // Dart side whenever the local unread total changes; the server also sets
      // aps.badge on pushes so the count updates while the app is killed.
      let raw = call.arguments as? [String: Any]
      let count = max(0, (raw?["count"] as? NSNumber)?.intValue ?? 0)
      let apply = {
        if #available(iOS 16.0, *) {
          UNUserNotificationCenter.current().setBadgeCount(count)
        } else {
          UIApplication.shared.applicationIconBadgeNumber = count
        }
      }
      if Thread.isMainThread {
        apply()
      } else {
        DispatchQueue.main.async { apply() }
      }
      result(nil)

    case "setActive":
      // Открытый сейчас чат (пусто — ни одного). Нужен willPresent, чтобы не
      // показывать системный баннер беседы, в которой человек уже сидит.
      let raw = call.arguments as? [String: Any]
      let id = (raw?["convoId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let apply = { NativeMessageNotificationBridge.activeConvoId = id.isEmpty ? nil : id }
      if Thread.isMainThread { apply() } else { DispatchQueue.main.async { apply() } }
      result(nil)

    case "playCue":
      // 🔴 27.11.2026 (владелец: «Женя отключил уведомления и звук на айфоне,
      // а внутренние уведомления всё ещё дают звук»). Сигнал внутри
      // приложения — как у Telegram: системный звук. Он молчит при
      // переключателе «Бесшумно», не останавливает музыку и не трогает
      // аудиосессию. Уведомления или их звук выключены в Настройках iOS —
      // молчим; уведомления выключены совсем — и без вибрации.
      let raw = call.arguments as? [String: Any]
      let asset = (raw?["asset"] as? String) ?? ""
      let wantSound = raw?["sound"] as? Bool ?? false
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        let denied = settings.authorizationStatus == .denied
        let soundAllowed = !denied && settings.soundSetting != .disabled
        DispatchQueue.main.async {
          var played = false
          if wantSound && soundAllowed, let id = NativeMessageNotificationBridge.cueSoundId(for: asset) {
            AudioServicesPlaySystemSound(id)
            played = true
          }
          result(["played": played, "vibrate": !denied])
        }
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Открытый чат (только главный поток).
  static var activeConvoId: String?

  private static var cueSoundIds: [String: SystemSoundID] = [:]

  /// Звук сигнала: рядом с `.mp3` лежит тихая `.caf` (системный звук понимает
  /// только caf/aif/wav). Нет файла — нет звука.
  private static func cueSoundId(for asset: String) -> SystemSoundID? {
    guard asset.hasSuffix(".mp3") else { return nil }
    let caf = String(asset.dropLast(4)) + ".caf"
    if let cached = cueSoundIds[caf] { return cached }
    let key = FlutterDartProject.lookupKey(forAsset: caf)
    guard let path = Bundle.main.path(forResource: key, ofType: nil) else { return nil }
    var id: SystemSoundID = 0
    guard AudioServicesCreateSystemSoundID(URL(fileURLWithPath: path) as CFURL, &id) == kAudioServicesNoError else {
      return nil
    }
    cueSoundIds[caf] = id
    return id
  }

  private func notificationId(for convoId: String) -> String {
    "secretly_msg_\(convoId)"
  }
}

private final class NativeNotificationBridge: NSObject, FlutterStreamHandler {
  private static let pendingConvoIdKey = "secretly_pending_notif_tap_convo_id"

  private var eventSink: FlutterEventSink?

  func attach(to messenger: FlutterBinaryMessenger) {
    let eventChannel = FlutterEventChannel(
      name: "secretly/notif_tap",
      binaryMessenger: messenger
    )
    eventChannel.setStreamHandler(self)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    flushPendingConversation()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  func handleNotificationResponse(_ response: UNNotificationResponse) {
    guard response.actionIdentifier == UNNotificationDefaultActionIdentifier else {
      return
    }
    let convoId = extractConversationId(from: response.notification.request.content.userInfo)
    secretlyNotifTapBreadcrumb("didReceive", convoId, convoId == nil ? "no_convo" : "got")
    emitOrBuffer(conversationId: convoId)
  }

  func bufferLaunchNotification(userInfo: [AnyHashable: Any]) {
    let convoId = extractConversationId(from: userInfo)
    secretlyNotifTapBreadcrumb("launch", convoId, convoId == nil ? "no_convo" : "got")
    emitOrBuffer(conversationId: convoId)
  }

  private func extractConversationId(from userInfo: [AnyHashable: Any]) -> String? {
    secretlyConversationId(from: userInfo)
  }

  private func emitOrBuffer(conversationId: String?) {
    guard let conversationId else {
      return
    }
    if let eventSink {
      secretlyNotifTapBreadcrumb("bridge", conversationId, "emitted")
      eventSink(conversationId)
      return
    }
    secretlyNotifTapBreadcrumb("bridge", conversationId, "buffered")
    UserDefaults.standard.set(conversationId, forKey: Self.pendingConvoIdKey)
  }

  private func flushPendingConversation() {
    guard let eventSink else {
      return
    }
    let conversationId = (UserDefaults.standard.string(forKey: Self.pendingConvoIdKey) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard !conversationId.isEmpty else {
      return
    }
    UserDefaults.standard.removeObject(forKey: Self.pendingConvoIdKey)
    secretlyNotifTapBreadcrumb("bridge", conversationId, "flushed")
    eventSink(conversationId)
  }
}

private final class NativeMessageActionsBridge: NSObject, FlutterStreamHandler {
  private static let pendingActionKey = "secretly_pending_msg_action_v1"

  private var eventSink: FlutterEventSink?

  func attach(to messenger: FlutterBinaryMessenger) {
    let eventChannel = FlutterEventChannel(
      name: "secretly/msg_actions",
      binaryMessenger: messenger
    )
    eventChannel.setStreamHandler(self)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    flushPendingAction()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  func handleNotificationResponse(_ response: UNNotificationResponse) -> Bool {
    let userInfo = response.notification.request.content.userInfo
    guard let convoId = secretlyConversationId(from: userInfo) else {
      return false
    }
    switch response.actionIdentifier {
    case secretlyMessageReplyActionId:
      let text = (response as? UNTextInputNotificationResponse)?.userText
        .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      if text.isEmpty {
        return true
      }
      emitOrBuffer(action: [
        "action": "reply",
        "convoId": convoId,
        "text": text,
      ])
      return true

    case secretlyMessageMarkReadActionId:
      emitOrBuffer(action: [
        "action": "mark_read",
        "convoId": convoId,
      ])
      return true

    default:
      return false
    }
  }

  private func emitOrBuffer(action: [String: Any]) {
    if let eventSink {
      eventSink(action)
      return
    }
    if action["text"] is String {
      UserDefaults.standard.removeObject(forKey: Self.pendingActionKey)
      return
    }
    guard let data = try? JSONSerialization.data(withJSONObject: action),
      let raw = String(data: data, encoding: .utf8)
    else {
      return
    }
    UserDefaults.standard.set(raw, forKey: Self.pendingActionKey)
  }

  private func flushPendingAction() {
    guard let eventSink else {
      return
    }
    let raw = (UserDefaults.standard.string(forKey: Self.pendingActionKey) ?? "")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard !raw.isEmpty,
      let data = raw.data(using: .utf8),
      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else {
      return
    }
    UserDefaults.standard.removeObject(forKey: Self.pendingActionKey)
    eventSink(json)
  }
}

private final class NativeMediaBridge: NSObject, FlutterStreamHandler {
  private struct MediaState {
    let trackId: String
    let title: String
    let artist: String
    let album: String
    let artworkPath: String?
    let playing: Bool
    let positionMs: Double
    let durationMs: Double
    let canSkipPrevious: Bool
    let canSkipNext: Bool

    init?(arguments: Any?) {
      guard let raw = arguments as? [String: Any] else {
        return nil
      }

      trackId = (raw["trackId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let rawTitle = (raw["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      title = rawTitle.isEmpty ? "Secretly" : rawTitle
      artist = (raw["artist"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      album = (raw["album"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let rawArtworkPath = (raw["artworkPath"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
      artworkPath = (rawArtworkPath?.isEmpty == false) ? rawArtworkPath : nil
      playing = raw["playing"] as? Bool ?? false
      positionMs = NativeMediaBridge.doubleValue(raw["positionMs"])
      durationMs = NativeMediaBridge.doubleValue(raw["durationMs"])
      canSkipPrevious = raw["canSkipPrevious"] as? Bool ?? false
      canSkipNext = raw["canSkipNext"] as? Bool ?? false
    }
  }

  private var eventSink: FlutterEventSink?
  private var pendingActions: [String] = []
  private let commandCenter = MPRemoteCommandCenter.shared()
  private let nowPlayingCenter = MPNowPlayingInfoCenter.default()
  private var remoteCommandsInstalled = false

  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/media_notif",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }

    let eventChannel = FlutterEventChannel(
      name: "secretly/media_actions",
      binaryMessenger: messenger
    )
    eventChannel.setStreamHandler(self)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    flushPendingActions()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  private func handle(call: FlutterMethodCall, result: FlutterResult) {
    switch call.method {
    case "update":
      guard let state = MediaState(arguments: call.arguments) else {
        result(
          FlutterError(
            code: "bad_args",
            message: "state is required",
            details: nil
          )
        )
        return
      }
      apply(state: state)
      result(nil)

    case "clear":
      clear()
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func apply(state: MediaState) {
    installRemoteCommandsIfNeeded()
    configureAudioSession()

    var nowPlayingInfo = nowPlayingCenter.nowPlayingInfo ?? [:]
    nowPlayingInfo[MPMediaItemPropertyTitle] = state.title

    if state.artist.isEmpty {
      nowPlayingInfo.removeValue(forKey: MPMediaItemPropertyArtist)
    } else {
      nowPlayingInfo[MPMediaItemPropertyArtist] = state.artist
    }

    if state.album.isEmpty {
      nowPlayingInfo.removeValue(forKey: MPMediaItemPropertyAlbumTitle)
    } else {
      nowPlayingInfo[MPMediaItemPropertyAlbumTitle] = state.album
    }

    if state.durationMs > 0 {
      nowPlayingInfo[MPMediaItemPropertyPlaybackDuration] = state.durationMs / 1000.0
    } else {
      nowPlayingInfo.removeValue(forKey: MPMediaItemPropertyPlaybackDuration)
    }

    nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = max(0, state.positionMs / 1000.0)
    nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = state.playing ? 1.0 : 0.0

    if let artwork = loadArtwork(from: state.artworkPath) {
      nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
    } else {
      nowPlayingInfo.removeValue(forKey: MPMediaItemPropertyArtwork)
    }

    nowPlayingCenter.nowPlayingInfo = nowPlayingInfo
    commandCenter.previousTrackCommand.isEnabled = state.canSkipPrevious
    commandCenter.nextTrackCommand.isEnabled = state.canSkipNext
    commandCenter.playCommand.isEnabled = !state.playing
    commandCenter.pauseCommand.isEnabled = state.playing
    commandCenter.togglePlayPauseCommand.isEnabled = true
    commandCenter.stopCommand.isEnabled = true
    UIApplication.shared.beginReceivingRemoteControlEvents()
  }

  private func clear() {
    nowPlayingCenter.nowPlayingInfo = nil
    commandCenter.playCommand.isEnabled = false
    commandCenter.pauseCommand.isEnabled = false
    commandCenter.togglePlayPauseCommand.isEnabled = false
    commandCenter.nextTrackCommand.isEnabled = false
    commandCenter.previousTrackCommand.isEnabled = false
    commandCenter.stopCommand.isEnabled = false
    UIApplication.shared.endReceivingRemoteControlEvents()

    do {
      try AVAudioSession.sharedInstance().setActive(
        false,
        options: [.notifyOthersOnDeactivation]
      )
    } catch {
    }
  }

  private func configureAudioSession() {
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(
        .playback,
        mode: .default,
        options: [.allowAirPlay, .allowBluetooth, .allowBluetoothA2DP]
      )
      try session.setActive(true)
    } catch {
    }
  }

  private func installRemoteCommandsIfNeeded() {
    guard !remoteCommandsInstalled else {
      return
    }
    remoteCommandsInstalled = true

    commandCenter.playCommand.addTarget { [weak self] _ in
      self?.emit(action: "play")
      return .success
    }
    commandCenter.pauseCommand.addTarget { [weak self] _ in
      self?.emit(action: "pause")
      return .success
    }
    commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
      self?.emit(action: "play_pause")
      return .success
    }
    commandCenter.nextTrackCommand.addTarget { [weak self] _ in
      self?.emit(action: "next")
      return .success
    }
    commandCenter.previousTrackCommand.addTarget { [weak self] _ in
      self?.emit(action: "previous")
      return .success
    }
    commandCenter.stopCommand.addTarget { [weak self] _ in
      self?.emit(action: "stop")
      return .success
    }
    commandCenter.changePlaybackPositionCommand.isEnabled = false
  }

  private func emit(action: String) {
    let normalized = action.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    guard !normalized.isEmpty else {
      return
    }

    if let eventSink {
      eventSink(["action": normalized])
      return
    }

    pendingActions.append(normalized)
    if pendingActions.count > 8 {
      pendingActions.removeFirst(pendingActions.count - 8)
    }
  }

  private func flushPendingActions() {
    guard let eventSink, !pendingActions.isEmpty else {
      return
    }

    let buffered = pendingActions
    pendingActions.removeAll(keepingCapacity: true)
    for action in buffered {
      eventSink(["action": action])
    }
  }

  private func loadArtwork(from path: String?) -> MPMediaItemArtwork? {
    guard let path, !path.isEmpty, let image = UIImage(contentsOfFile: path) else {
      return nil
    }

    return MPMediaItemArtwork(boundsSize: image.size) { _ in image }
  }

  private static func doubleValue(_ value: Any?) -> Double {
    if let number = value as? NSNumber {
      return number.doubleValue
    }
    return 0
  }
}

private final class NativeCallBridge: NSObject, FlutterStreamHandler, CXProviderDelegate {
  private struct CallArguments {
    let callId: String
    let callAttemptId: String
    let peerName: String
    let isVideo: Bool

    init?(arguments: Any?) {
      guard let raw = arguments as? [String: Any] else {
        return nil
      }

      let rawCallId = (raw["callId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      if rawCallId.isEmpty {
        return nil
      }
      let rawCallAttemptId = (raw["callAttemptId"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      callId = rawCallId
      callAttemptId = rawCallAttemptId.isEmpty ? rawCallId : rawCallAttemptId
      let rawPeerName = (raw["peerName"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      peerName = rawPeerName.isEmpty ? "Secretly" : rawPeerName
      isVideo = raw["isVideo"] as? Bool ?? false
    }
  }

  private final class NativeCallContext {
    init(arguments: CallArguments, uuid: UUID) {
      self.callId = arguments.callId
      self.callAttemptId = arguments.callAttemptId
      self.peerName = arguments.peerName
      self.isVideo = arguments.isVideo
      self.uuid = uuid
    }

    let callId: String
    let callAttemptId: String
    let uuid: UUID
    var peerName: String
    var isVideo: Bool
    var wasAnswered = false
    var isConnected = false
    var isEnded = false
    var isOutgoing = false
  }

  private let provider: CXProvider
  private let callController = CXCallController()
  private var eventSink: FlutterEventSink?
  private var pendingEvents: [[String: Any]] = []
  private var callsByKey: [String: NativeCallContext] = [:]
  private var keyByUuid: [UUID: String] = [:]
  // Whether a call is currently active (any phase: ringing, connecting, connected).
  // Set by Flutter via setCallActive so willPresent can suppress message banners.
  var isCallActive = false

  // Persistent user preference for in-call audio output (speaker vs earpiece).
  // Set via `secretly/call_ui#setSpeakerEnabled`. Consumed by
  // `audioSessionCategoryOptions()` (`.defaultToSpeaker`) and re-applied as the
  // output port by `didActivate` / `reapplyCallOutputRoute` / `reestablish…`, so
  // every legitimate (re)configuration honours the current preference.
  private var speakerOverrideEnabled: Bool = false

  override init() {
    let configuration = CXProviderConfiguration(localizedName: "Secretly")
    configuration.supportsVideo = true
    configuration.maximumCallGroups = 1
    configuration.maximumCallsPerCallGroup = 1
    configuration.supportedHandleTypes = [.generic]
    configuration.includesCallsInRecents = false
    provider = CXProvider(configuration: configuration)
    super.init()
    provider.setDelegate(self, queue: nil)
    clearStaleCallKitState()

    // Observe audio route changes so that when the user
    //   • plugs / unplugs headphones,
    //   • toggles Bluetooth (AirPods, car kit, etc.),
    //   • switches between speaker and earpiece,
    //   • or the OS hand-offs between Wi-Fi and cellular networks,
    // we re-activate the audio session and restore .voiceChat category to
    // prevent WebRTC microphone capture from freezing or routing audio to a
    // disconnected device. This addresses CALLS-AUDIT P2/P3 on iOS.
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioRouteChange(notification:)),
      name: AVAudioSession.routeChangeNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioInterruption(notification:)),
      name: AVAudioSession.interruptionNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleMediaServerReset(notification:)),
      name: AVAudioSession.mediaServicesWereResetNotification,
      object: nil
    )
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  // SINGLE-OWNER CALL AUDIO (redesign 2026-07-09, docs/CALL_AUDIT_2026-07-09.md).
  // CallKit `provider:didActivate:` OWNS session activation + category + the
  // WebRTC unit enable; the app only ever sets the OUTPUT ROUTE (speaker vs
  // earpiece). The route observer reacts ONLY to genuine HARDWARE device changes
  // — never to our own writes — which removes the reactivate↔routeChange feedback
  // loop that flickered the speaker button and stopped the audio unit.
  @objc private func handleAudioRouteChange(notification: Notification) {
    guard isCallActive else { return }
    let userInfo = notification.userInfo ?? [:]
    let reasonRaw = (userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt) ?? 0
    let reason = AVAudioSession.RouteChangeReason(rawValue: reasonRaw)
    os_log(
      "event=audio.route_change reason=%lu",
      log: slyDiagLog, type: .info, reasonRaw
    )
    // React ONLY to a real device being added/removed (headset / Bluetooth
    // plug-unplug). Every OTHER reason — .categoryChange / .override /
    // .routeConfigurationChange / .wakeFromSleep — is produced by OUR OWN
    // setCategory / setActive / overrideOutputAudioPort / isAudioEnabled writes
    // (or by WebRTC applying our intent). Reacting to those is exactly what fed
    // the feedback loop. For a genuine device change we only need to re-apply the
    // OUTPUT PORT for the current preference — never setActive or bounce the unit.
    switch reason {
    case .oldDeviceUnavailable, .newDeviceAvailable:
      reapplyCallOutputRoute()
    default:
      break
    }
  }

  @objc private func handleAudioInterruption(notification: Notification) {
    guard isCallActive else { return }
    let userInfo = notification.userInfo ?? [:]
    guard let typeRaw = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
          let type = AVAudioSession.InterruptionType(rawValue: typeRaw)
    else { return }
    if type == .ended {
      // Siri / a phone call interrupted us and the OS DEACTIVATED our session,
      // so a full re-establish (category + active + unit) is legitimately needed.
      reestablishCallAudioSession()
    }
  }

  @objc private func handleMediaServerReset(notification: Notification) {
    // Rare but catastrophic: the OS reset the audio HW. Full re-establish.
    guard isCallActive else { return }
    os_log("event=audio.media_server_reset", log: slyDiagLog, type: .error)
    reestablishCallAudioSession()
  }

  // Single source of truth for the in-call category options. `.defaultToSpeaker`
  // whenever the user has speaker on. NO `.mixWithOthers` (on `.playAndRecord` it
  // marks the session mixable, so a backgrounded/locked call keeps playback but
  // STOPS the mic — peer can't hear you; call-reliability audit 2026-06-27 BUG A).
  private func audioSessionCategoryOptions() -> AVAudioSession.CategoryOptions {
    var options: AVAudioSession.CategoryOptions = [
      .allowBluetooth,
      .allowBluetoothA2DP,
    ]
    if speakerOverrideEnabled {
      options.insert(.defaultToSpeaker)
    }
    return options
  }

  /// Re-apply ONLY the output port (speaker vs earpiece) for the current
  /// preference. The session category + activation are owned by CallKit
  /// `didActivate` and are NOT touched here, so this can neither deactivate the
  /// session nor restart the unit — i.e. it can never loop or flicker. Used on a
  /// real hardware device change and by `setSpeakerEnabled`.
  private func reapplyCallOutputRoute() {
    do {
      try AVAudioSession.sharedInstance().overrideOutputAudioPort(
        speakerOverrideEnabled ? .speaker : .none
      )
      os_log(
        "event=call_audio.route_reapplied speaker=%{public}@",
        log: slyDiagLog, type: .info,
        speakerOverrideEnabled ? "true" : "false"
      )
    } catch {
      os_log(
        "event=call_audio.route_reapply_failed err=%{public}@",
        log: slyDiagLog, type: .error,
        error.localizedDescription
      )
    }
  }

  /// Full re-establish after the OS tore the session down (interruption end,
  /// media-services reset). Reconfigures category + activates + re-enables the
  /// WebRTC unit. Fires ONLY on those rare OS events — not on our own route
  /// changes — so it can no longer feed the route-change observer.
  private func reestablishCallAudioSession() {
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(
        .playAndRecord,
        mode: .voiceChat,
        options: audioSessionCategoryOptions()
      )
      try session.setActive(true, options: .notifyOthersOnDeactivation)
      try session.overrideOutputAudioPort(
        speakerOverrideEnabled ? .speaker : .none
      )
      ensureCallAudioUnitEnabled()
      os_log(
        "event=audio.session_reestablished speaker=%{public}@",
        log: slyDiagLog, type: .info,
        speakerOverrideEnabled ? "true" : "false"
      )
    } catch {
      os_log(
        "event=audio.session_reestablish_failed err=%{public}@",
        log: slyDiagLog, type: .error,
        error.localizedDescription
      )
    }
  }

  /// Backstop enable of WebRTC's manual-audio unit for an active call — a PLAIN
  /// set (never a NO→YES bounce). CallKit `didActivate` is the primary enabler;
  /// this covers the rare case it was missed/late. Setting YES when already YES
  /// is a harmless no-op and emits no route change.
  private func ensureCallAudioUnitEnabled() {
    guard isCallActive else { return }
    let rtcSession = RTCAudioSession.sharedInstance()
    if !rtcSession.isAudioEnabled {
      rtcSession.isAudioEnabled = true
      os_log("event=call_audio.unit_enabled", log: slyDiagLog, type: .info)
    }
  }

  /// Restart the WebRTC unit (bounce NO→YES) ONCE, at the CONNECTED transition,
  /// to guarantee it renders the freshly-attached remote audio track (the
  /// incoming-call case where the track arrives after `didActivate` enabled the
  /// unit against no track). Safe now that the route observer ignores the
  /// resulting `.routeConfigurationChange` — it can no longer loop. Called from
  /// the Dart `reassertCallAudio` on connect.
  private func restartCallAudioUnit() {
    guard isCallActive else { return }
    let rtcSession = RTCAudioSession.sharedInstance()
    rtcSession.isAudioEnabled = false
    rtcSession.isAudioEnabled = true
    os_log("event=call_audio.unit_restarted", log: slyDiagLog, type: .info)
  }

  func attach(to messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "secretly/call_ui",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }

    let eventChannel = FlutterEventChannel(
      name: "secretly/call_actions",
      binaryMessenger: messenger
    )
    eventChannel.setStreamHandler(self)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    flushPendingEvents()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  func providerDidReset(_ provider: CXProvider) {
    callsByKey.removeAll(keepingCapacity: false)
    keyByUuid.removeAll(keepingCapacity: false)
  }

  func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
    guard let context = context(for: action.callUUID) else {
      action.fail()
      return
    }
    // PR-G (bug 18): do NOT set `wasAnswered=true` here. Previously this
    // mis-flag caused a CallKit auto-fail (AudioSession activation failure /
    // missing reportOutgoingCall(connectedAt:)) to be reported to Flutter as
    // a user-confirmed "hangup" instead of a caller-side cancel, which kept
    // the callee ringing because the cancel signal got swallowed on the
    // wire. Mark wasAnswered ONLY in CXAnswerCallAction below.
    provider.reportOutgoingCall(with: context.uuid, startedConnectingAt: Date())
    action.fulfill()
  }

  func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
    guard let context = context(for: action.callUUID) else {
      action.fail()
      return
    }
    context.wasAnswered = true
    context.isConnected = true
    // 🔴 30.11.2026 (журнал 821): до активации аудиосессии CallKit движок
    // WebRTC пытался стартовать при установке описания и падал
    // («AURemoteIO failed 'ent?'»), а больше не пытался — весь звонок без
    // звука. Держим движок «недоступным» до `didActivate`: он запомнит
    // запрос и стартует, когда сессия станет активной.
    setWebRtcEngineAvailable(false, reason: "answer")
    scheduleEngineAvailabilityFallback()
    emit(action: "accept", context: context)
    action.fulfill()
  }

  func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
    // 🔴 30.11.2026 (журнал 821): «Завершить» в окне CallKit → сессия звука
    // снята → iOS усыпила приложение, пока сигнал «положил трубку» ещё
    // уходил; дошёл через 8,5 с, Android всё это время «разговаривал».
    // Даём приложению несколько секунд дослать сигнал.
    holdBackgroundTimeForCallEnd()
    setWebRtcEngineAvailable(true, reason: "end")
    guard let context = context(for: action.callUUID) else {
      action.fulfill()
      return
    }
    // PR-G (bug 18): emit one of three actions so Flutter can react
    // correctly to all three CallKit-triggered teardown scenarios:
    //
    //   • outgoing + media never connected  → "cancel"
    //     (caller hung up before callee answered — relay must propagate
    //     a hangup/cancel control to the callee or it keeps ringing)
    //   • incoming + never answered         → "decline"
    //     (user pressed Decline on the CallKit screen)
    //   • either + media connected/answered → "hangup"
    //     (normal mid-call end)
    let resolvedAction: String
    if context.wasAnswered || context.isConnected {
      resolvedAction = "hangup"
    } else if context.isOutgoing {
      resolvedAction = "cancel"
    } else {
      resolvedAction = "decline"
    }
    emit(action: resolvedAction, context: context)
    cleanup(callKey: Self.callKey(callId: context.callId, callAttemptId: context.callAttemptId))
    action.fulfill()
  }

  // 🔴 «ПОСТОЯННЫЕ ЗВУКИ ПЕРЕКЛЮЧЕНИЯ» НА iPhone (30.11.2026, сборка 819).
  //
  // Журнал callservicesd: на iOS 17+ выключение микрофона внутри приложения
  // (WebRTC глушит вход аудиосессии) система переносит в CallKit действием
  // CXSetMutedCallAction. Этого метода у нас не было: «Delegate does not
  // respond … Action will not be performed» → действие истекало → система
  // возвращала прежнее состояние микрофона → новое действие… За полторы
  // минуты звонка — 50 кругов, каждый со звуком «микрофон вкл/выкл».
  // Подтверждаем действие всегда и сообщаем Flutter, чтобы кнопка и дорожка
  // совпадали с тем, что показывает система (экран блокировки, «остров»).
  func provider(_ provider: CXProvider, perform action: CXSetMutedCallAction) {
    if let context = context(for: action.callUUID) {
      emit(action: action.isMuted ? "mute" : "unmute", context: context)
    }
    os_log(
      "event=callkit.set_muted muted=%{public}@",
      log: slyDiagLog, type: .default,
      action.isMuted ? "true" : "false"
    )
    action.fulfill()
  }

  func provider(
    _ provider: CXProvider,
    didActivate audioSession: AVAudioSession
  ) {
    // CallKit hands us an already-activated session; we just need to configure
    // the category so WebRTC / flutter_webrtc gets proper echo-cancellation,
    // mic input, and Bluetooth routing.  Without this, some devices route audio
    // incorrectly or fail to activate the microphone after the call connects.
    //
    // PR-H+3 (2026-05-20): honour the persistent speakerOverrideEnabled flag
    // so that when CallKit re-activates the session mid-call (interruption
    // end, app foreground after PiP, etc.), the loudspeaker preference is
    // preserved instead of being reset to the earpiece.
    // Hand CallKit's already-activated session to WebRTC's RTCAudioSession
    // BEFORE enabling audio, so its manual-audio bookkeeping matches reality.
    let rtcSession = RTCAudioSession.sharedInstance()
    rtcSession.audioSessionDidActivate(audioSession)
    do {
      try audioSession.setCategory(
        .playAndRecord,
        mode: .voiceChat,
        options: audioSessionCategoryOptions()
      )
      try audioSession.overrideOutputAudioPort(
        speakerOverrideEnabled ? .speaker : .none
      )
      os_log(
        "event=callkit.audio_session.activated speaker=%{public}@",
        log: slyDiagLog, type: .info,
        speakerOverrideEnabled ? "true" : "false"
      )
    } catch {
      os_log(
        "event=callkit.audio_session.activate_failed err=%{public}@",
        log: slyDiagLog, type: .error,
        error.localizedDescription
      )
    }
    // START the WebRTC audio unit now that CallKit's session is active. This is
    // the line that makes audio actually flow on a locked/killed-state answer.
    //
    // 🔴 НЕТ ЗВУКА В ОБЕ СТОРОНЫ (30.11.2026, проверочная 820, журнал iPhone).
    // Ответ 17:20:55.75 → «соединено» 17:20:56.93: перезапуск блока
    // (`restartCallAudioUnit`) пришёлся на ещё НЕ активную сессию — движок
    // WebRTC не стартовал («Engine … stop, was running 0», запуска нет), но
    // флаг остался YES. CallKit отдал сессию только в 17:20:57.12, и прежняя
    // строка «= true» на YES ничего не делала: весь звонок без звука.
    // Если блок уже числится включённым — перезапускаем его на активной сессии.
    if rtcSession.isAudioEnabled {
      rtcSession.isAudioEnabled = false
      os_log("event=call_audio.unit_restart_on_activate", log: slyDiagLog, type: .default)
    }
    rtcSession.isAudioEnabled = true
    setWebRtcEngineAvailable(true, reason: "did_activate")
  }

  // MARK: - Движок WebRTC и CallKit (30.11.2026)

  private var engineFallbackWork: DispatchWorkItem?
  private var callEndBackgroundTask: UIBackgroundTaskIdentifier = .invalid

  /// Звуковой модуль WebRTC из flutter_webrtc (тот же, что у звонков).
  private func webRtcAudioDeviceModule() -> RTCAudioDeviceModule? {
    guard
      let cls = NSClassFromString("FlutterWebRTCPlugin") as? NSObject.Type,
      cls.responds(to: NSSelectorFromString("sharedSingleton")),
      let plugin = cls.perform(NSSelectorFromString("sharedSingleton"))?
        .takeUnretainedValue() as? NSObject,
      let factory = plugin.value(forKey: "peerConnectionFactory") as? RTCPeerConnectionFactory
    else { return nil }
    return factory.audioDeviceModule
  }

  /// «Доступность» движка: пока NO, модуль запоминает запрос на звук, но
  /// движок не запускает; при YES — запускает. Так CallKit и WebRTC
  /// договариваются о порядке (сначала сессия, потом движок).
  private func setWebRtcEngineAvailable(_ available: Bool, reason: String) {
    if available {
      engineFallbackWork?.cancel()
      engineFallbackWork = nil
    }
    guard let adm = webRtcAudioDeviceModule() else {
      os_log(
        "event=call_audio.engine_availability_skipped reason=%{public}@ why=no_adm",
        log: slyDiagLog, type: .default, reason
      )
      return
    }
    let result = adm.setEngineAvailability(
      RTCAudioEngineAvailability(
        isInputAvailable: ObjCBool(available),
        isOutputAvailable: ObjCBool(available)
      )
    )
    os_log(
      "event=call_audio.engine_availability available=%{public}@ reason=%{public}@ result=%ld",
      log: slyDiagLog, type: .default,
      available ? "true" : "false", reason, result
    )
  }

  /// Страховка: CallKit не отдал сессию за 4 с — открываем движок сами,
  /// чтобы звонок не остался без звука навсегда.
  private func scheduleEngineAvailabilityFallback() {
    engineFallbackWork?.cancel()
    let work = DispatchWorkItem { [weak self] in
      self?.setWebRtcEngineAvailable(true, reason: "fallback_4s")
    }
    engineFallbackWork = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: work)
  }

  private func holdBackgroundTimeForCallEnd() {
    if callEndBackgroundTask != .invalid {
      UIApplication.shared.endBackgroundTask(callEndBackgroundTask)
    }
    callEndBackgroundTask = UIApplication.shared.beginBackgroundTask(
      withName: "secretly.call_end"
    ) { [weak self] in
      guard let self else { return }
      UIApplication.shared.endBackgroundTask(self.callEndBackgroundTask)
      self.callEndBackgroundTask = .invalid
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
      guard let self, self.callEndBackgroundTask != .invalid else { return }
      UIApplication.shared.endBackgroundTask(self.callEndBackgroundTask)
      self.callEndBackgroundTask = .invalid
    }
  }

  func provider(
    _ provider: CXProvider,
    didDeactivate audioSession: AVAudioSession
  ) {
    // Stop WebRTC's audio unit + tell RTCAudioSession CallKit deactivated the
    // session, then release it so other apps (Music, Siri) can resume.
    let rtcSession = RTCAudioSession.sharedInstance()
    rtcSession.isAudioEnabled = false
    rtcSession.audioSessionDidDeactivate(audioSession)
    do {
      try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
      os_log("event=callkit.audio_session.deactivated", log: slyDiagLog, type: .info)
    } catch {
      os_log(
        "event=callkit.audio_session.deactivate_failed err=%{public}@",
        log: slyDiagLog, type: .error,
        error.localizedDescription
      )
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "showIncomingNative":
      guard let arguments = CallArguments(arguments: call.arguments) else {
        result(
          FlutterError(
            code: "bad_args",
            message: "callId is required",
            details: nil
          )
        )
        return
      }
      showIncoming(arguments: arguments, result: result)

    case "hideIncomingNative":
      guard let arguments = CallArguments(arguments: call.arguments) else {
        result(nil)
        return
      }
      hideIncoming(arguments: arguments)
      result(nil)

    case "startOutgoingNative":
      guard let arguments = CallArguments(arguments: call.arguments) else {
        result(
          FlutterError(
            code: "bad_args",
            message: "callId is required",
            details: nil
          )
        )
        return
      }
      startOutgoing(arguments: arguments, result: result)

    case "showOngoingCallNative":
      guard let arguments = CallArguments(arguments: call.arguments) else {
        result(nil)
        return
      }
      showOngoing(arguments: arguments)
      result(nil)

    case "hideOngoingCallNative":
      guard let arguments = CallArguments(arguments: call.arguments) else {
        result(nil)
        return
      }
      hideOngoing(arguments: arguments)
      result(nil)

    case "setRingtoneMode":
      do {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(
          .playback,
          mode: .default,
          options: [.duckOthers, .allowBluetooth, .allowBluetoothA2DP]
        )
        try session.setActive(true)
      } catch {
        os_log(
          "event=callkit.ringtone_audio_mode_failed err=%{public}@",
          log: slyDiagLog, type: .error,
          error.localizedDescription
        )
      }
      result(nil)

    // In-call speaker button = OUTPUT ROUTE ONLY (single-owner audio, redesign
    // 2026-07-09). Persist the preference into `speakerOverrideEnabled` (consumed
    // by didActivate + audioSessionCategoryOptions) and re-apply only the output
    // port. We do NOT setCategory/setActive/bounce the unit here — that is
    // CallKit didActivate's job, and doing it on the speaker toggle stopped the
    // audio unit and fed the route-observer loop.
    case "setSpeakerEnabled":
      let enabled: Bool
      if let args = call.arguments as? [String: Any],
         let value = args["enabled"] as? Bool {
        enabled = value
      } else if let value = call.arguments as? Bool {
        enabled = value
      } else {
        result(
          FlutterError(
            code: "bad_args",
            message: "setSpeakerEnabled requires a Bool",
            details: nil
          )
        )
        return
      }
      // SINGLE-OWNER audio (redesign 2026-07-09): the speaker toggle is OUTPUT
      // ROUTE ONLY. The category + activation + unit are owned by CallKit
      // `didActivate`; we must NOT setCategory / setActive / bounce the unit here.
      // The old churn tore down the didActivate-established session (→ no audio,
      // esp. on incoming where it hit right as the remote track attached) and its
      // routeChange notifications fed the observer loop (→ flickering speaker
      // button). `speakerOverrideEnabled` is persisted and consumed by
      // `audioSessionCategoryOptions()` + `didActivate`, so the preference sticks
      // even if the immediate override no-ops because the session isn't active yet.
      speakerOverrideEnabled = enabled
      reapplyCallOutputRoute()
      result(true)

    case "clearAudioMode":
      do {
        try AVAudioSession.sharedInstance().setActive(
          false,
          options: [.notifyOthersOnDeactivation]
        )
      } catch {
      }
      result(nil)

    case "setCallActive":
      let active = (call.arguments as? Bool) ?? false
      isCallActive = active
      result(nil)

    case "reassertCallAudio":
      // Called from Dart the moment the call reaches CONNECTED (ICE up, remote
      // audio track flowing). Restart the unit ONCE so it renders the freshly
      // attached remote track (incoming: the track arrives after didActivate
      // enabled the unit against no track). Safe now that the route observer
      // ignores the resulting routeChange — it can no longer loop.
      restartCallAudioUnit()
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // Called directly from AppDelegate for VoIP push — bypasses the Flutter
  // method channel so the call UI appears even when the app is killed.
  // createdAtMs: signal creation timestamp from relay push payload (0 = unknown).
  //
  // PR-H 2026-05-20: CRITICAL — every code path here MUST end with a
  // `reportNewIncomingCall` invocation (directly or via `reportRejectedVoipPush`)
  // BEFORE the caller's completion handler runs. See Apple's PushKit
  // contract: silent rejection of a VoIP push → progressive token throttle
  // → token invalidation. Symptom in the field: «calls stopped arriving».
  func reportVoipIncomingCall(
    callId: String,
    callAttemptId: String,
    peerName: String,
    isVideo: Bool,
    createdAtMs: Int64 = 0
  ) {
    // Stale guard. We RAISED the window from 45 s to 60 s (Apple's APNs
    // SLA caps at ~30 s for high-priority pushes, so 60 s leaves 2× headroom
    // for genuine cell/WiFi handovers without trusting random clock skew).
    //
    // Additionally: if `ageMs` is *negative* (push is "from the future"),
    // the device clock and the relay clock disagree — distrust the
    // timestamp entirely rather than silently rejecting. Without this guard
    // a single NTP skew event would suppress every incoming call until the
    // device re-syncs.
    if createdAtMs > 0 {
      let ageMs = Int64(Date().timeIntervalSince1970 * 1000) - createdAtMs
      if ageMs > 60_000 {
        os_log(
          "event=voip_push.stale_reported_and_ended callId=%{public}@ ageMs=%ld",
          log: slyDiagLog, type: .info,
          String(callId.prefix(8)), ageMs
        )
        // Contract: still must report-then-end. Otherwise iOS throttles us.
        reportRejectedVoipPush(
          peerName: peerName.isEmpty ? "Secretly" : peerName,
          isVideo: isVideo,
          reason: "stale_age_\(ageMs)ms"
        )
        return
      } else if ageMs < -5_000 {
        // Wall-clock skew detected — log it but continue with normal
        // reporting (the call is presumably fresh).
        os_log(
          "event=voip_push.clock_skew_detected callId=%{public}@ ageMs=%ld",
          log: slyDiagLog, type: .info,
          String(callId.prefix(8)), ageMs
        )
      }
    }

    let rawArgs: [String: Any] = [
      "callId": callId,
      "callAttemptId": callAttemptId.isEmpty ? callId : callAttemptId,
      "peerName": peerName.isEmpty ? "Secretly" : peerName,
      "isVideo": isVideo,
    ]
    guard let args = CallArguments(arguments: rawArgs) else {
      // Even on parse failure: contract forces us to report. Use a synthetic
      // call that ends instantly so the user sees nothing but Apple is happy.
      reportRejectedVoipPush(
        peerName: peerName.isEmpty ? "Secretly" : peerName,
        isVideo: isVideo,
        reason: "args_parse_failed"
      )
      return
    }

    // Report to CallKit immediately (iOS requirement), then schedule a
    // short post-report window. Flutter will send hideIncomingNative if the
    // call was already terminated; otherwise CallKit stays open for the user.
    showIncoming(arguments: args) { _ in }
  }

  /// PR-H 2026-05-20: contract-compliant rejection helper for VoIP pushes
  /// that we want to drop (wrong type, stale, wrong wake_kind, parse error).
  ///
  /// Apple's PKPushRegistry contract requires `provider.reportNewIncomingCall`
  /// to be invoked synchronously inside the push handler — otherwise iOS
  /// throttles and ultimately invalidates the VoIP token. To honour the
  /// contract without showing a ghost ring, we:
  ///   1. Generate a brand-new UUID (no conflict with real calls).
  ///   2. Report a synthetic incoming call with a placeholder caller name.
  ///   3. In the completion callback (next runloop tick), end the call with
  ///      `.failed` so CallKit dismisses its UI before it ever paints.
  /// This pattern is used by Signal, Telegram, and Apple's own samples.
  func reportRejectedVoipPush(peerName: String, isVideo: Bool, reason: String) {
    let uuid = UUID()
    let update = CXCallUpdate()
    let safePeer = peerName.trimmingCharacters(in: .whitespacesAndNewlines)
    update.localizedCallerName = safePeer.isEmpty ? "Secretly" : safePeer
    update.remoteHandle = CXHandle(
      type: .generic,
      value: safePeer.isEmpty ? "Secretly" : safePeer
    )
    update.hasVideo = isVideo
    update.supportsDTMF = false
    update.supportsHolding = false
    update.supportsGrouping = false
    update.supportsUngrouping = false

    os_log(
      "event=voip_push.rejected_reported_then_ended reason=%{public}@",
      log: slyDiagLog, type: .info,
      reason
    )

    // Report first (Apple's contract), then end immediately. CallKit
    // collapses the UI before paint when end is reported synchronously.
    provider.reportNewIncomingCall(with: uuid, update: update) { [weak self] _ in
      // Use `Date()` in the future by 0 s so CallKit logs it as a normal
      // end, not a hang-up; .failed signals "call did not connect" which
      // does NOT add an entry to recents (we set includesCallsInRecents=false
      // anyway, so this is belt-and-braces).
      self?.provider.reportCall(with: uuid, endedAt: Date(), reason: .failed)
    }
  }

  private func startOutgoing(arguments: CallArguments, result: @escaping FlutterResult) {
    let callKey = Self.callKey(callId: arguments.callId, callAttemptId: arguments.callAttemptId)
    if let existing = callsByKey[callKey], !existing.isEnded {
      existing.peerName = arguments.peerName
      existing.isVideo = arguments.isVideo
      provider.reportCall(with: existing.uuid, updated: callUpdate(for: existing))
      result(nil)
      return
    }

    endAllCalls(except: callKey, reason: .remoteEnded)

    let context = NativeCallContext(arguments: arguments, uuid: UUID())
    context.isOutgoing = true
    callsByKey[callKey] = context
    keyByUuid[context.uuid] = callKey

    let handle = CXHandle(type: .generic, value: context.peerName)
    let action = CXStartCallAction(call: context.uuid, handle: handle)
    action.isVideo = context.isVideo
    let transaction = CXTransaction(action: action)
    callController.request(transaction) { [weak self] error in
      DispatchQueue.main.async {
        if let error = error {
          self?.cleanup(callKey: callKey)
          result(
            FlutterError(
              code: "callkit_start_failed",
              message: error.localizedDescription,
              details: nil
            )
          )
          return
        }
        self?.provider.reportCall(with: context.uuid, updated: self?.callUpdate(for: context) ?? CXCallUpdate())
        result(nil)
      }
    }
  }

  private func showIncoming(arguments: CallArguments, result: @escaping FlutterResult) {
    let callKey = Self.callKey(callId: arguments.callId, callAttemptId: arguments.callAttemptId)
    if let existing = callsByKey[callKey], !existing.isEnded {
      existing.peerName = arguments.peerName
      existing.isVideo = arguments.isVideo
      provider.reportCall(with: existing.uuid, updated: callUpdate(for: existing))
      result(nil)
      return
    }

    endAllCalls(except: callKey, reason: .remoteEnded)

    let context = NativeCallContext(arguments: arguments, uuid: UUID())
    callsByKey[callKey] = context
    keyByUuid[context.uuid] = callKey
    provider.reportNewIncomingCall(with: context.uuid, update: callUpdate(for: context)) { [weak self] error in
      if error != nil {
        self?.cleanup(callKey: callKey)
      }
      result(
        error == nil
          ? nil
          : FlutterError(
              code: "callkit_show_failed",
              message: error?.localizedDescription ?? "Failed to show incoming call",
              details: nil
            )
      )
    }
  }

  private func hideIncoming(arguments: CallArguments) {
    let callKey = Self.callKey(callId: arguments.callId, callAttemptId: arguments.callAttemptId)
    guard let context = callsByKey[callKey], !context.isEnded else {
      return
    }
    if context.wasAnswered || context.isConnected {
      return
    }
    end(callKey: callKey, reason: .remoteEnded)
  }

  private func showOngoing(arguments: CallArguments) {
    let callKey = Self.callKey(callId: arguments.callId, callAttemptId: arguments.callAttemptId)
    guard let context = callsByKey[callKey], !context.isEnded else {
      return
    }
    context.peerName = arguments.peerName
    context.isVideo = arguments.isVideo
    context.wasAnswered = true
    context.isConnected = true
    provider.reportCall(with: context.uuid, updated: callUpdate(for: context))
    if context.isOutgoing {
      provider.reportOutgoingCall(with: context.uuid, connectedAt: Date())
    }
  }

  private func hideOngoing(arguments: CallArguments) {
    let callKey = Self.callKey(callId: arguments.callId, callAttemptId: arguments.callAttemptId)
    end(callKey: callKey, reason: .remoteEnded)
  }

  private func context(for uuid: UUID) -> NativeCallContext? {
    guard let callKey = keyByUuid[uuid] else {
      return nil
    }
    return callsByKey[callKey]
  }

  private func callUpdate(for context: NativeCallContext) -> CXCallUpdate {
    let update = CXCallUpdate()
    update.localizedCallerName = context.peerName
    update.remoteHandle = CXHandle(type: .generic, value: context.peerName)
    update.hasVideo = context.isVideo
    update.supportsDTMF = false
    update.supportsHolding = false
    update.supportsGrouping = false
    update.supportsUngrouping = false
    return update
  }

  private func end(callKey: String, reason: CXCallEndedReason) {
    guard let context = callsByKey[callKey], !context.isEnded else {
      return
    }
    context.isEnded = true
    provider.reportCall(with: context.uuid, endedAt: Date(), reason: reason)
    cleanup(callKey: callKey)
  }

  private func endAllCalls(except exemptCallKey: String, reason: CXCallEndedReason) {
    let keysToEnd = callsByKey.keys.filter { $0 != exemptCallKey }
    for callKey in keysToEnd {
      end(callKey: callKey, reason: reason)
    }
  }

  // Bug: if the app is force-killed (or "clear from recents") while a call
  // was ringing/active, CallKit's OWN call registry survives the process
  // death — it's owned by the OS, not by `callsByKey` (a plain in-memory
  // dict that's always empty on a fresh launch and can't reflect anything
  // from a previous run). On relaunch this stale registration can resurface
  // as an unanswerable "incoming call" UI with no live Dart-side session
  // behind it. CXCallObserver reflects the OS's real, current call list
  // regardless of which process instance originally reported them, so this
  // runs once at init and ends anything already there before we report any
  // new call of our own.
  private func clearStaleCallKitState() {
    let staleCalls = CXCallObserver().calls
    guard !staleCalls.isEmpty else { return }
    for call in staleCalls {
      provider.reportCall(with: call.uuid, endedAt: Date(), reason: .failed)
    }
  }

  private func cleanup(callKey: String) {
    guard let context = callsByKey.removeValue(forKey: callKey) else {
      return
    }
    keyByUuid.removeValue(forKey: context.uuid)
    // Reset once no calls remain: speaker preference (so the NEXT call starts at
    // the earpiece; Flutter re-sets speaker for a video call), AND `isCallActive`
    // — the master gate for all three audio observers. Previously only Dart's
    // `setCallActive(false)` disarmed them, so a missed/late disarm left the route
    // observer live after the call and a post-call route change re-activated a
    // call audio session (redesign 2026-07-09, docs/CALL_AUDIT_2026-07-09.md).
    if callsByKey.isEmpty {
      speakerOverrideEnabled = false
      isCallActive = false
    }
  }

  private func emit(action: String, context: NativeCallContext) {
    let payload: [String: Any] = [
      "action": action,
      "callId": context.callId,
      "callAttemptId": context.callAttemptId,
    ]
    if let eventSink {
      eventSink(payload)
      return
    }
    pendingEvents.append(payload)
    if pendingEvents.count > 12 {
      pendingEvents.removeFirst(pendingEvents.count - 12)
    }
  }

  private func flushPendingEvents() {
    guard let eventSink, !pendingEvents.isEmpty else {
      return
    }
    let buffered = pendingEvents
    pendingEvents.removeAll(keepingCapacity: true)
    for payload in buffered {
      eventSink(payload)
    }
  }

  private static func callKey(callId: String, callAttemptId: String) -> String {
    let normalizedCallId = callId.trimmingCharacters(in: .whitespacesAndNewlines)
    let normalizedAttemptId = callAttemptId.trimmingCharacters(in: .whitespacesAndNewlines)
    let effectiveAttemptId = normalizedAttemptId.isEmpty ? normalizedCallId : normalizedAttemptId
    return normalizedCallId + "::" + effectiveAttemptId
  }
}

/// FlutterViewController whose status-bar style follows the IN-APP theme pushed
/// from Dart — NOT the iOS system appearance. Without this, iOS ignores Flutter's
/// `SystemUiOverlayStyle` in some configs (e.g. the phone is in system-DARK mode
/// but the user picked the app's in-app LIGHT theme → a white status bar on a
/// light screen). Dart sends the value over the `secretly/system_ui`
/// `setLightStatusBar` channel (the same one Android uses). `light == true` ⇒
/// light bars ⇒ DARK status text (correct for the app's light theme); `false` ⇒
/// light/white status text for the dark theme. Updates live on theme switch.
class StatusBarFlutterViewController: FlutterViewController {
  private var lightStatusBar = true {
    didSet {
      if oldValue != lightStatusBar {
        setNeedsStatusBarAppearanceUpdate()
      }
    }
  }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    if #available(iOS 13.0, *) {
      return lightStatusBar ? .darkContent : .lightContent
    }
    return lightStatusBar ? .default : .lightContent
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    let channel = FlutterMethodChannel(
      name: "secretly/system_ui",
      binaryMessenger: binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "setLightStatusBar" else {
        result(FlutterMethodNotImplemented)
        return
      }
      if let args = call.arguments as? [String: Any],
        let light = args["light"] as? Bool
      {
        self?.lightStatusBar = light
      }
      result(nil)
    }
  }
}

/// Название и исполнитель песни — системным разбором (AVFoundation).
enum SecretlyMusicTags {
  /// `["title": …, "artist": …]` — или `nil`, если система тегов не нашла.
  static func read(path: String) async -> [String: String]? {
    let asset = AVURLAsset(url: URL(fileURLWithPath: path))
    guard let items = try? await asset.load(.commonMetadata) else { return nil }
    var out: [String: String] = [:]
    if let title = await firstString(in: items, id: .commonIdentifierTitle) {
      out["title"] = title
    }
    if let artist = await firstString(in: items, id: .commonIdentifierArtist) {
      out["artist"] = artist
    }
    return out.isEmpty ? nil : out
  }

  /// Обложка песни (04.12.2026): картинка из самого файла (ID3 APIC / MP4
  /// covr) квадратом не больше 256 px, JPEG — или `nil`.
  static func artwork(path: String) async -> Data? {
    let asset = AVURLAsset(url: URL(fileURLWithPath: path))
    guard let items = try? await asset.load(.commonMetadata) else { return nil }
    for item in AVMetadataItem.metadataItems(
      from: items, filteredByIdentifier: .commonIdentifierArtwork)
    {
      guard let raw = try? await item.load(.dataValue),
        let image = UIImage(data: raw), let cg = image.cgImage
      else { continue }
      let side = min(cg.width, cg.height)
      guard side > 0,
        let square = cg.cropping(
          to: CGRect(
            x: (cg.width - side) / 2, y: (cg.height - side) / 2,
            width: side, height: side))
      else { continue }
      let target = CGFloat(min(side, 256))
      let format = UIGraphicsImageRendererFormat()
      format.scale = 1
      let renderer = UIGraphicsImageRenderer(
        size: CGSize(width: target, height: target), format: format)
      let scaled = renderer.image { _ in
        UIImage(cgImage: square).draw(
          in: CGRect(x: 0, y: 0, width: target, height: target))
      }
      if let jpeg = scaled.jpegData(compressionQuality: 0.85) { return jpeg }
    }
    return nil
  }

  private static func firstString(
    in items: [AVMetadataItem],
    id: AVMetadataIdentifier
  ) async -> String? {
    for item in AVMetadataItem.metadataItems(from: items, filteredByIdentifier: id) {
      guard let value = try? await item.load(.stringValue) else { continue }
      let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
      if !trimmed.isEmpty { return trimmed }
    }
    return nil
  }
}

/// Т10 (29.10.2026): сцена приложения на явном движке.
///
/// Не `FlutterSceneDelegate`: тот создаёт окно из сториборда со своим
/// (неявным) движком, а нам нужен движок, который уже работает с
/// `didFinishLaunching` — иначе при пробуждении пушем Dart не запущен (см.
/// `AppDelegate.flutterEngine`). События сцены раздаются плагинам через
/// `FlutterPluginSceneLifeCycleDelegate` — так Flutter велит делать без
/// наследования (`FlutterSceneLifeCycleProvider`). Мост «активно / фон» для
/// заслонки и старых плагинов — в `AppDelegate.observeSceneLifecycle`.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate, FlutterSceneLifeCycleProvider {
  var window: UIWindow?
  let sceneLifeCycleDelegate = FlutterPluginSceneLifeCycleDelegate()

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene,
      let app = UIApplication.shared.delegate as? AppDelegate
    else { return }
    let window = UIWindow(windowScene: windowScene)
    window.rootViewController = FlutterViewController(
      engine: app.flutterEngine,
      nibName: nil,
      bundle: nil
    )
    self.window = window
    // Старый код и плагины ищут окно через `UIApplication.shared.delegate.window`.
    app.window = window
    window.makeKeyAndVisible()
    _ = sceneLifeCycleDelegate.registerSceneLifeCycle(with: app.flutterEngine)
    sceneLifeCycleDelegate.scene(scene, willConnectTo: session, options: connectionOptions)
    app.bufferSceneLaunchNotification(connectionOptions)
  }

  func sceneDidDisconnect(_ scene: UIScene) {
    sceneLifeCycleDelegate.sceneDidDisconnect(scene)
    if let app = UIApplication.shared.delegate as? AppDelegate {
      _ = sceneLifeCycleDelegate.unregisterSceneLifeCycle(with: app.flutterEngine)
    }
  }

  func sceneWillEnterForeground(_ scene: UIScene) {
    sceneLifeCycleDelegate.sceneWillEnterForeground(scene)
  }

  func sceneDidBecomeActive(_ scene: UIScene) {
    sceneLifeCycleDelegate.sceneDidBecomeActive(scene)
    (UIApplication.shared.delegate as? AppDelegate)?.shareInbox.drain()
  }

  func sceneWillResignActive(_ scene: UIScene) {
    sceneLifeCycleDelegate.sceneWillResignActive(scene)
  }

  func sceneDidEnterBackground(_ scene: UIScene) {
    sceneLifeCycleDelegate.sceneDidEnterBackground(scene)
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    let shareLinks = URLContexts.filter {
      $0.url.scheme == "secretly" && $0.url.host == "share-inbox"
    }
    if !shareLinks.isEmpty {
      (UIApplication.shared.delegate as? AppDelegate)?.shareInbox.drain()
    }
    let rest = URLContexts.subtracting(shareLinks)
    if !rest.isEmpty {
      sceneLifeCycleDelegate.scene(scene, openURLContexts: rest)
    }
  }

  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    sceneLifeCycleDelegate.scene(scene, continue: userActivity)
  }

  func windowScene(
    _ windowScene: UIWindowScene,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    sceneLifeCycleDelegate.windowScene(
      windowScene,
      performActionFor: shortcutItem,
      completionHandler: completionHandler
    )
  }
}


/// Забирает «Поделиться» из общей папки группы и отдаёт в Dart (см.
/// `AppDelegate.attachShareInboxChannel`). Пока Dart не подписан — копит.
final class ShareInboxStreamHandler: NSObject, FlutterStreamHandler {
  private let groupId = "group.com.secretly.messenger"
  private var sink: FlutterEventSink?
  private var pending: [[String: Any]] = []

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    for payload in pending { events(payload) }
    pending.removeAll()
    drain()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  func drain() {
    // Аудит 27.11.2026, п. 17: пока Dart не подписан, ничего не трогаем.
    // Раньше файлы уходили из папки группы в память процесса — закрытие
    // приложения до подписки Dart теряло всю пачку. onListen зовёт drain().
    guard sink != nil else { return }
    let fm = FileManager.default
    guard let root = fm.containerURL(forSecurityApplicationGroupIdentifier: groupId) else { return }
    let inbox = root.appendingPathComponent("ShareInbox", isDirectory: true)
    guard let entries = try? fm.contentsOfDirectory(
      at: inbox,
      includingPropertiesForKeys: [.creationDateKey],
      options: [.skipsHiddenFiles]
    ) else { return }
    let ordered = entries.sorted { a, b in
      let da = (try? a.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
      let db = (try? b.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
      return da < db
    }
    for dir in ordered {
      let manifestURL = dir.appendingPathComponent("manifest.json")
      guard let data = try? Data(contentsOf: manifestURL),
        let manifest = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
      else {
        // Расширение ещё пишет или запись испорчена: старше суток — убрать.
        if let created = try? dir.resourceValues(forKeys: [.creationDateKey]).creationDate,
          Date().timeIntervalSince(created) > 86_400
        {
          try? fm.removeItem(at: dir)
        }
        continue
      }
      let local = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("share_in", isDirectory: true)
        .appendingPathComponent(dir.lastPathComponent, isDirectory: true)
      try? fm.createDirectory(at: local, withIntermediateDirectories: true)
      var files: [[String: String]] = []
      // Аудит п. 17: не перенесённый файл молча пропускался, а папка
      // удалялась вместе с ним. Теперь: исходник цел — остаётся в папке до
      // следующего раза; исходника нет — считается в `failed`, и человек
      // видит «Файл больше недоступен».
      var leftover: [[String: String]] = []
      var failed = (manifest["failed"] as? Int) ?? 0
      for f in (manifest["files"] as? [[String: String]]) ?? [] {
        guard let path = f["path"] else {
          failed += 1
          continue
        }
        let src = URL(fileURLWithPath: path)
        let dst = local.appendingPathComponent(src.lastPathComponent)
        try? fm.removeItem(at: dst)
        if (try? fm.moveItem(at: src, to: dst)) != nil {
          files.append([
            "path": dst.path,
            "name": f["name"] ?? dst.lastPathComponent,
            "mime": f["mime"] ?? "",
          ])
        } else if fm.fileExists(atPath: src.path) {
          leftover.append(f)
        } else {
          failed += 1
        }
      }
      let created = (try? dir.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
      let tooOld = Date().timeIntervalSince(created) > 86_400
      if leftover.isEmpty || tooOld {
        failed += tooOld ? leftover.count : 0
        try? fm.removeItem(at: dir)
      } else {
        // Остаток — на следующий раз; текст уже уходит с этой пачкой.
        var rest = manifest
        rest["files"] = leftover
        rest["text"] = ""
        rest["failed"] = 0
        if let data = try? JSONSerialization.data(withJSONObject: rest) {
          try? data.write(to: manifestURL, options: .atomic)
        }
      }
      let text = (manifest["text"] as? String) ?? ""
      if files.isEmpty && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && failed == 0 {
        continue
      }
      var payload: [String: Any] = ["files": files, "text": text]
      if failed > 0 { payload["failed"] = failed }
      if let sink {
        sink(payload)
      } else {
        pending.append(payload)
      }
    }
  }
}

/// Распознавание речи Apple на устройстве (29.11.2026). Отдаёт куски
/// `[{"text", "start", "end"}]` (секунды) или строку-причину отказа.
///
/// Порядок: SpeechTranscriber (iOS 26+, лучший, но языков мало — русского
/// нет), DictationTranscriber (iOS 26+, языки диктовки — русский, украинский
/// есть), SFSpeechRecognizer с requiresOnDeviceRecognition (iOS 15+).
enum SecretlySpeech {
  /// Задачи старого пути держатся здесь до конца: распознаватель,
  /// отпущенный раньше времени, молча отменяет задачу.
  private static var live: [UUID: (SFSpeechRecognizer, SFSpeechRecognitionTask?)] = [:]
  private static let lock = NSLock()

  static func locale(for language: String) -> Locale {
    switch language.lowercased() {
    case "ru": return Locale(identifier: "ru-RU")
    case "uk": return Locale(identifier: "uk-UA")
    case "en": return Locale(identifier: "en-US")
    case "de": return Locale(identifier: "de-DE")
    case "fr": return Locale(identifier: "fr-FR")
    case "es": return Locale(identifier: "es-ES")
    case "pt": return Locale(identifier: "pt-BR")
    case "pl": return Locale(identifier: "pl-PL")
    case "it": return Locale(identifier: "it-IT")
    case "tr": return Locale(identifier: "tr-TR")
    case "kk": return Locale(identifier: "kk-KZ")
    default: return Locale(identifier: language)
    }
  }

  static func supports(language: String, completion: @escaping (Bool) -> Void) {
    let want = locale(for: language)
    if #available(iOS 26.0, *) {
      Task.detached {
        let speech = await SpeechTranscriber.supportedLocales
        let dictation = await DictationTranscriber.supportedLocales
        if pick(want, in: speech) != nil || pick(want, in: dictation) != nil {
          completion(true)
        } else {
          completion(legacySupports(want))
        }
      }
      return
    }
    completion(legacySupports(want))
  }

  private static func legacySupports(_ locale: Locale) -> Bool {
    guard let r = SFSpeechRecognizer(locale: locale) else { return false }
    return r.supportsOnDeviceRecognition
  }

  @available(iOS 26.0, *)
  private static func pick(_ want: Locale, in supported: [Locale]) -> Locale? {
    let code = want.language.languageCode?.identifier
    let region = want.region?.identifier
    if let exact = supported.first(where: {
      $0.language.languageCode?.identifier == code && $0.region?.identifier == region
    }) {
      return exact
    }
    return supported.first(where: { $0.language.languageCode?.identifier == code })
  }

  static func transcribe(
    path: String, language: String, completion: @escaping (Any?) -> Void
  ) {
    let url = URL(fileURLWithPath: path)
    let want = locale(for: language)
    if #available(iOS 26.0, *) {
      Task.detached {
        var why = "modern: no locale"
        do {
          if let segs = try await modernTranscribe(url: url, want: want), !segs.isEmpty {
            completion(segs)
            return
          }
        } catch {
          why = "modern: \(error)"
        }
        legacyTranscribe(url: url, locale: want, prior: why, completion: completion)
      }
      return
    }
    legacyTranscribe(url: url, locale: want, prior: "ios<26", completion: completion)
  }

  @available(iOS 26.0, *)
  private static func modernTranscribe(url: URL, want: Locale) async throws
    -> [[String: Any]]?
  {
    if let loc = pick(want, in: await SpeechTranscriber.supportedLocales) {
      let module = SpeechTranscriber(
        locale: loc,
        transcriptionOptions: [],
        reportingOptions: [],
        attributeOptions: [.audioTimeRange])
      if let install = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
        try await install.downloadAndInstall()
      }
      let analyzer = SpeechAnalyzer(modules: [module])
      let collect = Task { () -> [[String: Any]] in
        var out: [[String: Any]] = []
        for try await r in module.results {
          let text = String(r.text.characters)
          if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
          out.append(["text": text, "start": r.range.start.seconds, "end": r.range.end.seconds])
        }
        return out
      }
      try await run(analyzer, url: url)
      return try await collect.value
    }
    if let loc = pick(want, in: await DictationTranscriber.supportedLocales) {
      let module = DictationTranscriber(
        locale: loc,
        contentHints: [],
        transcriptionOptions: [.punctuation],
        reportingOptions: [],
        attributeOptions: [.audioTimeRange])
      if let install = try await AssetInventory.assetInstallationRequest(supporting: [module]) {
        try await install.downloadAndInstall()
      }
      let analyzer = SpeechAnalyzer(modules: [module])
      let collect = Task { () -> [[String: Any]] in
        var out: [[String: Any]] = []
        for try await r in module.results {
          let text = String(r.text.characters)
          if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
          out.append(["text": text, "start": r.range.start.seconds, "end": r.range.end.seconds])
        }
        return out
      }
      try await run(analyzer, url: url)
      return try await collect.value
    }
    return nil
  }

  @available(iOS 26.0, *)
  private static func run(_ analyzer: SpeechAnalyzer, url: URL) async throws {
    let file = try AVAudioFile(forReading: url)
    if let last = try await analyzer.analyzeSequence(from: file) {
      try await analyzer.finalizeAndFinish(through: last)
    } else {
      await analyzer.cancelAndFinishNow()
    }
  }

  private static func legacyTranscribe(
    url: URL, locale: Locale, prior: String,
    completion: @escaping (Any?) -> Void
  ) {
    SFSpeechRecognizer.requestAuthorization { status in
      guard status == .authorized else {
        completion("\(prior); legacy: auth \(status.rawValue)")
        return
      }
      guard let recognizer = SFSpeechRecognizer(locale: locale) else {
        completion("\(prior); legacy: no recognizer")
        return
      }
      guard recognizer.supportsOnDeviceRecognition else {
        completion("\(prior); legacy: no on-device")
        return
      }
      let request = SFSpeechURLRecognitionRequest(url: url)
      // 🔴 Только на телефоне: без этого Apple отправила бы звук на сервер.
      request.requiresOnDeviceRecognition = true
      request.shouldReportPartialResults = false
      request.taskHint = .dictation
      if #available(iOS 16.0, *) {
        request.addsPunctuation = true
      }
      let id = UUID()
      var finished = false
      func finish(_ value: Any?) {
        lock.lock()
        let first = !finished
        finished = true
        live[id] = nil
        lock.unlock()
        if first { completion(value) }
      }
      let task = recognizer.recognitionTask(with: request) { res, err in
        if let res = res, res.isFinal {
          let t = res.bestTranscription
          let end = t.segments.last.map { $0.timestamp + $0.duration } ?? 0
          finish([["text": t.formattedString, "start": 0.0, "end": end]])
          return
        }
        if let err = err { finish("\(prior); legacy: \(err.localizedDescription)") }
      }
      lock.lock()
      if !finished { live[id] = (recognizer, task) }
      lock.unlock()
    }
  }
}

// MARK: - Умные правки ✨ (Э4 «Студии текста», 29.11.2026)

extension AppDelegate {
  /// Канал `secretly/smart_edit`: правка черновика моделью Apple НА ТЕЛЕФОНЕ.
  /// 🔴 Только SystemLanguageModel (на устройстве). Облачную модель Apple
  /// (PrivateCloudComputeLanguageModel, iOS 27) не трогать никогда.
  fileprivate func attachSmartEditChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "secretly/smart_edit", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        let args = call.arguments as? [String: Any]
        let language = (args?["language"] as? String) ?? ""
        // 🔴 Ответ во Flutter — только с главного потока.
        let reply: (Any?) -> Void = { value in
          DispatchQueue.main.async { result(value) }
        }
        switch call.method {
        case "availability":
          reply(SecretlySmartEdit.availability(language: language))
        case "run":
          guard let system = args?["system"] as? String,
                let prompt = args?["prompt"] as? String,
                !prompt.isEmpty else {
            reply(["error": "bad_args"])
            return
          }
          let temperature = (args?["temperature"] as? Double) ?? 0.5
          SecretlySmartEdit.run(
            system: system, prompt: prompt, language: language,
            temperature: temperature, completion: reply)
        case "download":
          // Модель Apple ставит система вместе с Apple Intelligence.
          reply(false)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }
}

/// Apple Foundation Models на устройстве (iOS 26+, iPhone 15 Pro и новее с
/// включённым Apple Intelligence). Ниже iOS 26 и без модели — отказ, Dart
/// прячет ✨.
enum SecretlySmartEdit {
  static let actions = [
    "fixErrors", "shorter", "clearer", "formal", "friendly", "asList", "summary", "custom",
  ]

  static func availability(language: String) -> [String: Any] {
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      let model = SystemLanguageModel.default
      switch model.availability {
      case .available:
        if !language.isEmpty, !model.supportsLocale(SecretlySpeech.locale(for: language)) {
          return ["available": false, "reason": "unsupported_language"]
        }
        return ["available": true, "actions": actions]
      case .unavailable(let why):
        let reason: String
        switch why {
        case .deviceNotEligible: reason = "unsupported_device"
        case .appleIntelligenceNotEnabled: reason = "apple_intelligence_off"
        case .modelNotReady: reason = "model_not_ready"
        @unknown default: reason = "unsupported_device"
        }
        return ["available": false, "reason": reason]
      }
    }
    return ["available": false, "reason": "os_too_old"]
    #else
    return ["available": false, "reason": "os_too_old"]
    #endif
  }

  /// Отдаёт строку-ответ или `["error": код]`. Отклик — с фонового потока.
  static func run(
    system: String, prompt: String, language: String, temperature: Double,
    completion: @escaping (Any?) -> Void
  ) {
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      // Правка чужого (своего) текста: ослабленные фильтры для
      // преобразования, иначе модель отказывает на обычной переписке.
      let model = SystemLanguageModel(
        useCase: .general, guardrails: .permissiveContentTransformations)
      guard case .available = model.availability else {
        completion(["error": "model_not_ready"])
        return
      }
      if !language.isEmpty, !model.supportsLocale(SecretlySpeech.locale(for: language)) {
        completion(["error": "unsupported_language"])
        return
      }
      Task.detached(priority: .userInitiated) {
        do {
          let session = LanguageModelSession(model: model, instructions: system)
          let options = GenerationOptions(temperature: temperature)
          let response = try await session.respond(to: prompt, options: options)
          completion(response.content)
        } catch {
          completion(["error": errorCode(error)])
        }
      }
      return
    }
    #endif
    completion(["error": "os_too_old"])
  }

  #if canImport(FoundationModels)
  @available(iOS 26.0, *)
  private static func errorCode(_ error: Error) -> String {
    if let e = error as? LanguageModelSession.GenerationError {
      switch e {
      case .exceededContextWindowSize: return "too_long"
      case .unsupportedLanguageOrLocale: return "unsupported_language"
      case .guardrailViolation, .refusal: return "refused"
      case .rateLimited, .concurrentRequests: return "busy"
      case .assetsUnavailable: return "model_not_ready"
      default: return "failed"
      }
    }
    // iOS 27 бросает новые типы ошибок (LanguageModelError) — по имени.
    let text = String(describing: error)
    if text.contains("contextSize") || text.contains("ContextWindow") { return "too_long" }
    if text.contains("unsupportedLanguage") { return "unsupported_language" }
    if text.contains("guardrail") || text.contains("refusal") { return "refused" }
    if text.contains("rateLimited") || text.contains("concurrent") { return "busy" }
    if text.contains("assetsUnavailable") { return "model_not_ready" }
    if text.contains("timeout") { return "timeout" }
    return "failed"
  }
  #endif
}
