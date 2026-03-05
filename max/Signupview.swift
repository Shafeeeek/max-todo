//
//  SignUpView.swift
//  max
//

import SwiftUI
import SwiftData

struct SignUpView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss)      private var dismiss
    @Environment(AuthManager.self) private var auth

    @Query private var users: [User]

    @State private var name        = ""
    @State private var email       = ""
    @State private var password    = ""
    @State private var confirmPass = ""
    @State private var errorMsg    = ""
    @State private var isLoading   = false
    @State private var showPass    = false
    @State private var showConfirm = false
    @State private var success     = false
    @FocusState private var focused: SignField?

    enum SignField { case name, email, password, confirm }

    // MARK: - Body
    var body: some View {
        ZStack {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 20)
                    header
                    Spacer().frame(height: 36)
                    formSection
                    Spacer().frame(height: 28)
                    createButton
                    Spacer().frame(height: 24)
                    loginPrompt
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 28)
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(32)
        .presentationBackground(Color(hex: "#0D0D1A"))
        .overlay(successOverlay)
    }

    // MARK: - Subviews

    private var background: some View {
        ZStack {
            Color(hex: "#0D0D1A").ignoresSafeArea()
            Circle()
                .fill(Color(hex: "#FF6B6B").opacity(0.10))
                .frame(width: 300)
                .blur(radius: 80)
                .offset(x: 100, y: -180)
            Circle()
                .fill(Color(hex: "#6C63FF").opacity(0.10))
                .frame(width: 260)
                .blur(radius: 80)
                .offset(x: -100, y: 180)
        }
    }

    private var header: some View {
        VStack(spacing: 14) {
            // Sheet handle
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white.opacity(0.2))
                .frame(width: 40, height: 5)

            Spacer().frame(height: 8)

            ZStack {
                Circle()
                    .fill(Color(hex: "#FF6B6B").opacity(0.16))
                    .frame(width: 80, height: 80)
                Circle()
                    .fill(Color(hex: "#FF6B6B").opacity(0.26))
                    .frame(width: 58, height: 58)
                Image(systemName: "person.badge.plus.fill")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(Color(hex: "#FF6B6B"))
            }

            Text("Create Account")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text("Join Max and start getting things done")
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
        }
    }

    private var formSection: some View {
        VStack(spacing: 14) {
            SignUpField(icon: "person.fill",    placeholder: "Full name",         text: $name,        isSecure: false, showToggle: false, show: .constant(false), focused: $focused, field: .name)
            SignUpField(icon: "envelope.fill",  placeholder: "Email address",     text: $email,       isSecure: false, showToggle: false, show: .constant(false), focused: $focused, field: .email)
            SignUpField(icon: "lock.fill",      placeholder: "Password",          text: $password,    isSecure: !showPass,    showToggle: true, show: $showPass,    focused: $focused, field: .password)
            SignUpField(icon: "lock.shield.fill", placeholder: "Confirm password", text: $confirmPass, isSecure: !showConfirm, showToggle: true, show: $showConfirm, focused: $focused, field: .confirm)

            // Password strength
            if !password.isEmpty {
                PasswordStrengthBar(password: password)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Error
            if !errorMsg.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill").font(.system(size: 13))
                    Text(errorMsg).font(.system(size: 13, weight: .medium, design: .rounded))
                }
                .foregroundColor(Color(hex: "#FF6B6B"))
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.spring(response: 0.3), value: errorMsg)
        .animation(.spring(response: 0.3), value: password.isEmpty)
    }

    private var createButton: some View {
        Button(action: attemptSignUp) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text("Create Account")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#FF6B6B"), Color(hex: "#6C63FF")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: Color(hex: "#FF6B6B").opacity(0.4), radius: 16, x: 0, y: 8)
        }
        .disabled(isLoading)
    }

    private var loginPrompt: some View {
        HStack(spacing: 6) {
            Text("Already have an account?")
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
            Button("Sign In") { dismiss() }
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: "#6C63FF"))
        }
    }

    @ViewBuilder
    private var successOverlay: some View {
        if success {
            ZStack {
                Color(hex: "#0D0D1A").opacity(0.95).ignoresSafeArea()
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color(hex: "#4ECDC4").opacity(0.2)).frame(width: 110, height: 110)
                        Circle().fill(Color(hex: "#4ECDC4").opacity(0.3)).frame(width: 80, height: 80)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(Color(hex: "#4ECDC4"))
                    }
                    Text("You're in! 🎉")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("Your account has been created.")
                        .font(.system(size: 15, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.5))
                }
            }
            .transition(.opacity)
        }
    }

    // MARK: - Logic

    private func attemptSignUp() {
        focused = nil
        errorMsg = ""
        let trimName  = name.trimmingCharacters(in: .whitespaces)
        let trimEmail = email.lowercased().trimmingCharacters(in: .whitespaces)

        // Validation
        guard !trimName.isEmpty  else { errorMsg = "Please enter your name.";           return }
        guard !trimEmail.isEmpty else { errorMsg = "Please enter your email.";          return }
        guard trimEmail.contains("@") && trimEmail.contains(".") else {
            errorMsg = "Enter a valid email address."
            return
        }
        guard password.count >= 6 else { errorMsg = "Password must be at least 6 characters."; return }
        guard password == confirmPass else { errorMsg = "Passwords do not match.";       return }

        // Duplicate check
        if users.contains(where: { $0.email == trimEmail }) {
            errorMsg = "An account with this email already exists."
            return
        }

        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            isLoading = false
            // Insert new user into SwiftData (local database)
            let newUser = User(
                name:         trimName,
                email:        trimEmail,
                passwordHash: User.hash(password)
            )
            modelContext.insert(newUser)
            try? modelContext.save()

            withAnimation(.spring(response: 0.5)) { success = true }

            // Auto-login after short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                auth.login(email: trimEmail)
                dismiss()
            }
        }
    }
}

