import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A popover its caller places, as a compact date picker's, and one that comes later and swings less.
void main() {
  late bool open;
  setUp(() => open = false);
  final title = find.byKey(const Key('title')),
      glass = find.ancestor(
        of: find.byKey(const Key('body')),
        matching: find.byType(Glass),
      );

  Widget page({
    GlassPopoverPlace? place,
    GlassPopoverFeel feel = const GlassPopoverFeel(),
  }) => Overlay.wrap(
    child: Padding(
      padding: const EdgeInsets.only(top: 120),
      child: Align(
        alignment: Alignment.topCenter,
        child: StatefulBuilder(
          builder: (context, set) => GlassPopover(
            open: open,
            place: place,
            feel: feel,
            onOpenChanged: (on) => set(() => open = on),
            content: (context) =>
                const SizedBox(key: Key('body'), width: 200, height: 120),
            child: GlassButton(
              key: const Key('title'),
              onPressed: () => set(() => open = !open),
              child: const Text('Dec 17, 2026'),
            ),
          ),
        ),
      ),
    ),
  );

  // Its trailing side 5 points before the middle of what it belongs to, its top 6 under that middle.
  ({Offset topLeft, Offset growsFrom}) under(
    Rect anchor,
    Size glass,
    Rect room,
  ) {
    final from = anchor.center + const Offset(-5, 6);
    return (topLeft: from - Offset(glass.width, 0), growsFrom: from);
  }

  testWidgets(
    'its caller places it, it has no tail, and it grows out of the point given',
    (t) async {
      await t.pumpWidget(stage(page(place: under)));
      final button = t.getRect(title),
          from = button.center + const Offset(-5, 6),
          rest = (from - const Offset(200, 0)) & const Size(200, 120);
      await t.tap(title);
      await t.pump();
      var grew = 0;
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
        final r = t.getRect(glass), k = r.width / 200;
        if (k < .05 || (k - 1).abs() < .01) continue;
        grew++;
        // Every corner on its way out of the point it grows from.
        expect(
          r.topLeft.dx,
          moreOrLessEquals(from.dx + (rest.left - from.dx) * k, epsilon: .5),
        );
        expect(
          r.topLeft.dy,
          moreOrLessEquals(from.dy + (rest.top - from.dy) * k, epsilon: .5),
        );
      }
      expect(grew, greaterThan(3));
      await t.pumpAndSettle();
      expect(t.getRect(glass), rest);
      expect(t.widget<Glass>(glass).tail?.value, isNull);
      // It goes back into it.
      await t.tapAt(const Offset(20, 400));
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 16));
        final r = t.getRect(glass), k = r.width / 200;
        if (k < .05 || (k - 1).abs() < .01) continue;
        expect(
          r.topLeft.dx,
          moreOrLessEquals(from.dx + (rest.left - from.dx) * k, epsilon: .5),
        );
      }
      await t.pumpAndSettle();
      expect(glass, findsNothing);
    },
  );

  testWidgets('it stays in the room there is, whatever its caller says', (
    t,
  ) async {
    await t.pumpWidget(
      stage(
        page(
          place: (anchor, glass, room) =>
              (topLeft: const Offset(-300, -300), growsFrom: anchor.center),
        ),
      ),
    );
    await t.tap(title);
    await t.pumpAndSettle();
    expect(t.getRect(glass).topLeft, const Offset(7, 7));
  });

  testWidgets('without a place it points at what it belongs to with its tail', (
    t,
  ) async {
    await t.pumpWidget(stage(page()));
    await t.tap(title);
    await t.pumpAndSettle();
    expect(t.widget<Glass>(glass).tail?.value, isNotNull);
  });

  testWidgets('it sets off as late as its feel says', (t) async {
    Future<List<double>> widths(GlassPopoverFeel feel) async {
      open = false;
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(stage(page(place: under, feel: feel)));
      await t.tap(title);
      await t.pump();
      final seen = <double>[];
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 16));
        seen.add(glass.evaluate().isEmpty ? 0 : t.getRect(glass).width);
      }
      await t.pumpAndSettle();
      return seen;
    }

    final usual = await widths(const GlassPopoverFeel()),
        late = await widths(
          const GlassPopoverFeel(delay: Duration(milliseconds: 94)),
        );
    final first = usual.indexWhere((w) => w > 1),
        later = late.indexWhere((w) => w > 1);
    expect(first, lessThanOrEqualTo(2));
    // 94 ms against 18: about 5 frames later.
    expect(later - first, inInclusiveRange(4, 6));
  });
}
