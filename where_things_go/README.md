# Backstage — Practice 13: Where Things Go

The festival lineup app. Artists come from `jsonplaceholder.typicode.com/users`:

| JSON field | In the app |
|---|---|
| the person | the artist |
| `company` | the record label |
| `address` | the hometown |
| `geo` | the home studio |

The app has a file cache for offline use, login with secure storage, and a dark-mode setting.
Nothing new appears on screen in this practice.
Every file got a place, every model a seam to test through, and every rule a test.

## Where things go

```
lib/
  main.dart                       composition root: the only place that picks concrete classes
  app.dart                        BackstageApp: MaterialApp, theme, login gate
  core/
    api/api_client.dart           http.Client, host, _send, _check, _decode
    api/api_exception.dart        sealed ApiException hierarchy
    storage/secure_store.dart     flutter_secure_storage wrapper
    format/initials.dart
  features/
    artists/
      artist.dart                 Artist, Address, Geo + fromJson / toJson
      festival_stage.dart         FestivalStage enum
      artist_repository.dart      interface + HttpArtistRepository
      fake_artist_repository.dart two artists, fail / delay (tests + demo mode)
      artists_cache.dart          last lineup as a JSON file
      artists_result.dart
      artists_model.dart          ChangeNotifier: loading / error / items / search / stage
      artists_screen.dart
      artist_detail_screen.dart
      widgets/                    artist_tile, artist_list, lineup_header, lineup_filters,
                                  empty_lineup_view, error_view, offline_banner
    auth/     auth_model.dart  login_screen.dart  login_validators.dart
    settings/ settings_model.dart  settings_screen.dart
    profile/  profile_screen.dart
test/
  features/artists/artist_test.dart             fromJson: user 1, string id, planted lat
  features/artists/artists_model_test.dart      items, NoConnection sets error
  features/artists/artist_repository_test.dart  MockClient: 404, 500, SocketException, bad lat
  features/artists/artists_screen_test.dart     offline view + Retry
  fakes/fake_artist_repository.dart
tool/check_layers.sh
```

**Dependencies point down:** screens watch models, models use repositories, repositories touch the world.
`tool/check_layers.sh` proves it, the fake proves the model does not care which repository it got, and the tests prove the rules.

## Run it

```
flutter pub get
flutter run
flutter test
./tool/check_layers.sh
```

Demo mode (no network): in `lib/main.dart`, swap the `HttpArtistRepository` line for the commented `FakeArtistRepository()` line and its import.

See `NOTES.md` for the arrange-step sentence, widget vs. method, and the annotated trace.

## Quality checklist

```
$ flutter analyze
Analyzing where_things_go...                                    
No issues found! (ran in 1.5s)

$ dart format .
Formatted 33 files (0 changed) in 0.03 seconds.

$ flutter test
00:00 +10: All tests passed!

$ ./tool/check_layers.sh
(nothing printed, exit 0)
```
