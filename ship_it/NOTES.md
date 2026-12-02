# Practice 14 — Notes

## Level 1 — `version: 1.0.1+2`

`version: 1.0.1+2` in `pubspec.yaml` has two halves.

| Half | Name | Who reads it | Rule |
|---|---|---|---|
| `1.0.1` | versionName / CFBundleShortVersionString | **people** (store page, About screen) | semantic version; change it when users should notice |
| `2` | versionCode / CFBundleVersion | **the store** and the OS | an integer that **must go up on every upload**; the store refuses an equal or lower one, and Android refuses to install a lower one over a higher one |

`build.gradle.kts` reads both from `flutter.versionCode` and `flutter.versionName`, so `pubspec.yaml` is the single place I edit.

Break it on purpose: hard-code `versionCode = 1` in Gradle and bump pubspec to `+3`. About still says `(1)`.
That is the third-upload rejection: the store already has 1 and refuses another 1.

**Split-per-ABI trap:**

- `--split-per-abi` adds `1000 × ABI index` to the versionCode. The arm64 APK came out as **2002**, so About said `1.0.1 (2002)`.
- That offset exists so several APKs can live in one Play listing. We upload an `.aab` to Play and hand out a single APK on GitHub, so the release is built with `-P force-version-code-ignoring-abi=true`.
- `aapt dump badging` now prints `versionCode='2' versionName='1.0.1'`.

## Level 2 — the upload key

- The key is at `~/upload-keystore.jks`, outside the project, alias `upload`, RSA 2048, valid for 10 000 days.
- The passwords are only in `android/key.properties`, which is gitignored and has permissions 600.
- **Backup:** TODO, copy `~/upload-keystore.jks` and `android/key.properties` to ______________ (not this laptop: an encrypted USB stick or a password manager). Do not write the password here.

`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk` prints `Not a signed jar file`.

- That is not a missing signature.
- `minSdk` is 24, so Gradle signs with **APK Signature Scheme v2** only, with no v1/JAR signature, and `keytool` only reads v1.
- The tool that reads v2 is `apksigner`:

```
$ apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
Signer #1 certificate DN: CN=Zhanibek Sultanbek, OU=Mobile Development, O=KBTU, L=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: 153431ba8c8a4b73eca76cf5619246b197382bfbc95385cea26ad269e3ee6f6b
```

It shows my alias's certificate, not `CN=Android Debug`.

**If I had committed the key and `key.properties`:**

- A classmate could build *any* APK with applicationId `kz.zsultanbek.backstage`, sign it as me, and Android would install it **as an update** over my app, keeping its data and its permissions.
- On Play they could upload it to my listing if they also had the account.

**What Play App Signing changes:**

- Google holds the real *app signing key*. My `.jks` is only the *upload key*.
- If the upload key leaks or is lost, I ask Google to reset it. Users' installs are signed by Google's key, so nothing breaks for them.

**Scrubbing a file from history:**

1. `git filter-repo --invert-paths --path android/key.properties`, or the older `git filter-branch --index-filter 'git rm --cached --ignore-unmatch android/key.properties' -- --all`
2. `git push --force --all`

After that the key still counts as compromised (clones, forks and caches keep it), so it must be replaced.

## Level 3 — environments

`--dart-define` values are **compile-time constants**: `String.fromEnvironment` is evaluated when the app is built and baked into the binary.

A tester on a phone cannot rebuild the app, so the developer API-host switch reads `shared_preferences` at startup instead. It is a runtime value, chosen in Settings and applied on the next start.

It must never be visible in a release build:

- Anyone holding the APK could point the app at their own server and capture the token and data.
- It is not something a user should ever see.

It sits behind `if (kDebugMode)`, and `kDebugMode` is a `const`, so the tree shaker removes the tile and the prefs read from release builds completely.

`grep -rn fromEnvironment lib/` prints only `lib/core/env.dart`.

## Level 4 — icon, splash, name

- Icon: equalizer bars on deep navy `#0D1B3E`, generated as a 1024² PNG with no alpha (iOS), plus a transparent foreground layer for the adaptive icon (`mipmap-anydpi-v26`).
- Splash: the same bars on the same navy, including an Android 12 image (1152², inside the 768 circle) in `values-v31`.
- `android:label="Backstage"` and `CFBundleDisplayName = Backstage`.
- `INTERNET` is declared in the main `AndroidManifest.xml`. `aapt dump badging` on the release APK shows `uses-permission: name='android.permission.INTERNET'`.

## Level 5 — the release

| Build | Size |
|---|---|
| `flutter build apk --debug` (all ABIs, JIT, no shrinking) | **162.7 MB** |
| `app-arm64-v8a-release.apk` (AOT, obfuscated, minified, one ABI) | **17.9 MB** |
| `app-release.aab` (all ABIs, the Play upload) | 52.3 MB, **cannot be installed** directly; Play builds per-device APKs from it |

`releases/1.0.1+2/` (gitignored) holds:

- `backstage-1.0.1+2-arm64-v8a.apk`
- `symbols/`
- `SHA256SUMS`

The symbols belong to *this* build only. A crash from 1.0.1+2 can only be read with these files.

**A crash log without symbols** (obfuscated) looks like this:

```
#00 abs 0000007a1c2e3f44 virt 00000000001e3f44 _kDartIsolateSnapshotInstructions+0x1a2b44
#01 abs 0000007a1c2d8c10 virt 00000000001d8c10 _kDartIsolateSnapshotInstructions+0x197810
```

It has no file names, no line numbers and no class names: just offsets.

To turn it back into file names:

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

## Real phone — TODO (you)

- Install `releases/1.0.1+2/backstage-1.0.1+2-arm64-v8a.apk` from the file on a real phone, over mobile data, not from the IDE.
- Check, in order:
  1. first launch
  2. airplane-mode launch: the cached lineup with the offline banner
  3. *Take photo* with the camera permission denied: a SnackBar, no crash
  4. rotate
  5. About must say `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`
- Save `screenshot_about_release.png` from the phone, and `screenshot_release_page.png` of the GitHub Release.
