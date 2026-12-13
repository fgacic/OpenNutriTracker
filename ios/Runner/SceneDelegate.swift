import UIKit
import app_links

/// UIScene lifecycle stub introduced as part of the iOS UIScene migration
/// (Apple is making scene support mandatory in upcoming iOS releases). The
/// app is intentionally single-window — `UIApplicationSupportsMultipleScenes`
/// is `false` in Info.plist — so user-visible behaviour is identical to the
/// pre-migration AppDelegate-only world.
///
/// The window itself is still loaded from `Main.storyboard` (referenced via
/// `UISceneStoryboardFile` in Info.plist), whose initial view controller is
/// `FlutterViewController`. iOS instantiates this delegate, attaches the
/// loaded window to it, and dispatches scene-lifecycle events here.
///
/// `flutter_local_notifications` and the rest of the plugin chain continue
/// to receive lifecycle events through `AppDelegate`. URL opens are the
/// exception: with a scene, iOS delivers them only to the scene delegate,
/// so they are forwarded to `app_links` by hand (recipe import links,
/// `opennutritracker://import?code=...`). app_links queues links that
/// arrive before Dart listens, so a cold-start link is not lost.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    // Cold start: the link that launched the app.
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        forward(connectionOptions.urlContexts)
    }

    // App already running.
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        forward(URLContexts)
    }

    private func forward(_ contexts: Set<UIOpenURLContext>) {
        for context in contexts {
            AppLinks.shared.handleLink(url: context.url)
        }
    }
}
