import SwiftUI

/// Personal records: heaviest weight ever logged for each exercise.
struct RecordsView: View {
    @EnvironmentObject private var workoutVM: WorkoutViewModel

    var body: some View {
        NavigationStack {
            Group {
                if workoutVM.isLoading {
                    ProgressView("Loading…")
                } else if workoutVM.personalRecords.isEmpty {
                    EmptyStateView(icon: "trophy",
                                   title: "No records yet",
                                   message: "Log exercises with a weight to see your personal bests.")
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(workoutVM.personalRecords.enumerated()), id: \.element.id) { index, record in
                                recordRow(rank: index + 1, record: record)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .screenBackground()
            .navigationTitle("Records")
        }
    }

    /// Gold, silver and bronze for the top three.
    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Color(red: 0.95, green: 0.74, blue: 0.15)
        case 2: return Color(red: 0.62, green: 0.65, blue: 0.70)
        case 3: return Color(red: 0.80, green: 0.50, blue: 0.25)
        default: return Color(.systemGray3)
        }
    }

    private func recordRow(rank: Int, record: PersonalRecord) -> some View {
        HStack(spacing: 14) {
            Text("\(rank)")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(rankColor(rank), in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(record.name).font(.headline)
                Text("\(record.muscleGroup) · \(record.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(record.weight.kgText)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(AppTheme.accent)
                Text("\(record.reps) reps")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
