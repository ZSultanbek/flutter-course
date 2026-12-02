import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artist.dart';
import 'package:backstage/features/artists/artist_repository.dart';
import 'package:backstage/features/artists/artists_result.dart';

/// Two artists built in Dart, no network. Used by the tests (through
/// test/fakes/) and by main.dart as a demo mode for the defence machine.
class FakeArtistRepository implements ArtistRepository {
  FakeArtistRepository({this.fail = false, this.delay = Duration.zero});

  /// When true every call throws [NoConnectionException].
  final bool fail;

  /// How long every call takes. Zero means no timer at all.
  final Duration delay;

  /// Kept as JSON (not as Artist objects) so the data goes through
  /// Artist.fromJson exactly like the server's answer does.
  static final List<Map<String, dynamic>> _json = [
    {
      'id': 1,
      'name': 'Aurora Vale',
      'username': 'aurora',
      'email': 'aurora@backstage.fest',
      'phone': '+7 701 000 0001',
      'website': 'auroravale.music',
      'address': {
        'street': 'Abay Ave',
        'suite': 'Studio 1',
        'city': 'Almaty',
        'zipcode': '050000',
        'geo': {'lat': '43.2389', 'lng': '76.8897'},
      },
      'company': {
        'name': 'Northern Lights Records',
        'catchPhrase': 'Synths for cold nights',
      },
    },
    {
      'id': 2,
      'name': 'DJ Kestrel',
      'username': 'kestrel',
      'email': 'kestrel@backstage.fest',
      'phone': '+7 701 000 0002',
      'website': 'kestrel.fm',
      'address': {
        'street': 'Kabanbay Batyr',
        'suite': 'Basement',
        'city': 'Astana',
        'zipcode': '010000',
        'geo': {'lat': '51.1605', 'lng': '71.4704'},
      },
      'company': {'name': 'Steppe Bass', 'catchPhrase': '140 bpm or nothing'},
    },
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<ArtistsResult> getAll() async {
    await _wait();
    return ArtistsResult([for (final j in _json) Artist.fromJson(j)]);
  }

  @override
  Future<Artist> getById(int id) async {
    await _wait();
    final json = _json.where((j) => j['id'] == id).firstOrNull;
    if (json == null) throw const NotFoundException();
    return Artist.fromJson(json);
  }

  @override
  Future<Artist> create(Artist draft) async {
    await _wait();
    return Artist.fromJson({...draft.toJson(), 'id': _json.length + 1});
  }
}
