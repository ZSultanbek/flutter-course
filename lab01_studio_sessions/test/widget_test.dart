import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab01_studio_sessions/main.dart';

const longTitle =
    'Steppe Lights (Extended Club Mix) - vocal comping and tuning';

Future<void> pumpApp(WidgetTester tester, {Size size = const Size(360, 740)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(const MyApp());
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('List shows the long title without overflow; Past filter', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Sessions'), findsWidgets);
    expect(find.text(longTitle), findsOneWidget);
    expect(find.text('FULL'), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(find.text('Almaty Rain - topline writing'), findsNothing);
    await tapAndSettle(tester, find.widgetWithText(FilterChip, 'Past'));
    await tester.scrollUntilVisible(
      find.text('Almaty Rain - topline writing'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Almaty Rain - topline writing'), findsOneWidget);
  });

  testWidgets('Search with no match shows the empty state and clears', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No sessions match'), findsOneWidget);
    await tapAndSettle(tester, find.text('Clear search'));
    expect(find.text(longTitle), findsOneWidget);
  });

  testWidgets('Join without a name -> SnackBar -> Profile; then join', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text(longTitle));
    expect(find.text('Producers (2)'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Join'));
    expect(find.text('Add your name in Profile first'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(SnackBarAction, 'Profile'));
    expect(find.text('Add your name to join sessions'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Zhan');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('You are on 0 lists'), findsOneWidget);

    await tapAndSettle(tester, find.text('Sessions').last);
    await tapAndSettle(tester, find.text(longTitle));
    await tapAndSettle(tester, find.widgetWithText(FilledButton, 'Join'));
    expect(find.text('Join this session?'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Join'));
    expect(find.text('Producers (3)'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Leave'), findsOneWidget);

    await tapAndSettle(tester, find.text('Producers (3)'));
    expect(find.text('You'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Profile').last);
    expect(find.text('You are on 1 list'), findsOneWidget);
  });

  testWidgets('Full session: primary action is disabled', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('Midnight Drive - mixdown'));
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Full'),
    );
    expect(button.onPressed, isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('New form: validators, remote link, discard dialog', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('New session'));
    expect(find.text('New session'), findsOneWidget);

    // Clean form: back leaves without asking.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);

    await tapAndSettle(tester, find.text('New session'));
    await tapAndSettle(tester, find.text('Save'));
    expect(find.text('At least 3 characters'), findsOneWidget);
    expect(find.text('Pick a stage'), findsOneWidget);
    expect(find.text('Add a studio'), findsOneWidget);
    expect(find.text('Pick a date'), findsOneWidget);
    expect(find.text('Pick a time'), findsOneWidget);

    await tapAndSettle(tester, find.text('Remote session'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Session link'),
      'meet.example.com',
    );
    await tester.pump();
    expect(find.text('A link must contain ://'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Producer slots'),
      '900',
    );
    await tester.pump();
    expect(find.text('Between 1 and 500'), findsOneWidget);

    // Dirty form: back asks; Keep editing stays, Discard leaves.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Keep editing'));
    expect(find.text('Session link'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Discard'));
    expect(find.text(longTitle), findsOneWidget);
  });

  testWidgets('Edit: slots below the count is rejected; save returns item', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text(longTitle));
    await tapAndSettle(tester, find.byTooltip('Show menu'));
    await tapAndSettle(tester, find.text('Edit'));
    expect(find.text('Edit session'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Producer slots'),
      '1',
    );
    await tester.pump();
    expect(find.text('2 producers have already joined'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Producer slots'),
      '6',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Steppe Lights - vocals',
    );
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Steppe Lights - vocals'), findsOneWidget);
    expect(find.text('2 of 6 slots taken'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Steppe Lights - vocals'), findsOneWidget);
  });

  testWidgets('Theme chips switch the app to dark', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text('Profile').last);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Dark'));
    final context = tester.element(find.text('Theme'));
    expect(Theme.of(context).brightness, Brightness.dark);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Dark'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('Wide screen shows a grid', (tester) async {
    await pumpApp(tester, size: const Size(900, 700));
    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reset data from the drawer restores the seed', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Reset data'));
    expect(find.text('Reset data?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Reset'));
    expect(find.text(longTitle), findsOneWidget);
  });

  testWidgets('Unknown route shows Not found', (tester) async {
    await pumpApp(tester);
    final context = tester.element(find.byType(NavigationBar));
    Navigator.of(context).pushNamed('/nope');
    await tester.pumpAndSettle();
    expect(find.text('Not found'), findsWidgets);
  });
}
