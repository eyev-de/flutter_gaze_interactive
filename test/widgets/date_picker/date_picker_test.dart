//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaze_interactive/api.dart';
import 'package:gaze_interactive/src/widgets/date_picker/extensions.dart';

Future<void> _pump(WidgetTester tester, GazeDatePicker picker) async {
  await tester.binding.setSurfaceSize(const Size(1400, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gazeInteractiveProvider.overrideWithValue(GazeInteractiveState(settingsStore: GazeInMemorySettingsStore()))],
      child: MaterialApp(home: Scaffold(body: picker)),
    ),
  );
  await tester.pump();
}

GazeDatePicker _picker({required DateTime initial, required DateTime first, required DateTime last, void Function(DateTime, BuildContext)? selected}) {
  return GazeDatePicker(initialDate: initial, firstDate: first, lastDate: last, route: 'test', selected: selected);
}

GazeButton _button(WidgetTester tester, Finder content) => tester.widget<GazeButton>(find.ancestor(of: content, matching: find.byType(GazeButton)).first);

GazeButton _day(WidgetTester tester, int day) => _button(tester, find.text('$day'));

GazeButton _arrow(WidgetTester tester, IconData icon) => _button(tester, find.byIcon(icon));

Future<void> _page(WidgetTester tester, IconData icon) async {
  await tester.tap(find.byIcon(icon));
  await tester.pump();
}

