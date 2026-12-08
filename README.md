# Echo Feedback

A polished, owner-only Flutter application for collecting user feedback on a
single device and exporting it as a spreadsheet. It was built for the
"User Feedback Collection Application" specification.

The app walks the device owner through a short, animated flow:

1. **Google Login** — Firebase Authentication with Google Sign-In.
2. **User Details** — the respondent's name, email and contact number.
3. **Bug Description** — a short issue title plus a detailed description.
4. **Media Collection** — up to six screenshots, photos or short videos.
5. **Thank You** — a celebratory confirmation that returns to step 2 after a
   four-second countdown.

The owner can export all feedback collected on the device to a CSV in the
public **Downloads** folder, but only after biometric or device-credential
authentication.

---

## Highlights

- **Owner-only access.** The feedback flow is reachable only after a successful
  Google sign-in through Firebase Authentication. Every database query is also
  scoped by the owner's Firebase UID, so reports never leak between accounts.
- **BLoC everywhere.** All dynamic state is driven by `flutter_bloc`
  (`AuthBloc`, `FeedbackBloc`, `ExportBloc`).
- **SQLite persistence.** A dedicated `DatabaseService` owns the schema and all
  CRUD; repositories expose a small application-facing API.
- **Dependency injection.** `get_it` wires services, repositories and blocs in
  one place (`lib/di/injection.dart`).
- **Scoped storage.** On Android 10+ attachments and exports are written to
  `Downloads/UserFeedback` through MediaStore (a small Kotlin channel). Older
  Android versions, iOS and desktop use a file-system fallback.
- **Biometric export gate.** `local_auth` requires a fingerprint, face unlock,
  or the device PIN/password before a CSV is created.
- **Offline-first.** Reports, attachments and exports never leave the device.
- **Preview mode.** When Firebase has not been configured, the login screen
  clearly offers a labelled demo owner so the flow can still be evaluated.

---

## Requirements

- Flutter **3.50+** (developed with Flutter 3.50 / Dart 3.14)
- Android **7.0 (API 24)** or newer
- iOS **15+** (for the optional iOS target)
- A Firebase project with **Authentication → Google** enabled
- Google OAuth client IDs for the platforms you target

---

## Getting started

```bash
flutter pub get
flutter run
```

Without any `--dart-define` values the app starts in **preview mode**: sign-in
is replaced by a clearly labelled demo owner and no Firebase calls are made.
The preview session is intentionally not persisted across app restarts; already
collected reports stay in the local database and reappear when you re-enter the
preview session. This mode is intended for design review and automated tests,
not production.

### Firebase configuration

Firebase credentials are supplied at build time rather than committed to the
repository. This keeps secrets out of source control and makes the project
buildable before a Firebase project exists.

1. Create a Firebase project and add an **Android app** with the package name
   `com.example.user_feedback` (or your own application ID).
2. Add a **Web app** to the same Firebase project. Its OAuth client ID is the
   `GOOGLE_WEB_CLIENT_ID` used by `google_sign_in` on Android.
3. Enable **Authentication → Sign-in method → Google**.
4. Copy `dart_define.example.json` to `dart_define.json` and fill in the values
   from **Project settings → General → Your apps**:

   ```json
   {
     "FIREBASE_API_KEY": "...",
     "FIREBASE_APP_ID": "...",
     "FIREBASE_MESSAGING_SENDER_ID": "...",
     "FIREBASE_PROJECT_ID": "...",
     "FIREBASE_STORAGE_BUCKET": "...",
     "GOOGLE_WEB_CLIENT_ID": "..."
   }
   ```

5. Run with the file:

   ```bash
   flutter run --dart-define-from-file=dart_define.json
   ```

   Or pass individual values:

   ```bash
   flutter run \
     --dart-define=FIREBASE_API_KEY=... \
     --dart-define=FIREBASE_APP_ID=... \
     --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
     --dart-define=FIREBASE_PROJECT_ID=... \
     --dart-define=GOOGLE_WEB_CLIENT_ID=...
   ```

For release builds, use the same flag:

```bash
flutter build apk --release --dart-define-from-file=dart_define.json
```

> `dart_define.json` is intentionally not part of the repository. Add it to your
> local secrets management or CI variables.

