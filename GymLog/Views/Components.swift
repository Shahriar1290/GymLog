import SwiftUI

// MARK: - Theme
/// All colours and gradients in one place, so the whole app can be re-themed from here.
enum AppTheme {
    static let accent = Color(red: 0.96, green: 0.42, blue: 0.10)       // orange
    static let accentDark = Color(red: 0.86, green: 0.26, blue: 0.08)   // deeper orange-red
    static let gradient = LinearGradient(colors: [accent, accentDark],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
    // System colours adapt automatically to light and dark mode.
    static let background = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
}

/// Colour and SF Symbol for each muscle group.
enum MuscleStyle {
    static func color(for group: String) -> Color {
        switch group {
        case "Chest": return .red
        case "Back": return .blue
        case "Legs": return .green
        case "Shoulders": return .purple
        case "Arms": return .orange
        case "Core": return .teal
        default: return AppTheme.accent
        }
    }

    static func icon(for group: String) -> String {
        switch group {
        case "Chest": return "figure.strengthtraining.traditional"
        case "Back": return "figure.rower"
        case "Legs": return "figure.run"
        case "Shoulders": return "figure.arms.open"
        case "Arms": return "dumbbell.fill"
        case "Core": return "figure.core.training"
        default: return "dumbbell.fill"
        }
    }
}

// MARK: - Reusable modifiers
/// Rounded card with a soft shadow.
struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }
}

extension View {
    func card() -> some View { modifier(CardModifier()) }

    /// Light-grey (dark-grey in dark mode) screen background that fills the whole screen.
    func screenBackground() -> some View {
        background(AppTheme.background.ignoresSafeArea())
    }

    /// Shows an alert whenever `message` is not nil. Tapping OK sets it back to nil.
    func errorAlert(message: Binding<String?>) -> some View {
        alert("Something went wrong",
              isPresented: Binding(get: { message.wrappedValue != nil },
                                   set: { if !$0 { message.wrappedValue = nil } })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(message.wrappedValue ?? "")
        }
    }
}

extension Double {
    /// 60 -> "60 kg", 62.5 -> "62.5 kg"
    var kgText: String {
        "\(self.formatted(.number.precision(.fractionLength(0...1)))) kg"
    }
}

// MARK: - Button styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: AppTheme.accent.opacity(0.35), radius: 10, y: 5)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(AppTheme.accent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.35), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}
extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

// MARK: - Small reusable views

/// Rounded square with a tinted icon, used in rows and cards.
struct IconBadge: View {
    let systemName: String
    var color: Color = AppTheme.accent
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            IconBadge(systemName: icon, size: 36)
            Text(value)
                .font(.system(.title3, design: .rounded).bold())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .card()
        .accessibilityElement(children: .combine)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 72, height: 72)
                .background(AppTheme.accent.opacity(0.12), in: Circle())
                .accessibilityHidden(true)
            Text(title).font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }
}

struct WorkoutRow: View {
    let workout: Workout
    let exerciseCount: Int

    var body: some View {
        HStack(spacing: 14) {
            // Calendar-style date block
            VStack(spacing: 0) {
                Text(workout.date.formatted(.dateTime.day()))
                    .font(.system(.title3, design: .rounded).bold())
                Text(workout.date.formatted(.dateTime.month(.abbreviated)).uppercased())
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(AppTheme.accent)
            .frame(width: 52, height: 52)
            .background(AppTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(workout.name).font(.headline)
                Text("\(workout.date.formatted(date: .omitted, time: .shortened)) · \(exerciseCount) exercise\(exerciseCount == 1 ? "" : "s")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }
}

struct ExerciseRow: View {
    let exercise: LoggedExercise

    var body: some View {
        HStack(spacing: 12) {
            IconBadge(systemName: MuscleStyle.icon(for: exercise.muscleGroup),
                      color: MuscleStyle.color(for: exercise.muscleGroup))
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name).font(.headline)
                Text(exercise.muscleGroup).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(exercise.sets) × \(exercise.reps)").font(.subheadline.weight(.semibold))
                Text(exercise.weight == 0 ? "Bodyweight" : exercise.weight.kgText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
    }
}
