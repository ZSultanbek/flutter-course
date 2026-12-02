# Interview — twenty questions in three sentences

Each answer has three sentences:

1. **Definition.**
2. **Where it lives in my code.**
3. **One level deeper.** Then stop.

The paths point at `ship_it/` (Backstage), unless they say `lab01_studio_sessions/`.

> The numbering follows the lecture's bank where I know it: **10 = watch / read / select**, **14 = JSON int vs double**. Check the others against the slides and renumber if the lecture orders them differently.
>
> ★ = took more than 40 s or started with "it depends" in pair practice. Rehearse those again tomorrow. (Fill in after practising.)

---

### 1. StatelessWidget vs StatefulWidget
A StatelessWidget is described completely by its constructor arguments. A StatefulWidget keeps a `State` object that lives across rebuilds.

`ArtistTile` is stateless. `LoginScreen` is stateful, because it owns two `TextEditingController`s that must be created once and disposed.

The widget object itself is always immutable and thrown away on every rebuild. Only the `State` (and the `Element`) survive.

### 2. Widget, Element, RenderObject
A widget is an immutable description. An element is its live place in the tree. A render object does the layout and the painting.

When `ArtistsModel` notifies, `ArtistsScreen` builds new widgets, but the elements compare them with the old ones and update the existing render objects instead of recreating them.

That comparison is by `runtimeType` and `key`, which is why a `const` widget that is identical to the last one is skipped entirely.

### 3. BuildContext
A `BuildContext` is the widget's `Element`: its position in the tree.

`context.watch<ArtistsModel>()` in `artists_screen.dart` walks *up* from that position to find the provider. That is also why `Navigator.of(context)` finds the nearest navigator.

Using a context after `await` is risky, because the element may be unmounted. In `ArtistsScreen._book` I take `ScaffoldMessenger.of(context)` *before* the `await`.

### 4. setState
`setState` marks this `State`'s element dirty, so its `build` runs again on the next frame.

`LoginScreen` uses it for `_busy`, because that is local UI state nobody else needs.

It rebuilds the whole subtree of that widget. When two screens need the same value, it belongs in a `ChangeNotifier` above them, not in `setState`.

### 5. Keys
A key tells Flutter which old element a new widget corresponds to, when position alone is not enough.

`LoginScreen` has a `GlobalKey<FormState>` to reach the form's state and call `validate()`.

`ValueKey`s matter in reorderable or filterable lists of *stateful* items. Without them the state stays at the index while the data moves.

### 6. const constructors
A `const` widget is created once at compile time and is identical on every build, so Flutter can skip rebuilding it.

`const OfflineBanner()` and `const EmptyLineupView()` in `artists_screen.dart`; `prefer_const_constructors` is on in `analysis_options.yaml`.

That is also why I extracted widgets instead of writing `_buildHeader()` methods: a method cannot be `const` and re-runs on every parent build.

### 7. State lifecycle
In order: `initState` (once), `didChangeDependencies`, `build` (many times), `didUpdateWidget` (new config from the parent), `dispose` (once).

`LoginScreen` disposes its controllers in `dispose`. `AboutScreen` creates its `Future<PackageInfo>` in a field initialiser so it runs once, not on every build.

After `dispose` the state is unmounted: calling `setState` then throws. Hence the `if (mounted)` after the `await` in `LoginScreen._submit`.

### 8. Future, async/await, Stream
A `Future` is one value later. A `Stream` is many values over time. `await` pauses the function until a future completes, without blocking the UI thread.

`ArtistsModel.load()` awaits `_repo.getAll()`. In the Practice 13 trace, `<asynchronous suspension>` is exactly where that await happened.

Dart is single-threaded with an event loop, so heavy synchronous work (a big `jsonDecode`) still freezes frames. That is what `compute`/isolates are for.

### 9. Provider / InheritedWidget
Provider is a wrapper around `InheritedWidget` that creates an object, exposes it to the subtree, and disposes it.

`main.dart` puts `AuthModel`, `SettingsModel` and `ArtistsModel` in a `MultiProvider` above `MaterialApp`, so every route can reach them.

