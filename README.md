# GymLog: Personal Workout & Exercise Tracker

## Overview
GymLog is an iOS app for logging gym workouts and tracking progress over time. It was developed as a university mini project.

- **Name:** Shahriar Hossain Prottoy
- **Roll:** 2207005

Users sign up with email and password, create workouts and add exercises from a built in library of 31 exercises, recording sets, reps and weight for each. The home screen shows the total volume, number of workouts and sets for the current week. The Records tab lists the heaviest lift for each exercise, and History groups past workouts by date. The app also includes a rest timer for use between sets and an optional daily reminder notification, set from the Settings tab.

The app is built with SwiftUI and Firebase (Authentication and Firestore). Each user's data is stored under their own account and is not visible to other users. Requirements: iOS 17+, Swift 5.9+ and Xcode 16+.

## Screenshots

| Login | Home | Workout | Add Exercise | Rest Timer |
|:---:|:---:|:---:|:---:|:---:|
| <img src="screenshots/01-login.png" width="180"> | <img src="screenshots/02-home.png" width="180"> | <img src="screenshots/03-workout-detail.png" width="180"> | <img src="screenshots/04-add-exercise.png" width="180"> | <img src="screenshots/05-rest-timer.png" width="180"> |

| Library | Exercise Detail | Records | History | Settings |
|:---:|:---:|:---:|:---:|:---:|
| <img src="screenshots/06-library.png" width="180"> | <img src="screenshots/07-exercise-detail.png" width="180"> | <img src="screenshots/08-records.png" width="180"> | <img src="screenshots/09-history.png" width="180"> | <img src="screenshots/10-settings.png" width="180"> |

## Getting Started

### Requirements
- macOS with Xcode 16 or later
- iOS 17+ simulator or device
- A Firebase project (only needed if you want to use your own backend)

### Run the app
1. Clone or download the repo and open `GymLog.xcodeproj` in Xcode.
2. Wait for Xcode to resolve the Swift packages. Firebase is added through Swift Package Manager, so this happens on first open. If it doesn't start, go to **File > Packages > Resolve Package Versions**.
3. Select the `GymLog` scheme and an iPhone simulator, then press **Cmd + R**.
4. Create an account on the login screen and start adding workouts.

The project already includes a `GoogleService-Info.plist`, so it runs against the existing Firebase project out of the box.

### Using your own Firebase project
1. Create a new project in the [Firebase console](https://console.firebase.google.com) and add an iOS app with the bundle ID `com.prottoy.pro` (or change the bundle ID in Xcode to match yours).
2. Download the `GoogleService-Info.plist` and replace the one in the `GymLog/` folder.
3. Under **Authentication > Sign-in method**, enable **Email/Password**.
4. Create a **Firestore Database**, then copy the contents of `firestore.rules` into the **Rules** tab and publish.

Firestore data is stored as `users/{uid}/workouts/{workoutId}/exercises/{exerciseId}`.

### Dependencies
- [firebase-ios-sdk](https://github.com/firebase/firebase-ios-sdk) 11.x (FirebaseAuth, FirebaseFirestore)

### Notes
- Daily reminders use local notifications, so no extra capability or Info.plist entry is required. To test one quickly, turn on the reminder in Settings and set the time a minute or two ahead.
- If sign in fails on the simulator with a keychain error, add the **Keychain Sharing** capability under **Signing & Capabilities**.

## Project Structure
```
GymLog/
├── GymLogApp.swift      App entry point and Firebase setup
├── Models/              Workout, LoggedExercise, LibraryExercise
├── Services/            Auth, workout data, exercise library, notifications
├── Views/               SwiftUI screens and shared components
├── Resources/           exercises.json (built in exercise library)
└── Assets.xcassets      App icon
```

## Troubleshooting
| Problem | Fix |
|---|---|
| Crash with "default FirebaseApp not configured" | `GoogleService-Info.plist` is missing from the GymLog target |
| "Missing or insufficient permissions" | Publish `firestore.rules` and make sure you are signed in |
| Exercise library is empty | Check that `exercises.json` is included in the GymLog target |

## App Icon and Logo
- `Assets/AppIcon-1024.png` is the source app icon (1024x1024) and is already set in `Assets.xcassets`.
- `Assets/logo.svg` is a vector version of the logo for reports and slides.
- Inside the app, the logo is drawn in code by `Views/LogoMark.swift`.
#