void main() {
  group('GazeDatePicker', () {
    testWidgets('an in-range initial date opens its month and a day can be selected', (tester) async {
      DateTime? picked;
      await _pump(
        tester,
        _picker(initial: DateTime(2024, 6, 15), first: DateTime(2024, 1, 10), last: DateTime(2024, 12, 20), selected: (value, _) => picked = value),
      );
      expect(find.text('Sat, Jun 15'), findsOneWidget);
      expect(find.text('June'), findsOneWidget);
      expect(_day(tester, 20).onTap, isNotNull);
      await tester.tap(find.text('20'));
      await tester.pump();
      expect(find.text('Thu, Jun 20'), findsOneWidget);
      await tester.tap(find.text('Select'));
      expect(picked, DateTime(2024, 6, 20));
    });

    testWidgets('an initial date on lastDate opens lastDate\'s month with its days actionable', (tester) async {
      await _pump(tester, _picker(initial: DateTime(2024, 12, 20), first: DateTime(2024, 1, 10), last: DateTime(2024, 12, 20)));
      expect(find.text('December'), findsOneWidget);
      expect(_day(tester, 19).onTap, isNotNull);
      expect(_day(tester, 21).onTap, isNull);
    });

    test('clamping limits the start date into the range on date level', () {
      final first = DateTime(2020, 3, 10);
      final last = DateTime(2024, 12, 20);
      expect(DateTime(2026, 12, 8, 14, 30).clampedTo(first, last), last);
      expect(DateTime(2012, 12, 12).clampedTo(first, last), first);
      expect(DateTime(2022, 5, 5, 9).clampedTo(first, last), DateTime(2022, 5, 5));
      // The time of day of the bounds does not matter.
      expect(DateTime(2024, 12, 20, 18).clampedTo(first, DateTime(2024, 12, 20, 8)), last);
    });

    test('month helpers compare months and keep the day inside the target month', () {
      expect(DateTime(2024, 11, 30).isBeforeMonth(DateTime(2024, 12, 1)), isTrue);
      expect(DateTime(2024, 12, 31).isBeforeMonth(DateTime(2024, 12, 1)), isFalse);
      expect(DateTime(2025, 1, 1).isAfterMonth(DateTime(2024, 12, 31)), isTrue);
      expect(DateTime(2024, 12, 1).isAfterMonth(DateTime(2024, 12, 31)), isFalse);
      expect(DateTime(2024, 1, 31).addMonths(1), DateTime(2024, 2, 29));
      expect(DateTime(2024, 3, 31).addMonths(-1), DateTime(2024, 2, 29));
      expect(DateTime(2024, 12, 15).addMonths(1), DateTime(2025, 1, 15));
    });

    test('an initial date outside the range or a reversed range asserts', () {
      final first = DateTime(2024, 1, 10);
      final last = DateTime(2024, 12, 20);
      expect(() => _picker(initial: DateTime(2026, 12, 8), first: first, last: last), throwsAssertionError);
      expect(() => _picker(initial: DateTime(2023, 12, 31), first: first, last: last), throwsAssertionError);
      expect(() => _picker(initial: DateTime(2024, 6), first: last, last: first), throwsAssertionError);
      // Boundaries are in range on date level, whatever the time of day.
      expect(() => _picker(initial: DateTime(2024, 12, 20, 23), first: first, last: last), returnsNormally);
      expect(() => _picker(initial: DateTime(2024, 1, 10), first: DateTime(2024, 1, 10, 12), last: last), returnsNormally);
    });

    testWidgets('paging cannot go past the month of lastDate', (tester) async {
      await _pump(tester, _picker(initial: DateTime(2024, 11, 20), first: DateTime(2024, 1, 10), last: DateTime(2024, 12, 20)));
      expect(_arrow(tester, Icons.arrow_forward).onTap, isNotNull);
      await _page(tester, Icons.arrow_forward);
      expect(find.text('December'), findsOneWidget);
      // The date follows into the last month but stays on or before lastDate.
      expect(find.text('Fri, Dec 20'), findsOneWidget);
      expect(_arrow(tester, Icons.arrow_forward).onTap, isNull);
      expect(_arrow(tester, Icons.arrow_forward).properties.gazeInteractive, isFalse);
      await _page(tester, Icons.arrow_forward);
      expect(find.text('December'), findsOneWidget);
      // Swiping to the next month is blocked as well.
      await tester.fling(find.byType(PageView), const Offset(-600, 0), 2000);
      await tester.pumpAndSettle();
      expect(find.text('December'), findsOneWidget);
      expect(find.text('January'), findsNothing);
      // Paging back works again.
      await _page(tester, Icons.arrow_back);
      expect(find.text('November'), findsOneWidget);
      expect(_arrow(tester, Icons.arrow_forward).onTap, isNotNull);
    });

    testWidgets('paging cannot go before the month of firstDate', (tester) async {
      await _pump(tester, _picker(initial: DateTime(2024, 2, 5), first: DateTime(2024, 1, 10), last: DateTime(2024, 12, 20)));
      await _page(tester, Icons.arrow_back);
      expect(find.text('January'), findsOneWidget);
      expect(find.text('Wed, Jan 10'), findsOneWidget);
      expect(_arrow(tester, Icons.arrow_back).onTap, isNull);
      await _page(tester, Icons.arrow_back);
      await tester.fling(find.byType(PageView), const Offset(600, 0), 2000);
      await tester.pumpAndSettle();
      expect(find.text('January'), findsOneWidget);
      expect(find.text('December'), findsNothing);
      expect(_day(tester, 9).onTap, isNull);
      expect(_day(tester, 11).onTap, isNotNull);
    });

    testWidgets('paging from the 31st keeps the next month', (tester) async {
      await _pump(tester, _picker(initial: DateTime(2024, 1, 31), first: DateTime(2020), last: DateTime(2030)));
      await _page(tester, Icons.arrow_forward);
      expect(find.text('February'), findsOneWidget);
      expect(find.text('Thu, Feb 29'), findsOneWidget);
    });

    testWidgets('picking a year keeps the date inside the range', (tester) async {
      DateTime? picked;
      await _pump(
        tester,
        _picker(initial: DateTime(2024, 6, 15), first: DateTime(2024, 3, 10), last: DateTime(2025, 3, 20), selected: (value, _) => picked = value),
      );
      // The year grid is laid out off screen next to the month view.
      _button(tester, find.text('2025')).onTap!();
      await tester.pump();
      expect(find.text('March'), findsOneWidget);
      await tester.tap(find.text('Select'));
      expect(picked, DateTime(2025, 3, 20));
      expect(_arrow(tester, Icons.arrow_forward).onTap, isNull);
    });
  });
}