### Android Google Sign-In

`google_sign_in` 7 needs an OAuth client whose SHA-1 matches the signing key.
In the Firebase console:

1. Open **Project settings → Your apps → Android app**.
2. Add the SHA-1 (and SHA-256) of your debug or release keystore.
3. Re-download or re-check the generated OAuth client.

The app reads `GOOGLE_WEB_CLIENT_ID` as the `serverClientId` and
`GOOGLE_ANDROID_CLIENT_ID` as the platform client ID. The web client ID is the
one Firebase uses to mint the ID token that is exchanged with
`signInWithCredential`.

### iOS Google Sign-In (optional)

The iOS target is scaffolded but not required for the primary Android delivery.
To use Google Sign-In on iOS:

1. Add the iOS app in Firebase with your bundle identifier.
2. Add the reversed client ID URL scheme to `ios/Runner/Info.plist` under
   `CFBundleURLTypes`.
3. Pass `FIREBASE_IOS_BUNDLE_ID`, `GOOGLE_IOS_CLIENT_ID` and
   `GOOGLE_WEB_CLIENT_ID` through `--dart-define-from-file`.
4. Run `cd ios && pod install` before building.

---

## Using the app

### Owner session

The login screen shows a Google button. After a successful sign-in, the owner's
name and avatar appear in the top bar on every screen, with an overflow menu for
**Export CSV** and **Sign out**.

If a report is in progress and the owner signs out, the draft is cleared. The
database itself is never cleared on sign-out.

### Feedback flow

| Screen | What it collects | Validation |
| --- | --- | --- |
| User Details | Full name, email, contact number | Name ≥ 2 chars, valid email, 7–15 digit phone |
| Bug Description | Issue title, description | Title ≥ 4 chars, description ≥ 12 chars |
| Media Collection | Up to 6 images/videos | MIME type and count are checked |

Media can be skipped. On submission the app captures the device model and OS,
copies every attachment into Downloads, writes the report to SQLite and shows
the thank-you screen. The thank-you screen returns to a fresh User Details form
after four seconds; it can also be dismissed immediately with **Add another
feedback now**.

### Exporting

Open the owner menu → **Export CSV**, or use the vault card on the first screen.

1. The app counts the reports belonging to the signed-in owner.
2. If there are none, it explains that there is nothing to export.
3. Otherwise a biometric/PIN prompt appears.
4. After successful authentication the CSV is written to
   `Downloads/UserFeedback/Exports/` and the dialog shows the exact path.

The CSV always contains exactly these columns:

| Device Owner | User Details | User Device | Bug/Issue | Description and Media Links |
| --- | --- | --- | --- | --- |
| Owner name + email | Respondent name, email and contact | Model + OS version | Issue title | Description, report timestamp, media paths and URIs |

The file is UTF-8 with a BOM so Excel and Google Sheets open it correctly.
Values containing commas, quotes or newlines are quoted by the `csv` package.

### Android storage details

| Content | Location |
| --- | --- |
| Media attachments | `Downloads/UserFeedback/Media/` |
| CSV exports | `Downloads/UserFeedback/Exports/` |
| SQLite database | App-private database directory (`echo_feedback.db`) |

On Android 10+ the Kotlin channel inserts into `MediaStore.Downloads` with
`RELATIVE_PATH` and clears `IS_PENDING` after the copy completes. On Android 9
and below it writes to the public Downloads directory and notifies
`MediaScanner`. The channel lives in
`android/app/src/main/kotlin/com/example/user_feedback/MainActivity.kt`.

---

## Architecture

```text
lib/
├── app.dart                     # MaterialApp, bloc providers, auth gate
├── main.dart                    # Bootstrap: FFI, Firebase, DI, system UI
├── core/                        # Config, theme, colours, routing, validators
├── data/
│   ├── models/                  # Owner, FeedbackEntry, Draft, Media…
│   ├── repositories/            # OwnerRepository, FeedbackRepository
│   └── services/                # Database, Auth, MediaStore, CSV, biometrics
├── di/injection.dart            # get_it registrations
├── logic/
│   ├── auth/                    # AuthBloc + events + state
│   ├── feedback/                # FeedbackBloc + events + state
│   └── export/                  # ExportBloc + events + state
└── presentation/
    ├── screens/                 # Splash, login, 3 form steps, thank-you
    └── widgets/                 # Buttons, cards, media tiles, export dialog
```

