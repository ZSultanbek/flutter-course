# Backstage — a Flutter REST client

The festival lineup in your pocket: browse the acts, filter them by stage, and keep the lineup when the signal dies in the crowd.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it

```
flutter pub get
flutter run                                              # defaults: local, jsonplaceholder.typicode.com
flutter run --dart-define=USE_FAKES=true                 # no network needed: two artists from a fake
flutter run --dart-define-from-file=env/local.json       # the local environment
flutter build apk --release --dart-define-from-file=env/prod.json
```

The release as shipped:

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json -P force-version-code-ignoring-abi=true
```

Release APK (arm64): see **Releases** → v1.0.1. It installs on any Android phone.

## Architecture (five lines)

- `features/<name>/`: screen, ChangeNotifier, repository, per feature (`artists`, `auth`, `settings`, `profile`)
- `core/api/`: ApiClient with `Uri.https`, a 10 s timeout and a sealed `ApiException`; `core/env.dart` is the only `fromEnvironment`
- repositories behind interfaces; `FakeArtistRepository` for tests and demo mode (`USE_FAKES`); `main.dart` is the only composition root
- storage: shared_preferences (settings), flutter_secure_storage (token), a JSON file cache (offline lineup)
- `flutter test`: 10 tests (fromJson, model, error mapping with MockClient, one widget test); `tool/check_layers.sh` keeps dependencies pointing down

## Team

| Area | Owner | Reviewer |
|---|---|---|
| artists (list, detail, cache, repository) | ZSultanbek | — |
| auth, settings, profile | ZSultanbek | — |
| release (signing, environments, icon, splash) | ZSultanbek | — |

## Pre-release checklist (14 boxes)

Proof for each box is in brackets. Boxes marked **(you)** need the real phone, the backup drive or GitHub.

- [x] 1. **applicationId** is reverse-domain and mine [`kz.zsultanbek.backstage`, `build.gradle.kts`]
- [x] 2. **Version** comes from pubspec and was bumped [`1.0.1+2`; `aapt`: `versionCode='2' versionName='1.0.1'`]
- [x] 3. **Signed with my upload key**, not debug [`apksigner`: `CN=Zhanibek Sultanbek, O=KBTU`]
- [ ] 4. **Key backed up** off this laptop **(you)** [place written in NOTES.md, no password]
- [x] 5. **No secret ever committed** [`git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing]
- [x] 6. **Production environment** baked in [`env/prod.json`; About shows `prod`]
- [x] 7. **No developer switch in release** [`if (kDebugMode)` in `settings_screen.dart`]
- [x] 8. **INTERNET** in the main manifest [`aapt`: `uses-permission: android.permission.INTERNET`]
- [x] 9. **App name** [`application-label:'Backstage'`, `CFBundleDisplayName`]
- [x] 10. **Icon**, adaptive on Android [`assets/icon/`, `mipmap-anydpi-v26`]
- [x] 11. **Splash**, Android 12 included [`assets/splash/`, `values-v31`]
- [x] 12. **Obfuscated, symbols archived** with the APK [`releases/1.0.1+2/symbols/`]
- [x] 13. **Quality gates green** [analyze 0, format clean, 10 tests, layers empty; see below]
- [ ] 14. **Installed from the file on a real phone over mobile data**: first launch, airplane mode, camera denied, rotate, About **(you)** [`screenshot_about_release.png`, `screenshot_release_page.png`]

## Quality checklist

```
$ flutter analyze
No issues found! (ran in 2.6s)

$ dart format .
Formatted 35 files (0 changed) in 0.15 seconds.

$ flutter test
00:00 +10: All tests passed!

$ ./tool/check_layers.sh
(nothing printed, exit 0)
```
