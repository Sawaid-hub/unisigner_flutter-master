# Unisigner Backend Plan

## Mini-goal tracker

Work through these milestones in order. Each one should stay small enough to review and validate before moving on.

| # | Mini-goal | Status | Result / next step |
| --- | --- | --- | --- |
| 1 | Backend foundation | Verified locally | Docker Desktop and the local Supabase stack run. The migration is applied, database lint passes, the REST endpoint returns HTTP 200, and the configured Flutter app loads the backend dictionary empty state. A hosted production project is still a release setup task. |
| 2 | Authentication and profiles | In progress | API checks passed locally for signup, profile creation, sign-in, own-profile update, RLS isolation, and sign-out. The Flutter app currently opens Profile in guest mode; a reachable sign-in route and authenticated UI/session flow still need verification. |
| 3 | Persistent app data | In progress | Saved phrases, user preferences, opt-in translation history, and published dictionary reads have repository paths. Next: add reviewed content and verify live persistence. |
| 4 | Privacy controls | In progress | History is off by default, writes require database opt-in, clear-history works, and a confirmed server-side account deletion flow is implemented. Next: add data export and verify deletion/retention against a live Supabase project. |
| 5 | PSL recognition | Not started | Select and validate a PSL dataset/model; replace simulated recognition only after evaluation. |
| 6 | Production readiness | Not started | Add integration/RLS checks, CI, staging configuration, monitoring, and release steps. |

### Current working slice

- The app requires Supabase configuration at startup; missing settings show a setup screen instead of silently loading demo data.
- The local PowerShell launcher starts Docker Supabase and initializes the app using its `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` values.
- Configuration validation rejects partial values, privileged Supabase secret/service-role keys, non-HTTPS remote endpoints, URL credentials, query parameters, and fragments while allowing local HTTP and legacy anon keys.
- A first migration defines profiles, preferences, signs, saved phrases, translation history, indexes, triggers, and RLS policies.
- Local `.env` files and Supabase CLI temporary state are ignored by Git. Never put a service-role key in the Flutter app.
- The Supabase CLI is pinned in `package.json`/`package-lock.json`; `README.md` documents local and hosted migration workflows.
- Phase 1 local development foundation is verified against a local Supabase stack. Hosted development/production projects are not configured yet and are not required for local iteration.
- Current focus: finish the phase 2 account experience and session verification before moving to later backend milestones.

#### Phase 1 verification record

- Passed: `flutter test` (51 tests total), including the configuration, bootstrap, security audit, app state, repository, and widget suites.
- Passed: `flutter analyze` with no issues; `git diff --check`; Git ignore checks confirm `.env`, `.env.*`, `supabase/.temp/`, and `node_modules/` are ignored and no local secrets/config paths are tracked.
- Passed: `flutter build web --release` in demo mode after the configuration hardening. This verifies the current Flutter app compiles for web without backend configuration; it is not a live Supabase connectivity check.
- Fixed: the widget test helper previously awaited a zero-duration timer without advancing Flutter's fake clock, causing navigation tests to hang. The helper now awaits only the mocked preferences operation; offscreen taps and an ambiguous text finder were corrected, and the full suite passes.
- Passed: Supabase CLI 3.5.0 runs from the pinned project dependency and reads `supabase/config.toml`; Docker Desktop Engine runs the local Supabase stack.
- Passed: the local migration is applied, `supabase db lint --local` reports no schema errors, and a REST read to the signs endpoint returns HTTP 200.
- Passed: the Flutter web app, launched with local Supabase build-time values, loads the dictionary empty state from the backend. This confirms the app reaches the local API; the catalog is empty until reviewed PSL content is published.
- Docker note: core database, auth, REST, storage, realtime, gateway, and Studio containers are running. The optional Vector log collector restarts because it cannot connect to Docker's log endpoint at `192.168.65.254:2375`; local database, REST, auth, and app checks passed despite this collector issue.

### Authentication mini-slice

