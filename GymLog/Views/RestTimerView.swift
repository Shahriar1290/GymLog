import SwiftUI
import UIKit

/// Holds the countdown logic. Kept in a small class so the Timer can be started and invalidated safely.
@MainActor
final class RestTimerEngine: ObservableObject {
    @Published var duration = 60        // chosen preset (seconds)
    @Published var remaining = 60       // seconds left
    @Published var isRunning = false

    private var timer: Timer?

    /// 1.0 = full ring, 0.0 = empty ring
    var progress: Double {
        duration == 0 ? 0 : Double(remaining) / Double(duration)
    }

    func start() {
        guard !isRunning else { return }
        if remaining <= 0 { remaining = duration }
        isRunning = true
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    /// Pause = stop the Timer. invalidate() removes it from the run loop so it never leaks.
    func pause() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    func reset() {
        pause()
        remaining = duration
    }

    func setDuration(_ seconds: Int) {
        let wasRunning = isRunning
        pause()
        duration = seconds
        remaining = seconds
        if wasRunning { start() }
    }

    private func tick() {
        guard remaining > 0 else { return }
        remaining -= 1
        if remaining == 0 {
            pause()
            UINotificationFeedbackGenerator().notificationOccurred(.success)   // buzz when finished
        }
    }
}

/// Rest timer screen with a progress ring.
struct RestTimerView: View {
    @StateObject private var engine = RestTimerEngine()
    private let presets = [30, 60, 90, 120]

    private var statusText: String {
        if engine.remaining == 0 { return "Time's up!" }
        return engine.isRunning ? "Rest" : "Paused"
    }

    var body: some View {
        VStack(spacing: 32) {
            presetChips

            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.15), lineWidth: 16)
                Circle()
                    .trim(from: 0, to: engine.progress)
                    .stroke(AppTheme.gradient, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: AppTheme.accent.opacity(0.4), radius: 10)
                    .animation(.linear(duration: 1), value: engine.remaining)
                VStack(spacing: 4) {
                    Text(timeString)
                        .font(.system(size: 60, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text(statusText)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 260, height: 260)
            .padding(.top, 12)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(engine.remaining) seconds remaining")

            HStack(spacing: 14) {
                Button {
                    if engine.isRunning { engine.pause() } else { engine.start() }
                } label: {
                    Label(engine.isRunning ? "Pause" : "Start",
                          systemImage: engine.isRunning ? "pause.fill" : "play.fill")
                }
                .buttonStyle(.primary)

                Button {
                    engine.reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.secondary)
            }

            Spacer()
        }
        .padding(20)
        .screenBackground()
        .navigationTitle("Rest Timer")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { engine.start() }        // start counting as soon as the screen appears
        .onDisappear { engine.pause() }     // invalidate the Timer when leaving the screen
    }

    /// Capsule buttons for the 30 / 60 / 90 / 120 second presets.
    private var presetChips: some View {
        HStack(spacing: 10) {
            ForEach(presets, id: \.self) { seconds in
                let selected = engine.duration == seconds
                Button {
                    engine.setDuration(seconds)
                } label: {
                    Text("\(seconds)s")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selected ? Color.white : Color.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if selected {
                                Capsule().fill(AppTheme.gradient)
                            } else {
                                Capsule().fill(AppTheme.cardBackground)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(seconds) seconds")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private var timeString: String {
        String(format: "%02d:%02d", engine.remaining / 60, engine.remaining % 60)
    }
}
