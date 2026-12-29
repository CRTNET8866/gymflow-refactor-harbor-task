import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/state/app_state.dart';
import 'package:gymflow/src/ui/home_screen.dart';

void main() {
  testWidgets('HomeScreen lists seeded check-ins in the History tab', (tester) async {
    final state = AppState(repository: CheckInRepository());
    await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Yoga'), findsNWidgets(2));
    expect(find.text('Spin'), findsNWidgets(2));
  });

  testWidgets('Logging a new check-in updates the total', (tester) async {
    final state = AppState(repository: CheckInRepository(initial: const []));
    await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));

    expect(find.text('Total check-ins: 0'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Pilates');
    await tester.tap(find.text('Log check-in'));
    await tester.pumpAndSettle();

    expect(find.text('Total check-ins: 1'), findsOneWidget);
  });
}
