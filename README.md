# Labexam2 To-Do List

A Flutter to-do list backed by Cloud Firestore. Tasks are created, read in real
time, edited, and deleted in the `tasks` collection. Anonymous Firebase
Authentication scopes each user's tasks to their UID.

## Firebase setup

1. In Firebase Console, enable **Authentication → Sign-in method → Anonymous**.
2. Create a Cloud Firestore database.
3. From this project directory, sign in to Firebase CLI and deploy the rules:
   ```powershell
   firebase login
   firebase deploy --only firestore --project labexam2-ca131
   ```
4. Run `flutter pub get` and launch the app.

The rules in `firestore.rules` restrict each user to their own tasks. Tasks
created before owner-scoped access was added do not include an `ownerId` and
will not appear in the app.
