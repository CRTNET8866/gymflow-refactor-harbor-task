import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/state/app_state.dart';
import 'package:gymflow/src/ui/home_screen.dart';

void main() {
  testWidgets('History tab filters by exact tag via chips', (tester) async {
    final state = AppState(repository: CheckInRepository());
    await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    // All seed records are visible initially.
    expect(find.text('Yoga Flow'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'strength'));
    await tester.pumpAndSettle();
    expect(find.text('HIIT'), findsOneWidget);
    expect(find.text('Boxing'), findsOneWidget);
    expect(find.text('Yoga Flow'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'all'));
    await tester.pumpAndSettle();
    expect(find.text('Yoga Flow'), findsOneWidget);
  });

  testWidgets('Undo button removes the last logged check-in and disables', (tester) async {
    final state = AppState(repository: CheckInRepository(initial: const []));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));

    // Nothing to undo: button disabled.
    final undoBefore = tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Undo'));
    expect(undoBefore.onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Pilates');
    await tester.tap(find.text('Log check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Total check-ins: 1'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Total check-ins: 0'), findsOneWidget);
    expect(state.canUndo, isFalse);
  });

  testWidgets('Logging and undo work with a non-empty seeded store', (tester) async {
    final state = AppState(repository: CheckInRepository(initial: [
      CheckIn(id: 'x', className: 'Yoga', date: DateTime(2026, 12, 1), tag: 'mobility'),
    ]));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));
    expect(find.text('Total check-ins: 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Boxing');
    await tester.tap(find.text('Log check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Total check-ins: 2'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Total check-ins: 1'), findsOneWidget);
    expect(state.checkIns.single.id, 'x');
  });
}
