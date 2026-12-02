import 'package:flutter_test/flutter_test.dart';
import 'package:warmup2_setlist/main.dart';

void main() {
  test(
    'a failing repository gives Failed, a working one gives Loaded',
    () async {
      final repo = FakeSetlistRepository(fail: true);
      final model = SetlistModel(repo);

      await model.load();
      expect(model.state, isA<Failed>());

      repo.fail = false;
      await model.load();
      expect((model.state as Loaded).songs, hasLength(4));
    },
  );
}
