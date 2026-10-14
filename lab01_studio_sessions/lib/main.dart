import 'package:flutter/material.dart';

import 'models/session.dart';
import 'routes.dart';
import 'screens/detail_screen.dart';
import 'screens/form_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/shell.dart';

/// The one colour in lib/: everything else is a role derived from it.
const _seed = Colors.blue;

void main() => runApp(const MyApp());

/// Stateful only for the theme mode, which has to live above MaterialApp.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) => setState(() => _themeMode = mode);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Studio Sessions',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: _seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _themeMode,
      initialRoute: Routes.home,
      routes: {
        Routes.home: (_) => ShellScreen(
          themeMode: _themeMode,
          onThemeModeChanged: _setThemeMode,
        ),
      },
      onGenerateRoute: (settings) =>
          switch ((settings.name, settings.arguments)) {
            (Routes.detail, final DetailArgs args) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => DetailScreen(args: args),
            ),
            (Routes.form, final FormArgs args) => MaterialPageRoute<Session>(
              settings: settings,
              builder: (_) => SessionFormScreen(session: args.session),
            ),
            _ => null,
          },
      onUnknownRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const NotFoundScreen(),
      ),
    );
  }
}
