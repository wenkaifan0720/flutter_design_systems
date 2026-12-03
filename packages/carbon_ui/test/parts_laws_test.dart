// The laws over every part: each live specimen of the inventory, on a phone.
// Each keeps Carbon's own sizes (no forced 40 px floor: an app raises its
// targets with a RawTapTargetScope). Each builds right to left and at twice
// the text with nothing overflowing. And every frame the pencil draws is symmetric about
// its upright middle, its two top corners alike and its two bottom ones
// alike, under Carbon's square scale and under a scale an app opens.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart';

import 'support/host.dart';

const _opened = RawShapeScheme(
  corners: RawCornerScale(
    extraSmall: 4,
    small: 6,
    medium: 8,
    large: 12,
    extraLarge: 16,
  ),
  stroke: 1.5,
  depth: 0,
);

/// The frames whose corners differ across the upright middle.
List<String> _lopsided(WidgetTester tester, TextDirection direction) => [
  for (final frame in tester.widgetList<CarbonFrame>(find.byType(CarbonFrame)))
    if (frame.ink.radii.resolve(direction) case final r
        when r.topLeft != r.topRight || r.bottomLeft != r.bottomRight)
      '${frame.ink.radii}',
];

void main() {
  final inventory = CarbonInventory.registry;
  final present = [
    for (final row in RawInventoryRow.all)
      if (inventory.entryFor(row.id)! case final entry when entry.isPresent)
        (row.id, entry.builder!),
  ];

  // Every frame is symmetric and nothing throws.
  group('each part keeps its laws', () {
    const settings = ['carbon'];
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        final semantics = tester.ensureSemantics();
        for (final name in settings) {
          await pumpCarbon(
            tester,
            Builder(builder: builder),
            theme: CarbonThemeData.light(),
            settle: false,
          );
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull, reason: '$id, $name');
          expect(
            _lopsided(tester, TextDirection.ltr),
            isEmpty,
            reason: '$id, $name',
          );
        }
        semantics.dispose();
      });
    }
  });

  group('right to left, each part builds', () {
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        await pumpCarbon(
          tester,
          Builder(builder: builder),
          direction: TextDirection.rtl,
          settle: false,
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('at twice the text, nothing overflows', () {
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpCarbon(tester, Builder(builder: builder), settle: false);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('every drawn frame is symmetric about its upright middle', () {
    for (final (id, builder) in present) {
      testWidgets(id, (tester) async {
        for (final shapes in [null, _opened]) {
          for (final direction in TextDirection.values) {
            await pumpCarbon(
              tester,
              Builder(builder: builder),
              direction: direction,
              theme: shapes == null
                  ? null
                  : CarbonThemeData.light().copyWith(shapes: shapes),
              settle: false,
            );
            await tester.pump(const Duration(seconds: 1));
            expect(
              _lopsided(tester, direction),
              isEmpty,
              reason:
                  '$id, ${direction.name}, ${shapes == null ? 'square' : 'opened'}',
            );
          }
        }
      });
    }
  });
}