// MARK: - Sign Up Field

struct SignUpField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    let isSecure: Bool
    let showToggle: Bool
    @Binding var show: Bool
    var focused: FocusState<SignUpView.SignField?>.Binding
    let field: SignUpView.SignField

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(Color.white.opacity(0.35))
                .frame(width: 20)

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 16, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.25))
                }
                if isSecure {
                    SecureField("", text: $text)
                        .font(.system(size: 16, design: .rounded))
                        .foregroundColor(.white)
                        .focused(focused, equals: field)
                } else {
                    TextField("", text: $text)
                        .font(.system(size: 16, design: .rounded))
                        .foregroundColor(.white)
                        .focused(focused, equals: field)
                        .keyboardType(field == .email ? .emailAddress : .default)
                        .autocapitalization(field == .name ? .words : .none)
                        .autocorrectionDisabled()
                }
            }

            if showToggle {
                Button(action: { show.toggle() }) {
                    Image(systemName: show ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.white.opacity(0.3))
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(Color.white.opacity(0.07))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    focused.wrappedValue == field
                        ? Color(hex: "#FF6B6B").opacity(0.6)
                        : Color.white.opacity(0.06),
                    lineWidth: 1.5
                )
        )
    }
}

// MARK: - Password Strength Bar

struct PasswordStrengthBar: View {
    let password: String

    var strength: (score: Int, label: String, color: Color) {
        var score = 0
        if password.count >= 8 { score += 1 }
        if password.count >= 12 { score += 1 }
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil { score += 1 }
        if password.rangeOfCharacter(from: .decimalDigits) != nil { score += 1 }
        if password.rangeOfCharacter(from: .punctuationCharacters) != nil ||
           password.rangeOfCharacter(from: .symbols) != nil { score += 1 }

        switch score {
        case 0...1: return (score, "Weak",   Color(hex: "#FF6B6B"))
        case 2...3: return (score, "Fair",   Color(hex: "#FFD93D"))
        case 4:     return (score, "Good",   Color(hex: "#4ECDC4"))
        default:    return (score, "Strong", Color(hex: "#6C63FF"))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(0..<5) { idx in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(idx < strength.score ? strength.color : Color.white.opacity(0.1))
                        .frame(height: 4)
                        .animation(.spring(response: 0.3), value: strength.score)
                }
            }
            Text("Password strength: \(strength.label)")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(strength.color)
        }
    }
}