### Data flow

```text
Widget → Bloc event → Service/Repository → SQLite or MediaStore
                  ↘ new state → animated UI
```

The blocs never talk to SQLite, the file system or Firebase directly. That keeps
platform concerns in `data/services`, persistence in `DatabaseService`, and UI
state predictable.

### Key implementation notes

- `DatabaseService` accepts an injectable `DatabaseFactory` and path, which is
  how tests run against `sqflite_common_ffi` in memory.
- `MediaStorageService` calls a method channel on Android and falls back to
  `getDownloadsDirectory()` elsewhere. A `MissingPluginException` (tests,
  unsupported embedders) also falls back.
- `AuthService` keeps Firebase optional at runtime. `FirebaseBootstrap` records
  whether initialization succeeded; the UI uses that to decide whether to show
  the preview session.
- `FeedbackBloc` submits in a single event: capture device snapshot → copy media
  → insert row → emit `submitted`. Any failure keeps the draft intact so the
  owner can retry.
- `ExportBloc` refuses to start unless the owner has at least one report, then
  runs biometrics before touching the disk.

---

## Testing

```bash
flutter analyze
flutter test
```

The test suite covers:

- the exact CSV header order and UTF-8 BOM,
- owner/respondent/device/issue/description mapping,
- media path listing and the "No media attached" case,
- CSV quoting of commas, quotes and newlines,
- SQLite owner upsert and lookup,
- feedback insert/count/list/media round-trip and owner scoping,
- newest-first ordering and per-owner deletion,
- form validators,
- a splash-screen widget smoke test.

Database tests use `sqflite_common_ffi` and do not require a device.

---

## Building

```bash
# Debug APK
flutter build apk --debug

# Release APK with credentials
flutter build apk --release --dart-define-from-file=dart_define.json

# App bundle
flutter build appbundle --release --dart-define-from-file=dart_define.json
```

The generated APK is at `build/app/outputs/flutter-apk/app-release.apk`.

### Android notes

- `minSdk` is **24** (required by `local_auth`).
- `MainActivity` extends `FlutterFragmentActivity`; biometric prompts will not
  work with a plain `FlutterActivity`.
- The launch and normal themes inherit from `Theme.AppCompat.DayNight.NoActionBar`
  as required by `local_auth`.
- Permissions declared: `INTERNET`, `USE_BIOMETRIC`, and
  `WRITE_EXTERNAL_STORAGE` limited to API 28 and below. Camera, microphone and
  photo access are requested at runtime by `image_picker`.
- The application ID and Kotlin package are `com.example.user_feedback`. Change
  both together if you rename the app, and update the storage channel name in
  `MediaStorageService` if you alter the package.

---

## Design

The UI follows a Mobbin-inspired visual language:

- a dark indigo "aurora" login and thank-you screen,
- a light, softly glowing canvas for the form steps,
- Manrope typography (bundled locally, no network fetch),
- rounded cards, dashed drop zones, step progress bars and tactile buttons,
- `flutter_animate` entrances and a counting-down thank-you screen,
- accessible semantics on icon-only and media actions.

The colour system and text theme live in `lib/core/app_colors.dart` and
`lib/core/app_theme.dart`. Fonts are in `assets/fonts/`.

---

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| "Firebase isn't configured" on the login card | Pass the `FIREBASE_*` values or use preview mode. |
| Google sign-in returns `missing-id-token` | Add the Android SHA-1 to Firebase and make sure the Android and Web OAuth clients belong to the same project. |
| "Google sign-in is not enabled" | Enable Google under Firebase Authentication → Sign-in method. |
| Biometric prompt never appears | Set a device PIN/fingerprint. On Android, confirm `MainActivity` extends `FlutterFragmentActivity`. |
| CSV missing from Downloads | Check the export dialog path; on Android 10+ verify the MediaStore channel is registered and the app has storage space. |
| `sqflite` fails on desktop | Desktop runs initialize `sqflite_common_ffi` in `main.dart`; tests do the same explicitly. |

---

## License

This project was produced as a specification implementation. Add your own
license before distributing it.
