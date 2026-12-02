import 'package:backstage/app.dart';
import 'package:backstage/core/api/api_client.dart';
import 'package:backstage/features/artists/artist_repository.dart';
import 'package:backstage/features/artists/artists_cache.dart';
import 'package:backstage/features/artists/artists_model.dart';
import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  final api = ApiClient.live();
  final ArtistRepository repo = HttpArtistRepository(
    api,
    cache: ArtistsCache(),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel()..restore()),
        ChangeNotifierProvider(create: (_) => SettingsModel()..load()),
        ChangeNotifierProvider(create: (_) => ArtistsModel(repo)..load()),
      ],
      child: const BackstageApp(),
    ),
  );
}
