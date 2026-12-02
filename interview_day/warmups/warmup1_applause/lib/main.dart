import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Warm-up 1: the counter app → a ChangeNotifier shared by two screens.
/// The stage and the crowd see the same applause count; both can change it.
class ApplauseMeter extends ChangeNotifier {
  int claps = 0;

  void clap() {
    claps++;
    notifyListeners();
  }

  void hush() {
    if (claps == 0) return;
    claps--;
    notifyListeners();
  }
}

void main() {
  runApp(
    // Above MaterialApp, so every route (both screens) can find it.
    ChangeNotifierProvider(
      create: (_) => ApplauseMeter(),
      child: const ApplauseApp(),
    ),
  );
}

class ApplauseApp extends StatelessWidget {
  const ApplauseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Applause',
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const StageScreen(),
    );
  }
}

class StageScreen extends StatelessWidget {
  const StageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch in build: this screen rebuilds when the count changes.
    final claps = context.watch<ApplauseMeter>().claps;
    return Scaffold(
      appBar: AppBar(title: const Text('On stage')),
      body: Center(
        child: Text(
          '$claps claps',
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Bow',
        // read in a callback: no rebuild subscription, just the call.
        onPressed: () => context.read<ApplauseMeter>().hush(),
        child: const Icon(Icons.volume_down),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const CrowdScreen())),
          child: const Text('Go to the crowd'),
        ),
      ),
    );
  }
}

class CrowdScreen extends StatelessWidget {
  const CrowdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final claps = context.watch<ApplauseMeter>().claps;
    return Scaffold(
      appBar: AppBar(title: const Text('In the crowd')),
      body: Center(
        child: Text(
          '$claps claps',
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Clap',
        onPressed: () => context.read<ApplauseMeter>().clap(),
        child: const Icon(Icons.back_hand),
      ),
    );
  }
}
