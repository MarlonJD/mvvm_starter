# Route and form restoration

## Goal

Keep each auth draft with its route through normal navigation and system-driven restoration.

## Scope

Screen ViewModel ownership, Flutter and iOS restoration configuration, agent guidance, regression tests, and an Android debug build with the Flutter version used in CI.

## Non-goals

Package publication, new screens, and durable storage for temporary form input.

## Files

- `lib/app/`, `lib/core/restoration/`, and the routed feature views.
- `ios/Runner/Base.lproj/Main.storyboard`, the Android Gradle configuration, and `pubspec.lock`.
- App, feature, controller, and platform tests.
- The agent entry point and the Restorable MVVM design document.

## Acceptance criteria

Login keeps its draft through Signup and Back. Recreating the app and router restores Signup and both routes' individual drafts. Popping Signup and opening it again starts an empty form. The registered controller retains any initial edit and gives saved restoration data precedence. The iOS host has a restoration identifier.

## Task checklist

- [x] Capture failing regression cases.
- [x] Bind resource-owning ViewModels to screen lifetimes and enable host restoration.
- [x] Document a single declaration and registration per restorable field.
- [x] Verify the focused cases, existing suite, native configuration and Android process recreation.

## Verification log

- `verified locally` on Flutter 3.44.6 and Dart 3.12.2. The original lockfile failed strict resolution. Regenerating eight transitive entries with the pinned SDK made `flutter pub get --enforce-lockfile` pass.
- `verified locally` before the fix. Returning from Signup lost the Login draft, a controller lost its prefilled text at registration, and the iOS storyboard lacked a restoration identifier.
- `verified locally` after the fix. The route, field and platform tests passed, including a fresh router and database receiving only serialized Flutter restoration data. Xcode's `ibtool --compile` produced a controller nib containing the restoration identifier.
- `verified locally` with `dart run tool/verify_flutter_tests.dart` on Flutter 3.44.6. All 114 tests passed. Both new route tests failed against the original implementation with empty drafts. Formatting, static analysis, MVVM boundary checks, platform configuration checks and documentation links passed.
- `verified locally` with `flutter build apk --debug --target-platform android-arm64 --no-pub`. The starter's previous Gradle version blocked compilation with Flutter 3.44.6. The debug APK compiled with Gradle 8.14.3, Android Gradle Plugin 8.11.1 and Kotlin 2.2.20.
- `verified locally` on an Android 16 emulator (API 36). After Back, Login retained `loginDraft` and reopening Signup produced an empty field. With `signupDraft` entered, Home and `adb shell am kill --user 0 com.example.mvvm_starter` terminated the background process. Relaunching from the launcher intent created a new process, restored Signup with `signupDraft`, and Back revealed `loginDraft`.
- `not run` on a physical iOS device. The iOS verification covered the storyboard configuration and compiled controller nib.

## Decision log

Keep restoration inside the starter. Reuse the app's auth forms as the reference feature and use the production route builders in its acceptance tests.

## Completion notes

Login and Signup now serve as the reference for adding a restorable screen. The route tests cover both navigation and process recreation, and the agent guide links to the production implementation.
