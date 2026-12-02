import 'package:backstage/app.dart';
import 'package:backstage/core/api/api_client.dart';
import 'package:backstage/core/storage/secure_store.dart';
import 'package:backstage/features/artists/artist_repository.dart';
import 'package:backstage/features/artists/artists_cache.dart';
import 'package:backstage/features/artists/artists_model.dart';
// import 'package:backstage/features/artists/fake_artist_repository.dart';
import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The composition root: the only place that chooses concrete classes.
/// Everything below receives its dependencies through a constructor.
void main() {
  final api = ApiClient.live();
  final ArtistRepository repo = HttpArtistRepository(
    api,
    cache: ArtistsCache(),
  );
  // final ArtistRepository repo = FakeArtistRepository(); // demo mode, no network

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthModel(SecureStore())..restore(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(SharedPreferencesAsync())..load(),
        ),
        ChangeNotifierProvider(create: (_) => ArtistsModel(repo)..load()),
      ],
      child: const BackstageApp(),
    ),
  );
}
