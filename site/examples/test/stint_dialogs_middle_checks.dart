// On a computer what opens over the page stands in the middle of the window,
// however high the window is, and all of a form is in sight. Liquid Glass's
// sheets stood low in a high window, and Brutalism's at its foot as on a phone,
// with the form's buttons out of sight.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

/// Where the original has them elsewhere: Ant Design's stand 100 under the top,
/// Fluent's at the window's side, Mac OS 9's with a fifth of the room over them.
const elsewhere = {'ant', 'fluent2', 'mac_os_9'};

/// All the words of what is open over the page, or null.
Rect? _wordsOver(WidgetTester tester) {
  final home = ModalRoute.of(tester.element(find.byType(StintPane).first));
  Rect? all;
  for (final e in find.byType(RichText).evaluate()) {
    final route = ModalRoute.of(e), box = e.renderObject;
    if (route == null || route == home) continue;
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) continue;
    final at = box.localToGlobal(Offset.zero) & box.size;
    all = all?.expandToInclude(at) ?? at;
  }
  return all;
}

void main() {
  for (final look in looks) {
    if (elsewhere.contains(look)) continue;
    testWidgets('$look: a form stands in the middle of the window', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final size in const [Size(1024, 1300), Size(1440, 900)]) {
        tester.view.physicalSize = size;
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch(place: Place.time)),
        );
        await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
        Future<void> rest() async {
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
        }

        await rest();
        expect(_wordsOver(tester), isNull);
        tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!
            .addTime()
            .ignore();
        await rest();
        final at = _wordsOver(tester), where = '${size.width.round()} wide';
        expect(at, isNotNull, reason: where);
        // The words aren't as far from the panel's edges above as below.
        expect(at!.center.dx, closeTo(size.width / 2, 16), reason: where);
        expect(at.center.dy, closeTo(size.height / 2, 24), reason: where);
        expect(at.top, greaterThan(0), reason: where);
        expect(at.bottom, lessThan(size.height), reason: where);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.takeException(), isNull);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
