import SwiftUI

/// Login / Sign Up screen.
struct AuthView: View {
    @EnvironmentObject private var auth: AuthViewModel

    enum Mode: String, CaseIterable, Identifiable {
        case login = "Log In"
        case signUp = "Sign Up"
        var id: String { rawValue }
    }

    // @State = local data owned by this view
    @State private var mode: Mode = .login
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ZStack(alignment: .top) {
            AppTheme.background.ignoresSafeArea()

            // Orange header shape behind the hero and the top of the form card
            AppTheme.gradient
                .frame(height: 360)
                .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 36, bottomTrailingRadius: 36, style: .continuous))
                .ignoresSafeArea(edges: .top)

            ScrollView {
                VStack(spacing: 28) {
                    hero
                    formCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .errorAlert(message: $auth.errorMessage)
    }

    private var hero: some View {
        VStack(spacing: 10) {
            LogoMark(size: 84, inverted: true)
                .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
            Text("GymLog")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Track every set. Beat every record.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(.top, 24)
    }

    private var formCard: some View {
        VStack(spacing: 16) {
            // Picker: switch between the two modes
            Picker("Mode", selection: $mode) {
                ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            Text(mode == .login ? "Welcome back" : "Create your account")
                .font(.title3.bold())
                .frame(maxWidth: .infinity, alignment: .leading)

            FieldContainer(icon: "envelope.fill") {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            FieldContainer(icon: "lock.fill") {
                SecureField("Password (6+ characters)", text: $password)
            }

            Button(action: submit) {
                HStack(spacing: 8) {
                    if auth.isLoading { ProgressView().tint(.white) }
                    Text(mode.rawValue)
                }
            }
            .buttonStyle(.primary)
            .disabled(auth.isLoading)
            .padding(.top, 4)
            .accessibilityLabel(mode == .login ? "Log in" : "Create account")
        }
        .card()
    }

    private func submit() {
        Task {
            if mode == .login {
                await auth.signIn(email: email, password: password)
            } else {
                await auth.register(email: email, password: password)
            }
        }
    }
}

/// A rounded input field with a leading icon.
private struct FieldContainer<Content: View>: View {
    let icon: String
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 22)
                .accessibilityHidden(true)
            content
        }
        .padding(14)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