It is placed *above* `MaterialApp` because each pushed route is a sibling under the Navigator. A provider placed inside one screen is not visible from the next screen.

### 10. watch vs read vs select
- `watch` reads the value *and* subscribes, so the widget rebuilds on every notify.
- `read` just reads, with no subscription.
- `select` subscribes to one derived value only.

`ArtistsScreen.build` uses `watch`. Callbacks like `onPressed` use `read` (`_book`). `app.dart` uses `context.select<SettingsModel, bool>((s) => s.dark)`, so the whole `MaterialApp` doesn't rebuild when the dev host changes.

`read` inside `build` is a bug: the widget will never update. `watch` inside a callback throws in debug, because a callback is not a build.

### 11. ChangeNotifier and lifting state
A `ChangeNotifier` holds state and calls `notifyListeners()` when it changes. Listeners (widgets via provider) then rebuild.

`ArtistsModel` holds `items`, `loading`, `error`, `query` and `stage`. The screen only renders them and calls `search` / `filter` / `load`.

Lab 1 lifted state with callbacks into `ShellScreen` (`lab01_studio_sessions/lib/screens/shell.dart`). Provider is the same idea without passing callbacks through every constructor.

### 12. Navigation
`Navigator.push` puts a route on a stack and `pop` removes it, optionally returning a value as the push's `Future` result.

`ArtistList` pushes `ArtistDetailScreen(artist: …)` with a `MaterialPageRoute`. `_book` awaits `showDialog<String>` to get the name back.

Lab 1 uses named routes with typed arguments plus `onGenerateRoute` / `onUnknownRoute` (`lab01_studio_sessions/lib/main.dart`), so a bad route shows "Not found" instead of crashing.

### 13. Layout: constraints
Constraints go down, sizes go up, and the parent sets the position.

`ArtistsScreen` puts the list in `Expanded` inside a `Column`. Without it, a `ListView` in a `Column` gets unbounded height and throws.

`Expanded` is `Flexible(fit: FlexFit.tight)`. The yellow-black overflow stripe means a child asked for more than its constraints allowed.

### 14. JSON: int vs double
`jsonDecode` turns `20` into an `int` and `20.5` into a `double`. Both are `num`, so `json['x'] as double` throws when the server sends a whole number.

`Geo.fromJson` in `features/artists/artist.dart` receives `lat` as a *string* (`"-37.3159"`) and does `double.parse(json['lat'] as String)`. The Practice 13 planted bug (a number instead) threw `type 'double' is not a subtype of type 'String'`.

The safe form for numbers is `(json['x'] as num).toDouble()`. An `as` cast is a *claim* about the server, and a test (`artist_test.dart`) should say so.

### 15. Error handling
I turn every failure at the edge into one sealed `ApiException` hierarchy, and the UI switches over it.

`ApiClient._send` / `_check` in `core/api/api_client.dart` map `SocketException` → `NoConnectionException`, 404 → `NotFoundException` and 5xx → `ServerException`. `HttpArtistRepository._parse` maps a `TypeError` → `BadResponseException`.

Because the class is `sealed`, the `switch` in `ErrorView.title` is exhaustive. A new exception type will not compile until the screen handles it.

### 16. Local storage
- `shared_preferences` for small non-secret settings
- secure storage (Keychain/Keystore) for tokens
- files for bigger data

`SettingsModel` keeps `dark` and the dev host in `SharedPreferencesAsync`. `AuthModel` keeps the token through `core/storage/secure_store.dart`. `ArtistsCache` writes the last lineup to `artists.json` in the documents folder.

Prefs are a plain XML/plist file anyone with a rooted phone or a backup can read. That is why the token never goes there.

### 17. Testing
- A unit test checks one class with no network, disk or clock.
- A widget test pumps one screen in a fake environment.
- An integration test drives the real app on a device.

`test/features/artists/`:

- `artist_test.dart`: fromJson
- `artists_model_test.dart`: the model with a fake
- `artist_repository_test.dart`: error mapping with `MockClient`
- `artists_screen_test.dart`: offline view + Retry

10 tests in about 2 seconds, offline.

A *fake* is a working simpler implementation (`FakeArtistRepository`). A *mock* records and verifies calls. I prefer fakes because the test checks behaviour, not call order.

