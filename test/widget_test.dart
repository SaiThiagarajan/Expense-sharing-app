import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expense_sharing_app/app/app.dart';

Future<void> _loginAndReachDashboard(WidgetTester tester) async {
  await tester.pumpWidget(const ExpenseSharingApp());
  await tester.pumpAndSettle();

  await tester.tap(find.text('Already have an account? Log in'));
  await tester.pumpAndSettle();

  await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
  await tester.pumpAndSettle(const Duration(seconds: 2));

  // Let the "Login successful" snackbar (2s duration) fully dismiss so it
  // can't intercept taps on the dashboard right underneath it.
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Onboarding -> Login -> Dashboard -> tabs all render', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _loginAndReachDashboard(tester);

    // Dashboard shows a time-of-day greeting for the current member.
    expect(find.textContaining('Sai'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Balances'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Search expenses'), findsOneWidget);

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    expect(find.text('Green House'), findsOneWidget);

    await tester.tap(find.text('Balances'));
    await tester.pumpAndSettle();
    expect(find.text('Balances'), findsWidgets);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Activity'), findsWidgets);
  });

  testWidgets('Add Expense -> Split -> success flow updates the dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _loginAndReachDashboard(tester);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Expense'));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Movie night',
    );
    await tester.enterText(find.byKey(const Key('amountField')), '400');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Split ₹400'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirm Split'));
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // The success screen auto-returns to the dashboard, where the new
    // expense now shows up in Recent Expenses.
    expect(find.textContaining('Sai'), findsWidgets);
    expect(find.text('Movie night'), findsOneWidget);
  });

  for (final entry in {
    'tablet': const Size(820, 1180),
    'desktop': const Size(1440, 900),
  }.entries) {
    testWidgets('Dashboard renders without overflow on ${entry.key}', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _loginAndReachDashboard(tester);

      expect(find.textContaining('Sai'), findsWidgets);
      expect(find.text('Green House'), findsWidgets);
    });
  }
}
