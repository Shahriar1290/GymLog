import SwiftUI

/// Details of one library exercise (opened with a NavigationLink).
struct ExerciseDetailView: View {
    let exercise: LibraryExercise
    @EnvironmentObject private var workoutVM: WorkoutViewModel

    private var tint: Color { MuscleStyle.color(for: exercise.muscleGroup) }
    private var record: PersonalRecord? {
        workoutVM.personalRecords.first { $0.name == exercise.name }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                VStack(spacing: 12) {
                    IconBadge(systemName: MuscleStyle.icon(for: exercise.muscleGroup), color: tint, size: 76)
                    Text(exercise.name)
                        .font(.system(.title, design: .rounded).bold())
                        .multilineTextAlignment(.center)
                    Text(exercise.muscleGroup)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(tint)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(tint.opacity(0.15), in: Capsule())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

                infoCard(title: "About", icon: "info.circle.fill", text: exercise.description)
                infoCard(title: "Tips", icon: "lightbulb.fill", text: exercise.tips)

                // Personal best
                VStack(alignment: .leading, spacing: 8) {
                    Label("Your personal best", systemImage: "trophy.fill")
                        .font(.headline)
                        .foregroundStyle(AppTheme.accent)
                    if let record {
                        Text(record.weight.kgText)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                        Text("\(record.reps) reps · \(record.date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Not logged yet.").foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
            }
            .padding(20)
        }
        .screenBackground()
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoCard(title: String, icon: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(AppTheme.accent)
            Text(text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}
