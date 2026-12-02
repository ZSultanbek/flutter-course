import 'package:backstage/core/api/api_client.dart';
import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/artists_cache.dart';
import 'package:backstage/features/artists/artists_result.dart';
import 'package:http/http.dart' as http;

/// Artists from /users. Saves every good answer to the cache and falls back
/// to it when there is no connection.
class ArtistRepository {
  ArtistRepository() : _api = ApiClient(http.Client()), _cache = ArtistsCache();

  final ApiClient _api;
  final ArtistsCache _cache;

  Future<ArtistsResult> getAll() async {
    try {
      final json = await _api.get('/users') as List<dynamic>;
      final items = [
        for (final e in json) Artist.fromJson(e as Map<String, dynamic>),
      ];
      await _cache.write(items);
      print('artists: ${items.length} from the network');
      return ArtistsResult(items);
    } on NoConnectionException {
      final cached = await _cache.read();
      if (cached == null) rethrow;
      print('artists: offline, ${cached.length} from the cache');
      return ArtistsResult(cached, fromCache: true);
    }
  }

  Future<Artist> getById(int id) async {
    final json = await _api.get('/users/$id') as Map<String, dynamic>;
    return Artist.fromJson(json);
  }

  Future<Artist> create(Artist draft) async {
    final json =
        await _api.post('/users', draft.toJson()) as Map<String, dynamic>;
    return Artist.fromJson(json);
  }
}
