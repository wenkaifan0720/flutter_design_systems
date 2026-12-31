import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What a list keeps about its rows is let go of with the rows and with the list.
void main() {
  testWidgets('what a list keeps about its rows goes with them', (t) async {
    final there = <Object>{}, seen = <String>{};
    void hear(ObjectEvent event) {
      final name = '${event.object.runtimeType}';
      if (!const {'_RowNote', '_OpenRow'}.contains(name)) return;
      seen.add(name);
      event is ObjectCreated
          ? there.add(event.object)
          : there.remove(event.object);
    }

    FlutterMemoryAllocations.instance.addListener(hear);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(hear));
    await ready(t);
    Widget list(List<int> rows, {bool moves = true}) => GlassApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: !moves),
        child: ListView(
          children: [
            GlassListSection(
              children: [
                for (final row in rows)
                  GlassSwipeRow(
                    key: ValueKey(row),
                    endActions: [
                      GlassSwipeAction(
                        label: 'Delete',
                        icon: const SizedBox.square(dimension: 20),
                        onPressed: () {},
                      ),
                    ],
                    child: GlassListRow(title: Text('Row $row')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    await t.pumpWidget(list([1, 2, 3, 4]));
    await t.pumpAndSettle();
    await t.drag(find.text('Row 2'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(seen, {'_RowNote', '_OpenRow'});
    final four = there.length;
    // Two go and one comes, on their way and at once.
    await t.pumpWidget(list([1, 3, 5]));
    await t.pumpAndSettle();
    expect(there, hasLength(four - 1));
    await t.pumpWidget(list([1, 5], moves: false));
    await t.pumpAndSettle();
    expect(there, hasLength(four - 2));
    await t.pumpWidget(const SizedBox());
    await t.pump();
    expect(there, isEmpty);
  });
}
