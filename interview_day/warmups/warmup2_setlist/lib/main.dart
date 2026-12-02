import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Warm-up 2: a list from a fake repository that fails on demand.
/// Four branches in one switch: loading, error + Retry, empty, data.

abstract interface class SetlistRepository {
  Future<List<String>> tonight();
}

class FakeSetlistRepository implements SetlistRepository {
  FakeSetlistRepository({this.fail = false, this.empty = false});

  bool fail;
  bool empty;

  @override
  Future<List<String>> tonight() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (fail) throw Exception('The sound desk is offline');
    if (empty) return const [];
    return const ['Intro (Live)', 'Northern Lights', 'Steppe Bass', 'Encore'];
  }
}

sealed class SetlistState {
  const SetlistState();
}

class Loading extends SetlistState {
  const Loading();
}

class Failed extends SetlistState {
  const Failed(this.message);
  final String message;
}

class Loaded extends SetlistState {
  const Loaded(this.songs);
  final List<String> songs;
}

/// Takes the repository through its constructor. No BuildContext, no
/// `mounted`: if the screen is gone, notifyListeners just has no listeners.
class SetlistModel extends ChangeNotifier {
  SetlistModel(this._repo);

  final SetlistRepository _repo;
  SetlistState state = const Loading();

  Future<void> load() async {
    state = const Loading();
    notifyListeners();
    try {
      state = Loaded(await _repo.tonight());
    } on Exception catch (e) {
      state = Failed('$e');
    }
    notifyListeners();
  }
}

void main() {
  // Flip fail: true / empty: true to see the other branches.
  final repo = FakeSetlistRepository();
  runApp(
    ChangeNotifierProvider(
      create: (_) => SetlistModel(repo)..load(),
      child: const MaterialApp(home: SetlistScreen()),
    ),
  );
}

class SetlistScreen extends StatelessWidget {
  const SetlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<SetlistModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Tonight’s setlist')),
      body: switch (model.state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              const SizedBox(height: 12),
              FilledButton(onPressed: model.load, child: const Text('Retry')),
            ],
          ),
        ),
        Loaded(:final songs) when songs.isEmpty => const Center(
          child: Text('No songs yet. The band is still tuning.'),
        ),
        Loaded(:final songs) => ListView.builder(
          itemCount: songs.length,
          itemBuilder: (_, i) =>
              ListTile(leading: Text('${i + 1}'), title: Text(songs[i])),
        ),
      },
    );
  }
}
