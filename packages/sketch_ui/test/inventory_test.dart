// The inventory answers every row the looks share: a live Sketch part
// that builds and lays out on a phone, or the reason it is absent, which the
// gallery reads out.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

import 'support/host.dart';

void main() {
  final inventory = SketchInventory.registry;

  test('the inventory answers every row, the floating button absent', () {
    inventory.verify();
    expect(inventory.entries, hasLength(RawInventoryRow.all.length));
    expect(inventory.absentCount, 1);
    expect(inventory.entryFor('FloatingActionButton')!.isPresent, isFalse);
  });

  for (final row in RawInventoryRow.all) {
    final entry = inventory.entryFor(row.id)!;
    if (!entry.isPresent) continue;
    testWidgets('${row.id}: the specimen builds on a phone', (tester) async {
      await pumpSketch(tester, Builder(builder: entry.builder!), settle: false);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the gallery reads why a row is absent', (tester) async {
    await pumpSketch(
      tester,
      SizedBox(height: 700, child: RawInventoryGallery(inventory: inventory)),
      settle: false,
    );
    expect(find.textContaining('Deliberately absent: '), findsOneWidget);
  });
}
