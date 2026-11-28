import SwiftUI

/// Profile + reminder settings + log out.
struct SettingsView: View {
    @EnvironmentObject private var auth: AuthViewModel
    // @ObservedObject: this view does NOT own the object, it only watches the shared instance.
    @ObservedObject private var notifications = NotificationManager.shared

    private var initial: String {
        String((auth.userEmail ?? "?").prefix(1)).uppercased()
    }

    var body: some View {
        NavigationStack {
            Form {
                // Profile header
                Section {
                    HStack(spacing: 14) {
                        Text(initial)
                            .font(.system(.title2, design: .rounded).bold())
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(AppTheme.gradient, in: Circle())
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(auth.userEmail ?? "—").font(.headline)
                            Text("Signed in").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    Toggle(isOn: Binding(
                        get: { notifications.isEnabled },
                        set: { notifications.setReminder(enabled: $0) }
                    )) {
                        Label { Text("Daily workout reminder") } icon: {
                            IconBadge(systemName: "bell.fill", size: 30)
                        }
                    }
                    DatePicker(selection: $notifications.reminderTime,
                               displayedComponents: .hourAndMinute) {
                        Label { Text("Reminder time") } icon: {
                            IconBadge(systemName: "clock.fill", size: 30)
                        }
                    }
                    .disabled(!notifications.isEnabled)
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("A local notification repeats every day at the chosen time.")
                }

                Section {
                    Button(role: .destructive) {
                        auth.signOut()
                    } label: {
                        Label { Text("Log Out") } icon: {
                            IconBadge(systemName: "rectangle.portrait.and.arrow.right", color: .red, size: 30)
                        }
                    }
                    .accessibilityLabel("Log out")
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle("Settings")
            .errorAlert(message: $notifications.errorMessage)
        }
        .errorAlert(message: $auth.errorMessage)
    }
}
