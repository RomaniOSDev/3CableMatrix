//
//  OneSignalManager.swift
//  3CableMatrix
//
//  Created by Toby Grosss on 12.02.2026.
//

import UIKit
import OneSignalFramework
import AppsFlyerLib

final class OneSignalManager {
    static let shared = OneSignalManager()

    private let appId = "9b7f2d16-4d8a-451d-aeb2-6142be5425c8"
    private var storedLaunchOptions: [UIApplication.LaunchOptionsKey: Any]?
    private var hasInitialized = false
    private var pendingAppsFlyerId: String?

    private init() {}

    func storeLaunchOptions(_ options: [UIApplication.LaunchOptionsKey: Any]?) {
        storedLaunchOptions = options
    }

    func configure() {
        guard !hasInitialized else { return }
        hasInitialized = true

        OneSignal.initialize(appId, withLaunchOptions: storedLaunchOptions)
        OneSignal.Notifications.requestPermission(
            { accepted in
                print("OneSignal push permission: \(accepted)")
            },
            fallbackToSettings: true
        )

        performLogin()
    }

    func login(appsFlyerId: String?) {
        if let id = appsFlyerId, !id.isEmpty {
            pendingAppsFlyerId = id
            if hasInitialized {
                performLogin()
            }
        }
    }

    private func performLogin() {
        let id = pendingAppsFlyerId ?? AppsFlyerLib.shared().getAppsFlyerUID()
        guard !id.isEmpty else { return }
        OneSignal.login(id)
        pendingAppsFlyerId = nil
    }
}
