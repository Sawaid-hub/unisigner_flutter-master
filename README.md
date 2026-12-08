# Unisigner Flutter

Unisigner is a Flutter app prototype for exploring communication between deaf and hearing people through sign language. Its current interface focuses on Pakistan Sign Language (PSL) and includes a camera-based translator screen, a sign dictionary, saved phrases, onboarding, and profile/settings screens.

> **Project status:** This is an early prototype. The camera preview is real, but sign recognition is simulated with randomly selected sample words. The app does not currently translate live sign language.

## Features in the prototype

- Onboarding flow, with completion saved on the device.
- Home screen with shortcuts to translation and the dictionary.
- Translator screen with camera preview, camera switching when multiple cameras are available, simulated detection, and translation history. History stays in memory unless a signed-in user opts in to saving translated text.
- Dictionary screen with category filtering, search, and saved phrases. Demo mode shows sample signs; backend mode reads published signs from Supabase and shows an empty state until reviewed PSL content is published.
- Profile, profile editing, history, theme, help, and about screens.
- Shared in-memory app state using Provider.

## Current limitations

- Sign detection selects a random word from a fixed list; it does not analyze camera frames or recognize gestures.
- Dictionary signs and several profile/statistics values are sample data.
- Only PSL is defined as a sign language in the app.
- Demo data is held in memory and resets when the app restarts. Onboarding completion is persisted with `shared_preferences`; signed-in users can persist saved phrases and opt-in translation text through Supabase.
- Some controls are visual placeholders or have no implemented action. The password screen, for example, displays a success message without changing an account password.
- Supabase connection setup, a starter schema/RLS migration, account sign-in/creation, password reset/change, and profile repository wiring are present, but the app has not been connected to a live Supabase project yet. Speech-to-text, text-to-speech, and a translation model are not configured.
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

Unisigner requires Supabase configuration and no longer silently starts with sample data when the backend is missing. For local development, start Docker Desktop and use the launcher below. `flutter run` without Supabase settings displays a setup message instead of opening the app.

From the repository root, start the local backend and app with:

```powershell
flutter pub get
.\scripts\run_local.ps1
```

### Run with the backend foundation

For a hosted development Supabase project, run with its project URL and **publishable** key:

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

On PowerShell, you can put the command on one line:

```powershell
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

The initial schema migration is in `supabase/migrations/`. The Supabase CLI is pinned in `package.json` and `package-lock.json` so migration commands use the project version.

For the local backend, start Docker Desktop, then run this PowerShell launcher from the repository root:

```powershell
.\scripts\run_local.ps1
```

The launcher starts Supabase, reads its local API URL and publishable key without printing them, and starts Flutter in Chrome with those values. When Flutter exits, it stops the local Supabase stack. To keep Supabase running after Flutter exits, add `-KeepSupabaseRunning`. To use another Flutter target, pass its device ID with `-Device`, for example `-Device emulator-5554`.

```powershell
.\scripts\run_local.ps1 -Device emulator-5554 -KeepSupabaseRunning
```

If PowerShell blocks running the script, allow scripts only for the current terminal session and run it again:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\run_local.ps1
```

To apply migrations to a hosted development project, authenticate with the CLI and link that project:

```powershell
npx supabase login
npx supabase link --project-ref YOUR_DEVELOPMENT_PROJECT_REF
npx supabase db push
```

`supabase login` opens a browser so you can sign in. The linked project also asks for its database password; enter it in the local prompt and do not commit it or place it in Flutter configuration. Then run Flutter with the project URL and publishable key as shown above for hosted values.

Deploy the `delete-account` Edge Function with `npx supabase functions deploy delete-account` before using account deletion. It requires a signed-in user and uses server-managed credentials; **never put a service-role/secret key in Flutter or commit it to Git.**

Backend implementation progress and remaining milestones are tracked in [`plan.md`](plan.md).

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

The test suite covers backend configuration, authentication inputs, data repositories, privacy and security checks, app state, and key screen flows.

## Dependencies

- `provider` for app-wide state.
- `shared_preferences` for onboarding completion.
- `camera` for camera preview.
- `lucide_icons_flutter` and `cupertino_icons` for icons.
- `supabase_flutter` for the backend client (currently only initialized when configured).

## Next steps toward a usable translator

1. Choose or build a PSL recognition model and define its supported vocabulary.
2. Connect camera frames to that model and replace the random sample detection.
3. Add accessible confidence/status feedback and test with PSL users.
4. Decide which user data should persist, then implement storage and account behavior as needed.
5. Replace placeholder actions and sample content, and add tests for navigation, saved phrases, onboarding, and translation behavior.

## License

No license is currently specified in this repository. Ask the project owner before reusing or distributing the code.
