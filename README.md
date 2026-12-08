# Unisigner Flutter

Unisigner is a Flutter app prototype for exploring communication between deaf and hearing people through sign language. Its current interface focuses on Pakistan Sign Language (PSL) and includes a camera-based translator screen, a sign dictionary, saved phrases, onboarding, and profile/settings screens.

> **Project status:** This is an early prototype. The camera preview is real, but sign recognition is simulated with randomly selected sample words. The app does not currently translate live sign language.

## Features in the prototype

- Onboarding flow, with completion saved on the device.
- Home screen with shortcuts to translation and the dictionary.
- Translator screen with camera preview, camera switching when multiple cameras are available, a simulated detection control, and an in-app translation history.
- Dictionary screen with sample signs, category filtering, search, favorites, and sample saved phrases.
- Profile, profile editing, history, theme, help, and about screens.
- Shared in-memory app state using Provider.

## Current limitations

- Sign detection selects a random word from a fixed list; it does not analyze camera frames or recognize gestures.
- Dictionary signs and several profile/statistics values are sample data.
- Only PSL is defined as a sign language in the app.
- Most app data is held in memory and resets when the app restarts. Only onboarding completion is persisted with `shared_preferences`.
- Some controls are visual placeholders or have no implemented action. The password screen, for example, displays a success message without changing an account password.
- There is no backend, account system, speech-to-text, text-to-speech, or translation model configured.
- The existing widget test is still Flutter's counter template and does not test Unisigner behavior.

## Project structure

```text
lib/
  main.dart                 App setup, theme, and screen routing
  models/types.dart         Screens, translation modes, and app data types
  providers/app_state.dart  Shared state and onboarding persistence
  screens/                  Onboarding, home, translator, dictionary, profile, settings
  widgets/bottom_nav.dart   Main navigation bar
test/                       Flutter widget tests
android/, ios/, web/, ...   Flutter platform runner projects
```

## Requirements

- Flutter SDK and a compatible Dart SDK. The SDK constraint is declared in `pubspec.yaml`.
- A supported Flutter target such as Android, iOS, web, Windows, macOS, or Linux. Camera preview requires a device/browser and platform that support the Flutter `camera` plugin; simulator and browser camera behavior can vary.

## Run locally

From the repository root:

```sh
flutter pub get
flutter run
```

To choose a connected device or emulator:

```sh
flutter devices
flutter run -d <device-id>
```

The app requests camera access for the translator preview. Grant camera permission on the device when prompted. Android and iOS camera permission entries are included in the platform projects.

## Useful Flutter commands

```sh
flutter analyze
flutter test
flutter build apk
```

The current test suite is only a starter counter test, so passing it would not confirm that the prototype's features work.

## Dependencies

- `provider` for app-wide state.
- `shared_preferences` for onboarding completion.
- `camera` for camera preview.
- `lucide_icons_flutter` and `cupertino_icons` for icons.

## Next steps toward a usable translator

1. Choose or build a PSL recognition model and define its supported vocabulary.
2. Connect camera frames to that model and replace the random sample detection.
3. Add accessible confidence/status feedback and test with PSL users.
4. Decide which user data should persist, then implement storage and account behavior as needed.
5. Replace placeholder actions and sample content, and add tests for navigation, saved phrases, onboarding, and translation behavior.

## License

No license is currently specified in this repository. Ask the project owner before reusing or distributing the code.
