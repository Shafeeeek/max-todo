//
//  LoginView.swift
//  max
//

import SwiftUI
import SwiftData

struct LoginView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AuthManager.self)  private var auth

    @Query private var users: [User]

    @State private var email       = ""
    @State private var password    = ""
    @State private var errorMsg    = ""
    @State private var isLoading   = false
    @State private var showSignUp  = false
    @State private var shake       = false
    @State private var showPass    = false
    @FocusState private var focused: Field?

    enum Field { case email, password }

    // MARK: - Body
    var body: some View {
        ZStack {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)
                    logoSection
                    Spacer().frame(height: 48)
                    formSection
                    Spacer().frame(height: 28)
                    loginButton
                    Spacer().frame(height: 20)
                    divider
                    Spacer().frame(height: 20)
                    signUpPrompt
                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 28)
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView()
        }
    }

    // MARK: - Subviews

    private var background: some View {
        ZStack {
            Color(hex: "#0D0D1A").ignoresSafeArea()
            // Glow blobs
            Circle()
                .fill(Color(hex: "#6C63FF").opacity(0.12))
                .frame(width: 320, height: 320)
                .blur(radius: 80)
                .offset(x: -80, y: -200)
            Circle()
                .fill(Color(hex: "#4ECDC4").opacity(0.08))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: 120, y: 200)
        }
    }

    private var logoSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(hex: "#6C63FF").opacity(0.18))
                    .frame(width: 88, height: 88)
                Circle()
                    .fill(Color(hex: "#6C63FF").opacity(0.28))
                    .frame(width: 64, height: 64)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(Color(hex: "#6C63FF"))
            }
            Text("Welcome back")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text("Sign in to continue to Max")
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
        }
    }

    private var formSection: some View {
        VStack(spacing: 16) {
            // Email
            AuthField(
                icon: "envelope.fill",
                placeholder: "Email address",
                text: $email,
                isSecure: false,
                showToggle: false,
                showContent: .constant(false),
                focused: $focused,
                field: .email
            )
            .offset(x: shake ? -8 : 0)

            // Password
            AuthField(
                icon: "lock.fill",
                placeholder: "Password",
                text: $password,
                isSecure: !showPass,
                showToggle: true,
                showContent: $showPass,
                focused: $focused,
                field: .password
            )
            .offset(x: shake ? -8 : 0)

            // Error
            if !errorMsg.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 13))
                    Text(errorMsg)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                }
                .foregroundColor(Color(hex: "#FF6B6B"))
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.spring(response: 0.3), value: errorMsg)
    }

    private var loginButton: some View {
        Button(action: attemptLogin) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text("Sign In")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#6C63FF"), Color(hex: "#4ECDC4")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: Color(hex: "#6C63FF").opacity(0.45), radius: 16, x: 0, y: 8)
        }
        .disabled(isLoading)
    }

    private var divider: some View {
        HStack(spacing: 12) {
            Rectangle().fill(Color.white.opacity(0.1)).frame(height: 1)
            Text("OR").font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(Color.white.opacity(0.25))
            Rectangle().fill(Color.white.opacity(0.1)).frame(height: 1)
        }
    }

    private var signUpPrompt: some View {
        HStack(spacing: 6) {
            Text("Don't have an account?")
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
            Button("Sign Up") {
                showSignUp = true
            }
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundColor(Color(hex: "#6C63FF"))
        }
    }

    // MARK: - Logic

    private func attemptLogin() {
        focused = nil
        errorMsg = ""
        let trimEmail = email.lowercased().trimmingCharacters(in: .whitespaces)

        guard !trimEmail.isEmpty, !password.isEmpty else {
            triggerError("Please fill in all fields.")
            return
        }
        guard trimEmail.contains("@") else {
            triggerError("Enter a valid email address.")
            return
        }

        isLoading = true
        // Small delay to show loading state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isLoading = false
            if let user = users.first(where: { $0.email == trimEmail }) {
                if user.verifyPassword(password) {
                    auth.login(email: trimEmail)
                } else {
                    triggerError("Incorrect password.")
                }
            } else {
                triggerError("No account found for this email.")
            }
        }
    }

    private func triggerError(_ msg: String) {
        errorMsg = msg
        withAnimation(.default.repeatCount(3, autoreverses: true).speed(6)) {
            shake = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { shake = false }
    }
}

// MARK: - Reusable Auth Field

struct AuthField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    let isSecure: Bool
    let showToggle: Bool
    @Binding var showContent: Bool
    var focused: FocusState<LoginView.Field?>.Binding
    let field: LoginView.Field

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
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                }
            }

            if showToggle {
                Button(action: { showContent.toggle() }) {
                    Image(systemName: showContent ? "eye.slash.fill" : "eye.fill")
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
                        ? Color(hex: "#6C63FF").opacity(0.6)
                        : Color.white.opacity(0.06),
                    lineWidth: 1.5
                )
        )
    }
}
