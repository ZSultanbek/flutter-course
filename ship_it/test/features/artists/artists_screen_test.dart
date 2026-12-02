import 'package:backstage/features/artists/artists_model.dart';
import 'package:backstage/features/artists/artists_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_artist_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    // A delay, so that after Retry there is a frame in which it is loading.
    const delay = Duration(milliseconds: 100);
    final model = ArtistsModel(FakeArtistRepository(fail: true, delay: delay));
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const ArtistsScreen(),
        ),
      ),
    );
    model.load();
    await tester.pump(delay); // fake time passes, the load fails

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(delay); // let the retry finish: no timer left pending
  });
}
