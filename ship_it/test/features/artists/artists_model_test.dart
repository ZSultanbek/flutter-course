import 'package:backstage/core/api/api_exception.dart';
import 'package:backstage/features/artists/artists_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_artist_repository.dart';

void main() {
  group('ArtistsModel.load', () {
    test('items come from the repository', () async {
      final model = ArtistsModel(FakeArtistRepository());

      await model.load();

      expect(model.items, hasLength(2));
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('NoConnection sets error', () async {
      final model = ArtistsModel(FakeArtistRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });
  });
}
