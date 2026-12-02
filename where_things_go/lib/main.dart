import 'package:backstage/app.dart';
import 'package:backstage/features/artists/artists_model.dart';
import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel()..restore()),
        ChangeNotifierProvider(create: (_) => SettingsModel()..load()),
        ChangeNotifierProvider(create: (_) => ArtistsModel()..load()),
      ],
      child: const BackstageApp(),
    ),
  );
}