- `AuthRepository` now provides sign-up, sign-in, sign-out, password reset, password update, current-user access, and auth-state changes.
- `ProfileRepository` reads and updates the signed-in user's profile; database RLS remains the access-control boundary.
- The Account screen uses the auth repository for sign-up, sign-in, and password reset; the profile settings action signs out an active session.
- After sign-in, the account screen loads the user's profile row when available. Editing a signed-in user's display name writes to the profile table; email is read-only because it belongs to the auth account.
- Password changes now re-authenticate with the current password before updating it.
- Local email/password checks have unit tests. These do not replace Supabase-side validation or live integration tests.
- Verified against local Supabase: signup creates the auth user and profile row; password sign-in restores the same user; profile updates persist; a second account cannot read or update the first account's profile; sign-out succeeds. Temporary test accounts were deleted afterward.
- The Flutter Profile screen currently displays the guest profile and profile editor. It does not expose an obvious sign-in entry point there, so authenticated UI/session restoration and profile editing through the app remain unverified; locate or add a clear route before considering this phase complete.

### Saved phrases mini-slice

- Added a Supabase repository for listing, creating, favoriting, and deleting the current user's phrases. Queries filter by the active user and RLS remains the final access-control check.
- App state listens for auth changes, loads the matching user's saved phrases, clears them on sign-out, and exposes loading/error state.
- The dictionary's Phrases tab now lists all saved phrases and supports add, favorite, and delete actions. In backend mode, signed-out users are directed to sign in.
- Demo mode continues using its in-memory sample phrases. Repository/state behavior is covered with a fake store; a live database/RLS integration test still needs a development Supabase project.

### Translation history and preferences mini-slice

- User preferences now include dark mode, history opt-in, and analytics consent; all default to false in the database model.
- History is stored only when the user is signed in and enables Save Translation History. The database insert policy also checks that preference, so an app bug cannot bypass the opt-in.
- Stored history contains translated text, language, mode, and timestamp. It does not include camera frames or source media.
- The privacy screen can clear the current user's server history and request account deletion after explicit confirmation. Deletion runs in an authenticated Edge Function, derives the user ID from verified claims, and uses admin privileges only for Auth deletion; the app has no privileged key. Data download remains unavailable.
- Account deletion is implemented but not live-verified. Deploy the `delete-account` Edge Function before enabling this flow against a configured Supabase project; verify auth deletion and cascade behavior with test accounts.
- Local state tests cover the opt-in gate and clear action; live Supabase policy tests remain pending until a development project is connected.
- Account changes clear prior profile/history state, and delayed profile, phrase, preference, and history responses are discarded after the session changes.

### Published dictionary mini-slice

- Added a read-only catalog repository that fetches only published signs for the selected language. Public access is limited by the database policy to `published = true` rows.
- When backend mode is configured, the dictionary uses backend content and shows loading, retry, and empty states. Demo mode keeps the sample list.
- The sample signs have not been uploaded or marked as reviewed. The connected dictionary stays empty until PSL content is reviewed and published.
- Per-user sign favorites are not persisted yet; the screen says so in backend mode rather than showing sample favorites as account data.

## Goal

Turn the current Flutter prototype into an app with real accounts, persistent user data, and a validated Pakistan Sign Language (PSL) recognition feature.

The app currently has sample profile and phrase data, keeps most state in memory, and simulates sign detection with sample words. Backend services will provide accounts and data storage; they do not replace the need to build and validate a sign-recognition model.

## Recommended first-release architecture

- **Flutter app:** UI, account flows, camera preview, and calls to backend services.
- **Supabase Auth:** sign-up, sign-in, sign-out, password reset, and account identity.
- **Supabase Postgres:** profiles, reviewed sign-dictionary entries, saved phrases, translation history, and user preferences.
- **Row Level Security (RLS):** restrict each user to their own private rows.
- **Sign recognition:** keep camera frames on the device if a suitable model can meet the accuracy and speed requirements. If server inference is required, add a separate inference service and send only the minimum necessary data.

