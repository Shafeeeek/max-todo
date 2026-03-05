//
//  AuthManager.swift
//  max
//
//  Holds the currently logged-in user and persists session via AppStorage.
//

import SwiftUI
import SwiftData

@Observable
final class AuthManager {
    var currentUserEmail: String? = nil
    var isLoggedIn: Bool          = false

    // Persist session across app launches
    private let sessionKey = "loggedInEmail"

    init() {
        if let saved = UserDefaults.standard.string(forKey: sessionKey) {
            currentUserEmail = saved
            isLoggedIn       = true
        }
    }

    func login(email: String) {
        currentUserEmail = email.lowercased()
        isLoggedIn       = true
        UserDefaults.standard.set(currentUserEmail, forKey: sessionKey)
    }

    func logout() {
        currentUserEmail = nil
        isLoggedIn       = false
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }
}
