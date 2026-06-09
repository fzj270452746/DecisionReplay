
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let ws = (scene as? UIWindowScene) else { return }
        let w = UIWindow(windowScene: ws)
        w.rootViewController = RootVC()
        w.makeKeyAndVisible()
        window = w
        ReplayEngine.shared.requestPermission()
    }
}

