# Asthma Passport

A Flutter app for tracking asthma control — daily diary, peak flow measurements, asthma control tests, an emergency contact card, and a digital health passport.

## Getting started

The project is pinned to **Flutter 3.27.3** (Dart 3.6.1) with [FVM](https://fvm.app), via [`.fvmrc`](.fvmrc). FVM installs that version for this project only, so it works whatever your global `flutter` version is.

One-time setup on each machine:

```bash
brew tap leoafarias/fvm
brew install fvm

# From the project folder:
fvm install    # downloads the version in .fvmrc
fvm use        # creates the .fvm/flutter_sdk link (git-ignored) that VS Code uses
```

Then prefix every Flutter command with `fvm`. Plain `flutter` runs your global SDK, which may be a different version:

```bash
fvm flutter pub get
fvm flutter run --flavor prod
```

VS Code picks up the pinned SDK from `dart.flutterSdkPath` in [`.vscode/settings.json`](.vscode/settings.json). Reload the window after running `fvm use`.

To upgrade Flutter, run `fvm use <version>`, then `fvm flutter pub upgrade`. Test the app, then commit `.fvmrc` and `pubspec.lock` together.

## Environments

The app has two build flavors, `prod` and `staging`, each with its own application ID/bundle ID and app name so both can be installed on the same device at once:

| Flavor    | App name                     | Android application ID                 | iOS bundle ID                          |
|-----------|-------------------------------|-----------------------------------------|------------------------------------------|
| `prod`    | 氣喘健康護照                   | `tw.org.cch.AsthmaPassport`              | `tw.org.cch.AsthmaPassport`              |
| `staging` | 氣喘健康護照 (Staging)          | `tw.org.cch.AsthmaPassport.staging`      | `tw.org.cch.AsthmaPassport.staging`      |

The flavor also drives the API base URL configured in [`lib/config/api_config.dart`](lib/config/api_config.dart) — no separate flag needed.

```bash
# Run
fvm flutter run --flavor prod       # or --flavor staging

# Build
fvm flutter build apk --flavor prod
fvm flutter build appbundle --flavor prod
fvm flutter build ios --flavor prod
fvm flutter build ipa --flavor prod
```

Add the same `--flavor` flag to your IDE's run/debug configuration. Commands that take no flavor (e.g. `fvm flutter test`) default to prod. Always pass `--flavor` to `build`. Without it, Gradle builds both flavors, and Flutter reports "failed to produce an .apk file" even though the APKs are in `build/app/outputs/flutter-apk/`.

## iOS distribution (Enterprise)

The prod iOS app is distributed in-house over the web, signed with the enterprise provisioning profile `CCH氣喘APP` (team `M4N7L6874K`, expires 2027-08-28). Install the profile by copying it to `~/Library/MobileDevice/Provisioning Profiles/CCHAPP.mobileprovision`. The "iPhone Distribution: CHANGHUA CHRISTIAN HOSPITAL" certificate must be in your keychain.

1. Build the archive:
   ```bash
   fvm flutter build ipa --flavor prod
   ```
   This finishes with an error that `Runner.app` "requires a provisioning profile". That's expected: Flutter tries an App Store export, and this profile is Enterprise. The archive at `build/ios/archive/Runner.xcarchive` is fine.
2. Open the archive in Xcode (`open build/ios/archive/Runner.xcarchive`) and choose **Distribute App → Enterprise**.
3. Turn on the distribution manifest and fill in:

   | Field | Value |
   |---|---|
   | Name | `氣喘健康護照` |
   | App URL | `https://dpt.cch.org.tw/cch_mvpn/web_cms/upload/app/cch_asthmapassport/cch_asthmapassport.ipa` |
   | Display Image URL | `https://dpt.cch.org.tw/cch_mvpn/web_cms/upload/app/cch_asthmapassport/image.57x57.png` |
   | Full Size Image URL | `https://dpt.cch.org.tw/cch_mvpn/web_cms/upload/app/cch_asthmapassport/image.512x512.png` |

4. Rename the exported `Runner.ipa` to `cch_asthmapassport.ipa`, then upload it with `manifest.plist` to the `cch_asthmapassport/` folder on the server.

## Project structure

```
lib/
  config/     # Environment/API configuration
  components/ # Shared reusable widgets (buttons, text fields, dialogs, forms, ...)
  pages/      # App screens, grouped by feature (asthma_diary, peak_flow, health_passport, ...)
  services/   # API/data access layer (auth, api, emergency contact)
  theme/      # Colors, typography, and shared styling
```

## Services

- `AuthService` — login/register/session persistence. `login` calls the real backend (`POST /user/login`); `register` is still mocked pending a backend endpoint. `loginWithGoogle`/`loginWithLine` call `POST /user/login/google`/`POST /user/login/line` (see below).
- `ApiService` — app data (weather, tests, passport, history, etc.). Currently mocked; endpoints will be wired up as they become available.

## Third-party login

- **Google Sign-In** — the "使用 Google 登入" button uses the `google_sign_in` package, backed by OAuth clients in a dedicated Google Cloud Console project (iOS + Android, no Web client). See [`docs/google-sign-in.md`](docs/google-sign-in.md) for setup steps, current client IDs/config, and outstanding items (backend endpoint, release-build SHA-1, publishing).
- **LINE Login** — the "使用 LINE 登入" button uses the `flutter_line_sdk` package, backed by a single LINE Login channel shared across platforms. See [`docs/line-login.md`](docs/line-login.md) for setup steps and outstanding items (email permission application, backend endpoint).