### 18. Architecture and dependency injection
Dependencies point down: screens → models → repositories → the world. Each layer receives its dependencies through the constructor.

`ArtistsModel(this._repo)` asks for the `ArtistRepository` *interface*, and `main.dart` is the only place that picks `HttpArtistRepository` or `FakeArtistRepository`. `tool/check_layers.sh` greps that `package:http` and `material` stay in their layers.

The payoff is the arrange step of a test. Before Practice 13 the model built its own repository, and "NoConnection sets error" could not be written without switching off Wi‑Fi.

### 19. Hot reload vs hot restart
- Hot reload injects changed code and rebuilds, *keeping* state.
- Hot restart reruns `main()` from scratch, losing state.
- A full rebuild is needed for native changes.

Changing `ErrorView`'s text: hot reload. Changing `main.dart`'s composition root or a `--dart-define`: hot restart at least. Changing `AndroidManifest.xml`, `build.gradle.kts` or adding a plugin: a full `flutter run`.

Hot reload doesn't re-run `initState` or field initialisers of existing states. That is why some changes "don't show up".

### 20. Debug, profile, release, and shipping
Debug is JIT with asserts and hot reload. Profile is AOT with tracing for performance work. Release is AOT, optimised and without asserts.

`AboutScreen` shows the mode with `kReleaseMode` / `kProfileMode`. The developer host switch is behind `kDebugMode`, so it is compiled out of release.

The release APK is signed with *my* upload key (`key.properties`, gitignored), its versionCode comes from `pubspec.yaml`, and it is obfuscated with symbols archived in `releases/1.0.1+2/` for `flutter symbolize`. The debug APK is 162 MB, the arm64 release 18 MB.

---

## Three stories (about a minute each)

### A bug in five beats — "the build number that said 2002"

1. **Symptom.** I built the release with `--split-per-abi`, and the arm64 APK reported versionCode **2002** instead of 2. The About screen would have said `1.0.1 (2002)`.
2. **Wrong first guess.** I thought the pubspec bump to `1.0.1+2` had not been picked up and that Gradle had a hard-coded versionCode, so I went looking in `build.gradle.kts`.
3. **What actually found it.** I inspected the artefact instead of the source: `aapt dump badging` on the arm64 APK showed `versionCode='2002'`. Then I read the comment in the Gradle file: split builds add `1000 × ABI index` so the store can host several APKs.
4. **The fix.** For the single APK on GitHub Releases, build with `-P force-version-code-ignoring-abi=true`. For Play, upload the `.aab`, where the offset doesn't apply.
5. **The habit.** I check the *artefact* (`aapt`, `apksigner`), not the config I think produced it. The same habit caught that `keytool -printcert` said "Not a signed jar file" only because the APK is v2-signed.

*(Alternative, from Practice 13: the widget test "shows the offline view and Retry" never saw the spinner. With a zero-delay fake, the retry failed in a microtask before the next frame. The fix was a 100 ms fake delay and `tester.pump(delay)`. Habit: in widget tests, control time explicitly.)*

### A design decision — why `ApiClient` takes an `http.Client`

- **The decision.** `ApiClient(this._client)` receives the `http.Client` instead of creating one, and `HttpArtistRepository` receives the `ApiClient`.
- **The alternative.** Calling `http.get(...)` directly inside the repository.
- **What the alternative would have cost.** Every error-mapping test would need a real server that returns 404, 500 or no network on demand. Those tests would be slow, flaky, and impossible with airplane mode on.
- **What I got instead.** `artist_repository_test.dart` swaps in a `MockClient` in one line, and the 404, 500 and `SocketException` mappings are proven in milliseconds.

### One thing I would do differently

I would inject dependencies from the first day.

- Until Practice 13, `ArtistsModel` built its own `ArtistRepository()`, so the first ten commits of that practice were moves, not features.
- The first test I wanted, "NoConnection sets error", was impossible to write.

Next time I would:

- write the interface and the fake repository *before* the HTTP one, and build every screen against the fake
- put `tool/check_layers.sh` in the repository on day one, so a layer never breaks quietly
