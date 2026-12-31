import Flutter
import UIKit
import Firebase // Garde bien cet import

@main
@objc class AppDelegate: FlutterAppDelegate { // Simplification de la classe
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // --- ÉTAPE CRUCIALE : Initialisation de Firebase ---
    if FirebaseApp.app() == nil {
        FirebaseApp.configure()
    }
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Si tu as besoin de l'engine implicite pour des raisons spécifiques, 
  // tu peux le garder, sinon la version ci-dessus est la plus stable pour Flutter + Firebase.
}