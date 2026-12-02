import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/artist_repository.dart';
import 'package:backstage/features/artists/festival_stage.dart';
import 'package:flutter/foundation.dart';

/// The lineup screen's state: loading / error / items, plus the search and
/// the stage filter.
class ArtistsModel extends ChangeNotifier {
  ArtistsModel(this._repo);

  final ArtistRepository _repo;

  List<Artist> items = const [];
  bool loading = false;
  ApiException? error;
  bool fromCache = false;

  String query = '';
  FestivalStage? stage;

  List<Artist> get visible {
    final q = query.trim().toLowerCase();
    return [
      for (final a in items)
        if ((stage == null || a.stage == stage) &&
            (q.isEmpty ||
                a.name.toLowerCase().contains(q) ||
                a.address.city.toLowerCase().contains(q)))
          a,
    ];
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  void filter(FestivalStage? value) {
    stage = value;
    notifyListeners();
  }

  /// Books a new act: POST /users, then shows it at the end of the lineup.
  Future<void> book(Artist draft) async {
    final created = await _repo.create(draft);
    items = [...items, created];
    notifyListeners();
  }
}
