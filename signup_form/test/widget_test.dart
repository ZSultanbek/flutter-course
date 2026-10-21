import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:signup_form/main.dart';

Future<void> fillAndSignUp(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Zhan');
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Email'),
    'zhan@kbtu.kz',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    'secret123',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Confirm password'),
    'secret123',
  );
  await tester.tap(find.text('Group'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('IT-2302').last);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextFormField, 'Date of birth'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(CheckboxListTile));
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
  await tester.ensureVisible(find.text('Sign up').last);
  await tester.tap(find.widgetWithText(FilledButton, 'Sign up'));
  await tester.pumpAndSettle();
}

Future<void> pumpApp(WidgetTester tester, {Size size = const Size(400, 800)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(const MyApp());
}

void main() {
  testWidgets('Button is grey until agreed; empty form shows every error', (
    tester,
  ) async {
    await pumpApp(tester);

    final button = find.widgetWithText(FilledButton, 'Sign up');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(find.text('Name is too short'), findsOneWidget);
    expect(find.text('Email looks wrong'), findsOneWidget);
    expect(find.text('Password is too short'), findsOneWidget);
    expect(find.text('Choose a group'), findsOneWidget);
    expect(find.text('Pick your date of birth'), findsOneWidget);
  });

  testWidgets('Confirm goes red as soon as the passwords differ', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'abc',
    );
    await tester.pump();
    expect(find.text('3 of 8'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'abd',
    );
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  testWidgets('Sign up shows the summary; Start over resets everything', (
    tester,
  ) async {
    await pumpApp(tester);
    await fillAndSignUp(tester);

    expect(find.text('Account created'), findsOneWidget);
    expect(find.text('zhan@kbtu.kz'), findsOneWidget);
    expect(find.text('IT-2302'), findsOneWidget);
    expect(find.byType(GridView), findsNothing); // phone: one column

    await tester.tap(find.text('Start over'));
    await tester.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'Sign up');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(find.text('Zhan'), findsNothing);
  });

  testWidgets('Summary has two columns on a tablet', (tester) async {
    await pumpApp(tester, size: const Size(1000, 800));
    await fillAndSignUp(tester);
    expect(find.byType(GridView), findsOneWidget);
  });
}
