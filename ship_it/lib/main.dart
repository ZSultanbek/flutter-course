import 'package:backstage/app.dart';
import 'package:backstage/core/api/api_client.dart';
import 'package:backstage/core/env.dart';
import 'package:backstage/core/storage/secure_store.dart';
import 'package:backstage/features/artists/artist_repository.dart';
import 'package:backstage/features/artists/artists_cache.dart';
import 'package:backstage/features/artists/artists_model.dart';
import 'package:backstage/features/artists/fake_artist_repository.dart';
import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The composition root: the only place that chooses concrete classes.
/// Everything below receives its dependencies through a constructor.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();

  // Debug builds only: a host picked in Settings → Developer wins over the
  // one baked in with --dart-define. kDebugMode is a const, so in a release
  // build this line and the switch are compiled away.
  final devHost = kDebugMode
      ? await prefs.getString(SettingsModel.devHostKey)
      : null;

  final ArtistRepository repo = Env.useFakes
      ? FakeArtistRepository()
      : HttpArtistRepository(
          ApiClient.live(host: devHost ?? Env.host),
          cache: ArtistsCache(),
        );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthModel(SecureStore())..restore(),
        ),
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs)..load()),
        ChangeNotifierProvider(create: (_) => ArtistsModel(repo)..load()),
      ],
      child: const BackstageApp(),
    ),
  );
}
