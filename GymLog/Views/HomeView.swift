import SwiftUI

/// Weekly summary + the 5 most recent workouts + "Add Workout".
struct HomeView: View {
    @EnvironmentObject private var workoutVM: WorkoutViewModel
    @EnvironmentObject private var auth: AuthViewModel

    @State private var showingAdd = false
    @State private var draft = Workout(userId: "")     // the workout being created (passed as @Binding)

    /// "alex@mail.com" -> "Alex"
    private var firstName: String {
        let name = auth.userEmail?.split(separator: "@").first.map(String.init) ?? ""
        return name.isEmpty ? "there" : name.capitalized
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    weeklyCard

                    Button {
                        draft = Workout(userId: auth.userId ?? "")
                        showingAdd = true
                    } label: {
                        Label("Add Workout", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.primary)
                    .accessibilityLabel("Add workout")

                    recentSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingAdd) {
                AddEditWorkoutView(workout: $draft, isNew: true) {
                    workoutVM.addWorkout(draft)
                }
            }
        }
    }

    // MARK: - Pieces

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("Hello, \(firstName)")
                .font(.system(.largeTitle, design: .rounded).bold())
        }
    }

    private var weeklyCard: some View {
        let summary = workoutVM.weeklySummary
        return VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("This week")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Image(systemName: "flame.fill")
                    .accessibilityHidden(true)
            }
            .opacity(0.9)

            VStack(alignment: .leading, spacing: 2) {
                Text(summary.volume.formatted(.number.precision(.fractionLength(0))))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text("kg total volume")
                    .font(.footnote)
                    .opacity(0.85)
            }

            HStack(spacing: 12) {
                heroStat(value: "\(summary.workouts)", label: "Workouts", icon: "figure.strengthtraining.traditional")
                heroStat(value: "\(summary.sets)", label: "Sets", icon: "list.number")
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.gradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: AppTheme.accent.opacity(0.35), radius: 14, y: 8)
        .accessibilityElement(children: .combine)
    }

    private func heroStat(value: String, label: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .frame(width: 34, height: 34)
                .background(.white.opacity(0.2), in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(.headline)
                Text(label).font(.caption).opacity(0.85)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var recentSection: some View {
        Text("Recent Workouts")
            .font(.title3.bold())
        if workoutVM.isLoading {
            ProgressView().frame(maxWidth: .infinity).padding()
        } else if workoutVM.workouts.isEmpty {
            EmptyStateView(icon: "figure.run",
                           title: "No workouts yet",
                           message: "Tap “Add Workout” to log your first session.")
                .card()
        } else {
            VStack(spacing: 12) {
                ForEach(Array(workoutVM.workouts.prefix(5))) { workout in
                    NavigationLink {
                        WorkoutDetailView(workout: workout)
                    } label: {
                        WorkoutRow(workout: workout,
                                   exerciseCount: workoutVM.exercises(for: workout.id ?? "").count)
                            .card()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
