import 'package:backstage/core/api/api_client.dart';
import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/artists_cache.dart';
import 'package:backstage/features/artists/artists_result.dart';

/// The contract the lineup depends on. The model only knows this type.
abstract interface class ArtistRepository {
  Future<ArtistsResult> getAll();
  Future<Artist> getById(int id);
  Future<Artist> create(Artist draft);
}

/// Artists from jsonplaceholder /users. Saves every good answer to the cache
/// and falls back to it when there is no connection.
class HttpArtistRepository implements ArtistRepository {
  HttpArtistRepository(this._api, {this.cache});

  final ApiClient _api;

  /// Null in tests: nothing is read from or written to the disk.
  final ArtistsCache? cache;

  @override
  Future<ArtistsResult> getAll() async {
    try {
      final json = await _api.get('/users') as List<dynamic>;
      final items = [
        for (final e in json) Artist.fromJson(e as Map<String, dynamic>),
      ];
      await cache?.write(items);
      print('artists: ${items.length} from the network');
      return ArtistsResult(items);
    } on NoConnectionException {
      final cached = await cache?.read();
      if (cached == null) rethrow;
      print('artists: offline, ${cached.length} from the cache');
      return ArtistsResult(cached, fromCache: true);
    }
  }

  @override
  Future<Artist> getById(int id) async {
    final json = await _api.get('/users/$id') as Map<String, dynamic>;
    return Artist.fromJson(json);
  }

  @override
  Future<Artist> create(Artist draft) async {
    final json =
        await _api.post('/users', draft.toJson()) as Map<String, dynamic>;
    return Artist.fromJson(json);
  }
}
