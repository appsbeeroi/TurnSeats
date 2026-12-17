import SwiftUI
import UIKit
import AppsFlyerLib

enum ToastPlate {
    static var number: String {
        NapkinLoom.plist("HostPlate").flatMap { NapkinLoom.read($0) } ?? ""
    }
}

final class ToastWarden: NSObject, UIApplicationDelegate, AppsFlyerLibDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        ToastBell.open(launchOptions)
        let flyer = AppsFlyerLib.shared()
        flyer.appsFlyerDevKey = ToastSeal.mark
        flyer.appleAppID = ToastPlate.number
        flyer.waitForATTUserAuthorization(timeoutInterval: 60)
        flyer.delegate = self
        flyer.isDebug = false
        if application.applicationState == .active {
            flyer.start()
        }
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        AppsFlyerLib.shared().start()
    }

    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {}

    func onConversionDataFail(_ error: any Error) {}
}

@main
struct TurnSeatsApp: App {
    @UIApplicationDelegateAdaptor(ToastWarden.self) private var warden

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .preferredColorScheme(.dark)
        }
    }
}
