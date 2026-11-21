import SwiftUI

/// The signed-in part of the app. Every tab holds its own NavigationStack.
struct MainTabView: View {
    @EnvironmentObject private var auth: AuthViewModel
    // @StateObject: this view CREATES and OWNS these objects.
    @StateObject private var workoutVM = WorkoutViewModel()
    @StateObject private var library = ExerciseLibraryLoader()
    // @State: which tab is selected (shared with the custom bar through a @Binding).
    @State private var selection: AppTab = .home

    var body: some View {
        TabView(selection: $selection) {
            HomeView().tag(AppTab.home)
            ExerciseLibraryView().tag(AppTab.library)
            RecordsView().tag(AppTab.records)
            HistoryView().tag(AppTab.history)
            SettingsView().tag(AppTab.settings)
        }
        // Hide the system tab bar; our own floating glass bar replaces it.
        .toolbar(.hidden, for: .tabBar)
        // Keeps scrolling content from hiding behind the floating bar.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            GlassTabBar(selection: $selection)
        }
        // @EnvironmentObject: inject once here, every child tab can read them.
        .environmentObject(workoutVM)
        .environmentObject(library)
        // onAppear: start loading data. onDisappear: stop the Firestore listeners.
        .onAppear {
            if let uid = auth.userId { workoutVM.start(userId: uid) }
            library.load()
        }
        .onDisappear { workoutVM.stop() }
        .errorAlert(message: $workoutVM.errorMessage)
    }
}
