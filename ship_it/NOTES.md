# Practice 13 — Notes

## Level 1 — the layer rule

`tool/check_layers.sh` is the rule *dependencies point down* as two greps:

- `package:http` only in `core/api/` and `*_repository.dart`
- `package:flutter/material` never in a `*_model.dart`, a `*_repository.dart` or `core/api/`

Before the refactor, it printed `lib/api_client.dart`, because the HTTP client was not under `core/api` yet.
After the moves it prints nothing.

Break it on purpose: I added `import 'package:http/http.dart' as http;` to `artists_screen.dart`.
`flutter analyze` only warned *unused import*, and the app still compiled.
The script printed `lib/features/artists/artists_screen.dart` and exited 1.
The compiler has no opinion about layers; the script does.

`main.dart` is the composition root, so it has to create the real HTTP client somewhere.
To keep `package:http` inside `core/api`, `ApiClient` has a second constructor, `ApiClient.live()`, that builds the `http.Client()`.
Tests still use the main constructor, `ApiClient(MockClient(...))`.

## Level 2 — the arrange step

The old model (`git show ee97f14:where_things_go/lib/artists_model.dart`) did
`final ArtistRepository _repo = ArtistRepository();`.

> Against the old model, the first line of "NoConnection sets error" that I cannot write is the arrange step, `final model = ArtistsModel(FakeArtistRepository(fail: true));`. The model built its own repository, so there was no way to hand it one that fails. The only way to get a NoConnection was to switch off the Wi‑Fi, and that is not a unit test.

`grep -rn "HttpArtistRepository(" lib/` prints two lines:

- the call in `main.dart`
- the constructor declaration itself in `artist_repository.dart` (`HttpArtistRepository(this._api, {this.cache});`)

Nobody else constructs it.

Demo mode: in `main.dart`, uncomment the `fake_artist_repository.dart` import and the `FakeArtistRepository()` line, and comment out the `HttpArtistRepository` line.
The app starts with two artists, Aurora Vale and DJ Kestrel, and never touches the network.

## Level 3 — reading a red test

I broke the model on purpose: `on ApiException catch (e) { error = e; }` became `catch (e) {}`.

```
00:00 +3 -1: ... artists_model_test.dart: ArtistsModel.load NoConnection sets error [E]
  Expected: <Instance of 'NoConnectionException'>
    Actual: <null>
     Which: is not an instance of 'NoConnectionException'
  test/features/artists/artists_model_test.dart 24:7  main.<fn>.<fn>
```

Reading it top-down:

1. Which test: *NoConnection sets error*.
2. What it wanted: a `NoConnectionException`.
3. What it got: `null`, because the catch swallowed it.
4. Which `expect`: line 24.

## Level 4 — why a widget and not a `_buildHeader()` method

> A widget can be `const` and has its own `Element`, so it rebuilds alone and is skipped when nothing changed. A method is re-run on every parent build. A widget also shows up by name in DevTools ("Track widget rebuilds") and can be pumped and tested on its own; a method can do none of that.

The widget test uses a fake with a 100 ms delay:

- With `Duration.zero`, the failed retry finishes in a microtask before the next frame, so the spinner is never on screen.
- With the delay, `tester.pump()` after the tap draws the loading frame, and `tester.pump(delay)` lets the retry finish so no timer is left pending.

Break it on purpose: I renamed `Retry` to `Try again` in `error_view.dart`.

```
Expected: exactly one matching candidate
  Actual: _TextWidgetFinder:<Found 0 widgets with text "Retry": []>
   Which: means none were found but one was expected
```

## Level 5 — reading a trace in thirty seconds

**Planted bug:** in `fake_artist_repository.dart`, Aurora Vale's (id 1) `geo` became `{'lat': 43.2389, 'lng': '76.8897'}`. The `lat` was a number instead of the string the contract promises.

The full trace:

```
type 'double' is not a subtype of type 'String' in type cast          <- 1. the message
#0      new Geo.fromJson (package:backstage/features/artists/artist.dart:98:35)   <- 2. my first frame
#1      new Address.fromJson (package:backstage/features/artists/artist.dart:78:14)
#2      new Artist.fromJson (package:backstage/features/artists/artist.dart:40:24)
#3      FakeArtistRepository.getAll (package:backstage/features/artists/fake_artist_repository.dart:65:57)
<asynchronous suspension>
#4      ArtistsModel.load (package:backstage/features/artists/artists_model.dart:39:22)   <- 3. the path ends here
<asynchronous suspension>
...
```

1. **The message.** A `double` arrived where the code does `as String`. It is a cast that failed, not a parse.
2. **My first frame.** `#0 Geo.fromJson`, `artist.dart` line **98**, column **35**: `json['lat'] as String` inside `double.parse(...)`. Every frame above it would have been framework or SDK code; here my own code is `#0`.
3. **The path.** `Geo.fromJson` ← `Address.fromJson` ← `Artist.fromJson` ← `FakeArtistRepository.getAll`, then `<asynchronous suspension>` (the `await` in `load()`) ← `ArtistsModel.load` line 39 (`await _repo.getAll()`). `load()` only catches `ApiException`, so a `TypeError` went straight through and the screen stayed on the spinner.
4. **The data that went in.** The field was `address.geo.lat`, for user id 1 (Aurora Vale), with the value `43.2389` (a JSON number, not `"43.2389"`).

> `#0` is the right place to throw: `Geo.fromJson` is the exact line where the data stops matching the contract, so it should fail loudly there. It is the wrong place to fix, because `Geo` cannot know whether the server is wrong or just changed. The repository is the edge where JSON becomes Dart, so it turns the `TypeError` into a `BadResponseException` and the screen shows the error view instead of a crash.

**Red, then green:**

- `artist_test.dart`, *the planted bug*: `expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()))` with `'lat': -37.3159`. This reproduces the crash, and it stays: the model level still throws.
- `artist_repository_test.dart`, *a number for lat is BadResponseException, not a crash*. I wrote it first, and it was red:

  ```
  Expected: throws <Instance of 'BadResponseException'>
    Actual: <Instance of 'Future<ArtistsResult>'>
     Which: threw _TypeError:<type 'double' is not a subtype of type 'String' in type cast>
  ```

  Then `HttpArtistRepository._parse` started catching `TypeError`, logging it with `log()`, and throwing `BadResponseException`. Now it is green. 10 tests.
