import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// A menu bar's trailing key stands as far in from the bar's end as its
// mark stands from its start: it stood 4 from the end against 10.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('trailing mirrors the leading inset (${direction.name})', (
      t,
    ) async {
      const lead = Key('lead'), trail = Key('trail');
      await t.pumpWidget(
        RetroDesktopApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: const Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 400,
                child: RetroDesktopMenuBar(
                  leading: SizedBox(key: lead, width: 16, height: 16),
                  menus: [RawMenuEntry(label: 'File', children: [])],
                  trailing: SizedBox(key: trail, width: 24, height: 24),
                ),
              ),
            ),
          ),
        ),
      );
      final bar = t.getRect(find.byType(RetroDesktopMenuBar));
      final start = t.getRect(find.byKey(lead));
      final end = t.getRect(find.byKey(trail));
      final ltr = direction == TextDirection.ltr;
      final leadInset = ltr ? start.left - bar.left : bar.right - start.right;
      final trailInset = ltr ? bar.right - end.right : end.left - bar.left;
      expect(trailInset, leadInset);
    });
  }
}
