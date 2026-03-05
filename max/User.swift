//
//  User.swift
//  max
//
//  SwiftData model — acts as the local database table for users.
//

import SwiftUI
import SwiftData
import CryptoKit

@Model
final class User {
    @Attribute(.unique) var email: String
    var name: String
    var passwordHash: String
    var createdAt: Date

    init(name: String, email: String, passwordHash: String) {
        self.name         = name
        self.email        = email.lowercased().trimmingCharacters(in: .whitespaces)
        self.passwordHash = passwordHash
        self.createdAt    = Date()
    }

    // MARK: - Password Helpers

    /// SHA-256 hash of the password (never store plain text)
    static func hash(_ password: String) -> String {
        let data   = Data(password.utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    func verifyPassword(_ password: String) -> Bool {
        User.hash(password) == passwordHash
    }
}