Supabase provides a Flutter client and supports database access protected by Postgres RLS policies. See the [Flutter quickstart](https://supabase.com/docs/guides/getting-started/quickstarts/flutter) and [RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security).

## Product decisions to make first

1. Define the first supported PSL vocabulary and have the content reviewed by PSL users.
2. Set the first recognition target: a limited set of individual signs is a practical MVP; continuous signing and sentence translation are a larger, separate goal.
3. Decide whether accounts are required for the MVP or whether dictionary browsing should work without sign-in.
4. Decide which user data is retained, for how long, and whether users can export or delete it.
5. Keep camera footage on the device by default. If clips are ever collected for model improvement, make that opt-in and explain retention and deletion.

## Implementation phases

### Phase 1: Backend foundation

- Create separate development and production backend projects.
- Add the Flutter Supabase client and initialize it from build-time configuration.
- Keep publishable client configuration separate from privileged service credentials; never put a service-role secret in the mobile app or source control.
- Add versioned database migrations so schema changes can be reviewed and reproduced.

**Done when:** the Flutter app can connect to the development backend, and configuration contains no privileged secrets.

### Phase 2: Authentication and profiles

- Build sign-up, sign-in, sign-out, password reset, and session restoration.
- Add a `profiles` row linked to the authenticated user.
- Replace the hard-coded sample profile with profile reads and updates.
- Make the password and logout controls perform real operations and show recoverable errors.

**Done when:** a user can create an account, return in a later session, update their profile, and sign out.

### Phase 3: Persistent app data

- Move reviewed dictionary entries from the hard-coded list into a `signs` table.
- Add user-owned `saved_phrases` and `translation_history` tables.
- Add create, list, update, and delete operations for phrases and history.
- Implement clear-history, export-data, and delete-account behavior before presenting those controls as functional.
- Decide whether a small dictionary cache is needed for offline browsing.

**Done when:** saved data survives app restarts, and users can manage their data from the app.

### Phase 4: Security and privacy

- Enable RLS on every table exposed to the app.
- Write policies so authenticated users can read or change only rows tied to their own user ID. Keep dictionary content read-only for normal users.
- Validate all inputs and enforce reasonable request limits.
- Do not store raw camera frames or log camera content by default.
- Review account deletion, session handling, data retention, and recovery behavior.

**Done when:** automated tests prove that one test account cannot read, update, or delete another account’s private data.

### Phase 5: PSL recognition

- Gather or select a properly licensed, representative PSL dataset with clear labels.
- Work with PSL users to check vocabulary, signing variation, and evaluation criteria.
- Train or select a model for the agreed first-release scope.
- Benchmark accuracy, latency, device support, and confidence calibration.
- Replace the random sample-word detection with model inference and show a clear “uncertain” state when confidence is low.
- Prefer on-device inference for privacy and low latency when feasible. If inference runs remotely, authenticate requests, limit payload size and rate, and define whether any input is retained.

**Done when:** results are measured against held-out data and reviewed with PSL users; the UI no longer presents simulated output as recognition.

### Phase 6: Flutter integration and resilience

- Add repository/service classes between screens and Supabase so UI code does not contain database queries directly.
- Add loading, empty, offline, expired-session, permission-denied, and retry states.
- Replace mock data and placeholder buttons incrementally, keeping local sample data only for explicit demo mode.
- Ensure privacy/settings controls reflect saved settings and explain unavailable features honestly.

**Done when:** all connected screens use real services and fail gracefully when the network or backend is unavailable.

### Phase 7: Testing and release

- Unit-test data repositories, validation, and session handling.
- Integration-test sign-in, profile updates, phrase/history persistence, deletion, and RLS isolation.
- Run tests and static analysis in GitHub Actions for every pull request.
- Use a staging backend for pre-release checks; keep production credentials in GitHub environment secrets.
- Add production signing and store deployment only after the app, privacy behavior, and model are ready.

**Done when:** CI passes against staging, production credentials are protected, and a release build can be reproduced from a tagged commit.

## Suggested initial data model

| Table | Purpose | Important fields |
| --- | --- | --- |
| `profiles` | User profile | `id` (auth user ID), `display_name`, `created_at`, `updated_at` |
| `signs` | Reviewed dictionary | `id`, `language_code`, `term`, `description`, `category`, `difficulty`, `media_path`, `published` |
| `saved_phrases` | User-owned phrases | `id`, `user_id`, `phrase`, `category`, `is_favorite`, `created_at` |
| `translation_history` | User-owned results | `id`, `user_id`, `result_text`, `language_code`, `confidence`, `created_at` |
| `user_preferences` | User settings | `user_id`, `dark_mode`, `history_enabled`, `updated_at` |

Store only data needed for the feature. Do not duplicate authentication credentials or retain video by default.

## MVP completion checklist

- Accounts and profile updates work across app restarts.
- Dictionary content is reviewed and loads from the backend.
- Saved phrases and translation history persist and can be deleted.
- RLS tests confirm private data is isolated per account.
- Privacy controls match actual data behavior.
- PSL recognition scope, model performance, and limitations are documented and user-tested.
- Debug/demo behavior is clearly separated from production recognition.
