// On a desktop's Settings, Tab finishes each column top to
// bottom before the next, and stops only where focus shows.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';

Widget _folio({
  FolioPlace place = FolioPlace.library,
  FolioScene? scene,
  Brightness b = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  String palette = 'noire',
}) => FolioApp(
  initialPlace: place,
  initialScene: scene,
  initialAppearance: b == Brightness.dark
      ? FolioAppearance.dark
      : FolioAppearance.light,
  initialDirection: direction,
  initialPalette: palette,
);

void main() {
  setUpAll(loadLacquerFonts);

  for (final direction in TextDirection.values) {
    testWidgets(
      'Settings at 1440, ${direction.name}: Tab by column, no hidden stops',
      (tester) async {
        window(tester, 1440);
        await tester.pumpWidget(
          _folio(place: FolioPlace.settings, direction: direction),
        );
        await settle(tester);
        final page = rectOf(tester, find.byType(LacquerAppBar));
        final stops = <Rect>[];
        final names = <String>[];
        for (var i = 0; i < 40; i++) {
          await tab(tester);
          final node = FocusManager.instance.primaryFocus;
          if (node == null || node.context == null) continue;
          final box = node.context!.findRenderObject();
          final shown = box is RenderBox && box.hasSize
              ? box.localToGlobal(Offset.zero) & box.size
              : Rect.zero;
          // Tab scrolls a stop below the fold into view: read each stop where
          // it stands on the page, the scroll put back.
          final scroll =
              Scrollable.maybeOf(node.context!)?.position.pixels ?? 0;
          final rect = shown.translate(0, scroll);
          // Only stops inside the page (past its top bar) count; the places
          // beside it come before or after.
          if (shown.top < page.bottom ||
              shown.left < page.left ||
              shown.right > page.right + 1) {
            if (stops.isNotEmpty) break;
            continue;
          }
          stops.add(rect);
          names.add(node.toString());
        }
        expect(stops.length, greaterThan(8), reason: 'Tab walks the page');
        // No hidden stop: each is a box of its own (no scroll view or page as
        // a whole) that a pointer could reach.
        for (final (i, r) in stops.indexed) {
          expect(
            r.width,
            inExclusiveRange(1, 700),
            reason: 'stop $i (${names[i]}) is a control, not the page',
          );
          expect(
            r.height,
            inExclusiveRange(1, 300),
            reason: 'stop $i (${names[i]}) is a control, not the page',
          );
        }
        // By column: the reading-start column first, top to bottom, then the
        // other, top to bottom.
        final mid = page.center.dx;
        bool first(Rect r) => direction == TextDirection.ltr
            ? r.center.dx < mid
            : r.center.dx > mid;
        final firstSide = stops.takeWhile(first).toList();
        final rest = stops.skip(firstSide.length).toList();
        expect(
          rest.where(first),
          isEmpty,
          reason: 'the first column is finished before the second ($names)',
        );
        for (final side in [firstSide, rest]) {
          for (var i = 1; i < side.length; i++) {
            expect(
              side[i].top,
              greaterThanOrEqualTo(side[i - 1].top - 1),
              reason:
                  'down the column, never back up '
                  '(${names[stops.indexOf(side[i - 1])]} at ${side[i - 1]}, '
                  'then ${names[stops.indexOf(side[i])]} at ${side[i]})',
            );
          }
        }
      },
    );
  }
}
