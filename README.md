# TripTally: Fuel & EV trip cost calculator

A private, offline Flutter app for estimating trip fuel and charging costs,
splitting them between passengers, comparing vehicles and planning a monthly
budget.

**[Live web demo →](https://sufyan5008.github.io/tripcost/)**

| Welcome | Trip cost | Fuel vs. EV |
|:---:|:---:|:---:|
| <img src="docs/screenshots/onboarding.png" width="220"> | <img src="docs/screenshots/trip.png" width="220"> | <img src="docs/screenshots/compare.png" width="220"> |

## Features
- **Trip:** live cost estimate, round trip, editable price, split between people, save and share
- **Compare:** any two vehicles (fuel vs. EV), savings per trip and per 1,000 km/mi
- **Budget:** daily commute → per day, week, month and year, plus how your other vehicles compare
- **Garage:** fuel (petrol, diesel, LPG) and electric vehicles, with battery size, home and public charging rates
- **Settings:** currency, km/mi, litres/gallons, km/L, L/100 km, mpg, EV units, charging loss, dark mode, delete all data

## Open in Android Studio
1. Android Studio → **Open** → select this `tripcost` folder.
2. Install the Flutter and Dart plugins if prompted.
3. Run `flutter pub get` (or click *Pub get* in the banner).
4. Pick an emulator or a phone and press **Run**.

## Project structure
```
lib/
  main.dart               App entry, theme, onboarding gate
  core/                   Units, calculator, formatting, theme, currencies
  models/                 Vehicle, SavedTrip, AppSettings
  state/app_state.dart    Local storage (SharedPreferences) + state
  screens/                Trip, Compare, Budget, Garage, History, Settings, Onboarding
  widgets/                Shared UI components
test/                     Unit tests for calculations and units
docs/privacy-policy.html  Privacy policy to host publicly
```

## Before your first upload

### 1. Choose your application ID (permanent)
It is set to `com.sufyanhashmi.tripcost`. Once published it can **never** change.
To use your own (for example `com.yourname.tripcost`), change `applicationId`
and `namespace` in `android/app/build.gradle.kts`, and move
`MainActivity.kt` to the matching package folder.

### 2. Create an upload key (one time)
```bash
keytool -genkey -v -keystore ~/tripcost-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Then create `android/key.properties`:
```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=/Users/YOUR_USER/tripcost-upload.jks
```
Back up the `.jks` file and passwords somewhere safe. **Never** commit or share them.
`key.properties` and `*.jks` are already git-ignored.

### 3. Build the app bundle
```bash
flutter build appbundle --release
```
Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console.

For each new release, increase `version:` in `pubspec.yaml`
(for example `1.0.1+2`; the number after `+` must always go up).

### 4. Play Console
See `PLAY_CONSOLE_GUIDE.md` in `~/Documents/TripTally Play Store` (kept outside the
project, together with the store icon and feature graphic) for the listing
text, Data safety answers, content rating and the 12-tester closed-test rule.

## Tests

```bash
flutter test
```
15 tests cover the cost calculator, unit conversions and the main app flows.

## Author

**Sufyan Hashmi**, Senior Flutter & Android Developer · [LinkedIn](https://www.linkedin.com/in/sufyan-hashmi08/)
