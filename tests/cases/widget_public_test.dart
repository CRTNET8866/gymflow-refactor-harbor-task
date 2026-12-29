import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/state/app_state.dart';
import 'package:gymflow/src/tag_catalog.dart';
import 'package:gymflow/src/ui/home_screen.dart';

void main() {
  group('public widgets', () {
    testWidgets('TagChips renders one chip per tag and reports taps', (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TagChips(tags: const ['all', 'cardio'], selected: 'all', onSelected: tapped.add),
        ),
      ));
      expect(find.byType(ChoiceChip), findsNWidgets(2));
      final chip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'all'));
      expect(chip.selected, isTrue);
      await tester.tap(find.widgetWithText(ChoiceChip, 'cardio'));
      expect(tapped, ['cardio']);
    });

    testWidgets('CheckInTile shows class name, tag and yyyy-MM-dd date', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CheckInTile(
            checkIn: CheckIn(id: 'x', className: 'Pilates', date: DateTime(2026, 12, 5), tag: 'mobility'),
          ),
        ),
      ));
      expect(find.text('Pilates'), findsOneWidget);
      final subs = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList();
      expect(subs.any((s) => s != null && s.contains('mobility') && s.contains('2026-12-05')), isTrue);
    });

    testWidgets('CheckInTab logs a check-in and undo removes it', (tester) async {
      final state = AppState(repository: CheckInRepository(initial: const []));
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: state,
            builder: (context, _) => CheckInTab(state: state),
          ),
        ),
      ));
      await tester.enterText(find.byType(TextField), 'Boxing');
      await tester.tap(find.text('Log check-in'));
      await tester.pumpAndSettle();
      expect(state.count, 1);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Undo'));
      await tester.pumpAndSettle();
      expect(state.count, 0);
    });

    testWidgets('HistoryTab reads filterTag and visibleCheckIns from the state', (tester) async {
      final state = AppState(repository: CheckInRepository());
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: state,
            builder: (context, _) => HistoryTab(state: state),
          ),
        ),
      ));
      expect(find.text('HIIT'), findsOneWidget);
      state.setFilterTag('cardio');
      await tester.pumpAndSettle();
      expect(find.text('HIIT'), findsNothing);
      expect(find.text('Spin'), findsNWidgets(2));
    });

    testWidgets('HomeScreen keeps the two-tab shell', (tester) async {
      final state = AppState(repository: CheckInRepository());
      await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));
      expect(find.text('Total check-ins: 7'), findsOneWidget);
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ChoiceChip, 'all'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, kTags.first), findsOneWidget);
    });
  });
}
