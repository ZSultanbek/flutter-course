import 'dart:developer';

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
      final json = await _api.get('/users');
      final items = _parse(
        () => [
          for (final e in json as List<dynamic>)
            Artist.fromJson(e as Map<String, dynamic>),
        ],
      );
      await cache?.write(items);
      log('${items.length} from the network', name: 'backstage.artists');
      return ArtistsResult(items);
    } on NoConnectionException {
      final cached = await cache?.read();
      if (cached == null) rethrow;
      log(
        'offline, ${cached.length} from the cache',
        name: 'backstage.artists',
      );
      return ArtistsResult(cached, fromCache: true);
    }
  }

  @override
  Future<Artist> getById(int id) async {
    final json = await _api.get('/users/$id');
    return _parse(() => Artist.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Artist> create(Artist draft) async {
    final json = await _api.post('/users', draft.toJson());
    return _parse(() => Artist.fromJson(json as Map<String, dynamic>));
  }

  /// The server broke the contract (e.g. "lat": -37.3159 instead of
  /// "-37.3159"). The TypeError is thrown deep in Geo.fromJson, but this is
  /// the edge where JSON becomes Dart, so this is where it becomes an
  /// [ApiException] the screen already knows how to show.
  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e, st) {
      log(
        'the JSON does not match the model',
        name: 'backstage.artists',
        error: e,
        stackTrace: st,
      );
      throw const BadResponseException(
        'The festival server sent a field of the wrong type',
      );
    }
  }
}
