import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reading_list/main.dart';

const longTitle =
    'A Very Long Title About Forms, Focus, the Keyboard '
    'and Everything That Overflows';

Future<void> pumpApp(WidgetTester tester, {Size size = const Size(400, 800)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(const MyApp());
}

void main() {
  // The seed's books are shared objects, so the tests that tick a book run
  // last.

  testWidgets('List, filter and the long title without overflow', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Reading list (5)'), findsOneWidget);
    expect(find.text(longTitle), findsOneWidget);
    expect(find.text('1220'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Unread'));
    await tester.pump();
    expect(find.text('Reading list (4)'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Read'));
    await tester.pump();
    expect(find.text('Reading list (1)'), findsOneWidget);
  });

  testWidgets('Landscape does not overflow either', (tester) async {
    await pumpApp(tester, size: const Size(800, 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Detail: back changes nothing; Delete asks, then deletes', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('The Navigator Is a Stack'));
    await tester.pumpAndSettle();
    expect(find.text('2020'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Reading list (5)'), findsOneWidget);

    await tester.tap(find.text('The Navigator Is a Stack'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text("Delete 'The Navigator Is a Stack'?"), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as read'), findsOneWidget); // still on the detail

    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Reading list (4)'), findsOneWidget);
    expect(find.text('The Navigator Is a Stack'), findsNothing);
  });

  testWidgets('Add form: three errors, then a book without a year', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Add a book'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('At least 2 characters'), findsOneWidget);
    expect(find.text('Who wrote it?'), findsOneWidget);
    expect(find.text('A whole number above 0'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Dart');
    await tester.enterText(find.widgetWithText(TextFormField, 'Author'), 'Me');
    await tester.enterText(find.widgetWithText(TextFormField, 'Pages'), 'abc');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Add a book'), findsOneWidget); // no pop

    await tester.enterText(find.widgetWithText(TextFormField, 'Pages'), '100');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Reading list (6)'), findsOneWidget);
    expect(find.text('1320'), findsOneWidget);

    await tester.tap(find.text('Dart'));
    await tester.pumpAndSettle();
    expect(find.text('Year unknown'), findsOneWidget);
  });

  testWidgets('Back from the form adds nothing', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Add a book'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Reading list (5)'), findsOneWidget);
  });

  testWidgets('Ticking under Unread removes the book from the filter', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Unread'));
    await tester.pump();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('Reading list (3)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pump();
    expect(find.text('Reading list (5)'), findsOneWidget);
  });
}
