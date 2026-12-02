import 'package:backstage/features/artists/artists_screen.dart';
import 'package:backstage/features/auth/auth_model.dart';
import 'package:backstage/features/auth/login_screen.dart';
import 'package:backstage/features/settings/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BackstageApp extends StatelessWidget {
  const BackstageApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.dark);
    final auth = context.watch<AuthModel>();
    return MaterialApp(
      title: 'Backstage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: !auth.ready
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : auth.isSignedIn
          ? const ArtistsScreen()
          : const LoginScreen(),
    );
  }
}
