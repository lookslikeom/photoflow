# PhotoFlow

PhotoFlow is my Flutter assignment for browsing and saving photos. Sign up with an email address, discover photos from Pexels, and bookmark the ones you want to revisit.

## Run on Android

1. Install Flutter and Android Studio. Start an Android emulator or connect an Android phone, then check that it appears in `flutter devices`.
2. Create a project in the [Firebase console](https://console.firebase.google.com/). Register an Android app with the package name `com.example.flutter_asgn`. Under Authentication, enable **Email/Password**.
3. Download the Android app's `google-services.json` from Firebase. Use it to fill out a local copy of the configuration template:

   ```sh
   cp app-config.example.json app-config.json
   ```

   | In app-config.json | In google-services.json |
   | --- | --- |
   | `FIREBASE_API_KEY` | `client[].api_key[].current_key` |
   | `FIREBASE_APP_ID` | `client[].client_info.mobilesdk_app_id` |
   | `FIREBASE_PROJECT_ID` | `project_info.project_id` |
   | `FIREBASE_MESSAGING_SENDER_ID` | `project_info.project_number` |

   Use the client entry whose package name matches the Android app. PhotoFlow passes these values to Firebase when it starts, so the downloaded JSON does not need to be copied into the project.

4. Get a key from [Pexels](https://www.pexels.com/api/) and enter it as `PEXELS_API_KEY` in `app-config.json`.
5. From the project folder, run:

   ```sh
   flutter pub get
   flutter run --dart-define-from-file=app-config.json
   ```

The local config is ignored by Git. A key supplied to a mobile build is recoverable from that build, so keep the configured build for coursework testing and use your own key when running from source.

## How the app fits together

- The splash displays for about 2.3 seconds. Firebase Auth restores the session and determines whether the next screen is login or Home.
- Home requests the Pexels curated feed, fetches another page near the bottom, and reloads page one on pull-to-refresh. Search waits 400 ms after typing and ignores responses for previous queries.
- Opening any photo pushes the detail route. The detail screen shows the photographer, opens the native share sheet, and uses the same bookmark state as the grids.
- The bottom navigation keeps its four screens mounted so changing tabs preserves the feed, query, and scroll position. A fade animates each switch.
- Bookmarks persist on the device under the signed-in Firebase user's ID. They update across Home, Search, Saved, Photo Detail, and Profile. Bookmarks are specific to this installation, with a separate list for each account.
- Profile shows the email and saved count, offers light, dark, and system themes, and signs out through Firebase. The selected theme is remembered on the device.

## Check the app before a demo

```sh
flutter analyze
flutter test
```

On Android, create an account and reopen the app to check session restoration. Browse and refresh Home, search for a photo, open it, share it, and save it. Verify the bookmark appears in Saved and the count updates in Profile. Restart the app to verify bookmarks and theme persistence. Try a second account on the same device to check that saved lists stay separate.

## Publish as a new GitHub repository

Create an empty repository on GitHub. From this folder, run the following commands with your own repository URL:

```sh
git init -b main
git add .
git status --short
git commit -m "Build PhotoFlow Flutter assignment"
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPO.git
git push -u origin main
```

Check the staged files before committing. Keep `app-config.json` and any downloaded Firebase configuration out of the repository.
