# Crocky — security notes

This build is **UI and folder architecture only**. It contains mock data, no
backend package, no network client and no persistent storage.

## Data handling

- All products, orders, users and addresses live in `lib/features/*/data/mock_data.dart`
  and stay in memory. Nothing is written to disk, preferences or a database.
- Account screens say so explicitly; a "sign in" only validates the form and
  opens the shell. No credential is stored, hashed or transmitted.
- There is no analytics, crash reporting or advertising SDK.

## Navigation and route arguments

Route arguments are treated as an untrusted boundary (a future edit or deep
link can push anything).

- Every route name is a constant in `lib/core/routes/app_routes.dart`.
  Screens never build route strings by hand.
- Parameterised routes are resolved in one place (`CrockyApp.onGenerateRoute`).
- `lib/core/routes/route_args.dart` validates every argument:
  - department falls back to `men`, season to `Summer`, unknown params are dropped;
  - ids must be non-empty strings, otherwise the screen shows a safe empty state;
  - tab indices are clamped to `0..4`.
- `onUnknownRoute` renders a "page not found" screen instead of crashing.
- The add-address route is typed (`MaterialPageRoute<Address>`), so the caller
  receives an `Address` or `null` — never an arbitrary object.

## Input validation

- `lib/core/utils/validators.dart` checks names, email shape, Egyptian mobile
  numbers, password strength, password confirmation and address fields.
- Password fields are obscured by default with an explicit show/hide toggle.
- Text fields use `autofillHints` and no value is logged.

## Android hardening

`android/app/src/main/AndroidManifest.xml`:

- `android:allowBackup="false"` and `android:fullBackupContent="false"` — no
  adb/cloud backup of app data.
- no `INTERNET` permission in the release manifest (only the debug manifest
  keeps it for hot reload);
- `android:usesCleartextTraffic="false"` plus
  `res/xml/network_security_config.xml` with cleartext disabled;
- `android:screenOrientation="portrait"`;
- only the launcher activity is exported;
- dark launch theme, so no white flash before the first frame.

## Backend configuration

`lib/core/config/api_config.dart` is intentionally empty:

- `baseUrl` and `apiKey` are empty strings, marked `TODO`;
- no secret is committed, and `isConfigured` stays `false`;
- when a real API is added: use HTTPS only, keep privileged keys server-side,
  inject public configuration with `--dart-define`, and re-validate every input
  on the server.

## Release checklist

- Add a real upload/release signing config (the template still signs release
  with the debug key).
- Re-run `flutter analyze` and `flutter test` before shipping.
- If a network layer is added, add certificate pinning and remove the demo
  disclaimers from the auth screens.
