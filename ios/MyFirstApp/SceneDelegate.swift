import UIKit
import React
import React_RCTAppDelegate
import ReactAppDependencyProvider

class SceneDelegate: RCTDefaultReactNativeFactoryDelegate, UIWindowSceneDelegate {
  var window: UIWindow?
  var reactNativeFactory: RCTReactNativeFactory?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else {
      return
    }

    if dependencyProvider == nil {
      dependencyProvider = RCTAppDependencyProvider()
    }

    let factory: RCTReactNativeFactory
    if let existingFactory = reactNativeFactory {
      factory = existingFactory
    } else {
      let newFactory = RCTReactNativeFactory(delegate: self)
      reactNativeFactory = newFactory
      factory = newFactory
    }

    let window = UIWindow(windowScene: windowScene)
    self.window = window

    let appDelegate = UIApplication.shared.delegate as? AppDelegate
    appDelegate?.window = window

    let launchOptions = Self.makeLaunchOptions(
      from: connectionOptions,
      appLaunchOptions: appDelegate?.launchOptions
    )

    factory.startReactNative(
      withModuleName: "MyFirstApp",
      in: window,
      launchOptions: launchOptions
    )
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    for context in URLContexts {
      _ = RCTLinkingManager.application(
        UIApplication.shared,
        open: context.url,
        options: [:]
      )
    }
  }

  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    _ = RCTLinkingManager.application(
      UIApplication.shared,
      continue: userActivity,
      restorationHandler: { _ in }
    )
  }

  override func sourceURL(for bridge: RCTBridge) -> URL? {
    self.bundleURL()
  }

  override func bundleURL() -> URL? {
#if DEBUG
    RCTBundleURLProvider.sharedSettings().jsBundleURL(forBundleRoot: "index")
#else
    Bundle.main.url(forResource: "main", withExtension: "jsbundle")
#endif
  }

  private static func makeLaunchOptions(
    from connectionOptions: UIScene.ConnectionOptions,
    appLaunchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> [UIApplication.LaunchOptionsKey: Any]? {
    var launchOptions = appLaunchOptions ?? [:]

    if let url = connectionOptions.urlContexts.first?.url {
      launchOptions[.url] = url
    }

    if let userActivity = connectionOptions.userActivities.first {
      let userActivityDict: [String: Any] = [
        UIApplication.LaunchOptionsKey.userActivityType.rawValue: userActivity.activityType,
        "UIApplicationLaunchOptionsUserActivityKey": userActivity,
      ]
      launchOptions[.userActivityDictionary] = userActivityDict
    }

    return launchOptions.isEmpty ? nil : launchOptions
  }
}
