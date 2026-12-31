// Tab goes through the list at the side in one piece, from its top. In Material
// the rail's places came before New and Search over them.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

void main() {
  for (final look in looks) {
    testWidgets('$look: Tab goes down the side in one piece', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final width in const [834.0, 1440.0]) {
        tester.view.physicalSize = Size(width, 900);
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch(place: Place.tasks)),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final body = tester.getRect(
          find.byWidgetPredicate(
            (it) => it is StintPane && it.kind == StintPaneKind.body,
          ),
        );
        final stops = <Rect>[];
        final seen = <FocusNode>{};
        for (var i = 0; i < 60; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump(const Duration(milliseconds: 100));
          final at = FocusManager.instance.primaryFocus!;
          if (!seen.add(at)) break;
          stops.add(at.rect);
        }
        // A bar across the window's top or foot is a piece of its own.
        bool beside(Rect stop) => stop.center.dx < body.left;
        stops.removeWhere(
          (stop) => stop.center.dy < body.top || stop.center.dy > body.bottom,
        );
        // A page that opened has the focus, so Tab begins on it. The round is
        // read from where it comes to the side.
        final start = [
          for (var i = 0; i < stops.length; i++)
            if (beside(stops[i]) && !beside(stops[(i - 1) % stops.length])) i,
        ];
        final where = '${width.round()} wide: $stops';
        expect(start.length, lessThan(2), reason: where);
        if (start.isEmpty) continue;
        final round = [
          ...stops.skip(start.single),
          ...stops.take(start.single),
        ];
        // Those of one line may stand a little higher or lower.
        final side = round.takeWhile(beside).toList();
        for (var i = 1; i < side.length; i++) {
          expect(
            side[i].center.dy,
            greaterThan(side[i - 1].center.dy - 24),
            reason: where,
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
