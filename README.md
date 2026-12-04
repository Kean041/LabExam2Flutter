# Labexam2 To-Do List

A single-page Flutter to-do list backed by Cloud Firestore. Tasks are stored in
the `tasks` collection and can be created, read in real time, edited, and
deleted.

## Firebase setup

1. Create a Firebase project and enable Cloud Firestore.
2. Install the FlutterFire CLI and run `flutterfire configure` from this
   project directory. Register the Android/iOS apps you intend to run.
3. Run `flutter pub get`, then launch the app.

Firebase platform configuration is not included in this repository. Until it
is configured, the app displays a setup message instead of attempting CRUD
operations.
