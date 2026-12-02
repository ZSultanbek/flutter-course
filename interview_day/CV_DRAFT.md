# CV — draft of the parts that come from the code

Make a one-page PDF. Add your name, city, email, GitHub, LinkedIn and education with the year yourself.

## Project paragraph

**Backstage — Flutter.** A multi-screen client for a REST API, with:

- provider state management
- an offline file cache
- secure token storage
- 10 unit/widget tests
- a signed, obfuscated release APK

github.com/ZSultanbek/flutter-course/tree/main/ship_it

**Studio Sessions — Flutter (Lab 1).** A production-session planner with:

- named routes with typed arguments
- forms with validation
- a responsive list/grid
- light/dark themes

github.com/ZSultanbek/flutter-course/tree/main/lab01_studio_sessions

## Skills

**Keep.** Each one has a file behind it:

- Flutter, Dart (sealed classes, records, pattern matching: `error_view.dart`)
- provider / ChangeNotifier (`artists_model.dart`, `main.dart`)
- REST with `http` and JSON models (`core/api/api_client.dart`, `artist.dart`)
- shared_preferences, flutter_secure_storage, file cache (`settings_model.dart`, `secure_store.dart`, `artists_cache.dart`)
- unit and widget tests, MockClient, fakes (`test/`)
- git (one move per commit: `where_things_go` history)
- signed Android release: keystore, obfuscation, `--dart-define` environments (`ship_it/`)

**Learning.** Followed but not defended for five minutes:

- iOS release / TestFlight
- integration tests
- CI
