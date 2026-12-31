// A list gives way past its ends, under a finger and as it springs back. The page may
// be laid out anew meanwhile, as when an agent has done one more picture: that moves
// nothing, and the list comes to rest at its end.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../study/stint_core/test/support/shares.dart';
import 'looks.dart';

/// The list the page scrolls in.
ScrollPosition _list(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(PageTurn),
        matching: find.byType(Scrollable),
      ),
    )
    .map((list) => list.position)
    .firstWhere(
      (at) =>
          at.axisDirection == AxisDirection.down &&
          at.hasContentDimensions &&
          at.maxScrollExtent > 100,
    );

/// Asks for a new layout of what [list] scrolls.
void _layOut(ScrollPosition list) {
  void find(RenderObject object) => object is RenderAbstractViewport
      ? object.markNeedsLayout()
      : object.visitChildren(find);
  find(list.context.notificationContext!.findRenderObject()!);
}

/// The controller of the route that [list] is on. A look's screen goes by it as
/// somebody taps an iPhone's status bar.
ScrollController _ofRoute(ScrollPosition list) {
  late ScrollController route;
  list.context.notificationContext!.visitAncestorElements((at) {
    if (at.widget case PrimaryScrollController(:final controller?)) {
      route = controller;
    }
    return at.widget is! Navigator;
  });
  return route;
}

Future<void> _run(WidgetTester tester, int milliseconds) async {
  for (var at = 0; at < milliseconds; at += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _open(WidgetTester tester, String look, Place place) async {
  tester.view
    ..physicalSize = const Size(402, 874)
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 59, bottom: 34);
  addTearDown(tester.view.reset);
  final app = await tester.runAsync(
    () => studies.openStudy(look, StintLaunch(place: place)),
  );
  await tester.pumpWidget(app!);
  await _run(tester, 1600);
}

void main() {
  for (final look in looks) {
    for (final (i, place) in [Place.today, Place.tasks].indexed) {
      testWidgets(
        '$look, ${place.name}: a list past its end stays with the finger, and '
        'springs back to the end',
        (tester) async {
          await _open(tester, look, place);
          final list = _list(tester);
          for (final top in [true, false]) {
            double end() => top ? 0 : list.maxScrollExtent;
            double past() => (list.pixels - end()) * (top ? -1 : 1);
            final where = top ? 'at its head' : 'at its foot';

            list.jumpTo(end());
            await _run(tester, 100);
            final finger = await tester.startGesture(
              Offset(201, top ? 330 : 640),
            );
            for (var i = 1; i <= 14; i++) {
              await finger.moveBy(
                Offset(0, top ? 22 : -22),
                timeStamp: Duration(milliseconds: 16 * i),
              );
              await tester.pump(const Duration(milliseconds: 16));
            }
            final held = list.pixels;
            _layOut(list);
            await tester.pump();
            expect(list.pixels, held, reason: 'held, $where');

            await finger.up(timeStamp: const Duration(milliseconds: 230));
            await _run(tester, 96);
            final before = past();
            _layOut(list);
            await tester.pump(const Duration(milliseconds: 16));
            if (before > 40) {
              expect(past(), greaterThan(before / 2), reason: 'let go, $where');
            }
            await _run(tester, 2500);
            // Pixel Art's lists rest on whole pixels of its own, up to 1 beside.
            expect(past(), closeTo(0, 1), reason: 'at rest, $where');
          }
          expect(tester.takeException(), isNull);
        },
        // Each of the two lists on one of the two systems, and in the next look on the
        // other.
        variant: TargetPlatformVariant({
          if (half(look, i, 0)) TargetPlatform.iOS,
          if (half(look, i, 1)) TargetPlatform.android,
        }),
      );
    }

    for (final place in [Place.today, Place.tasks]) {
      testWidgets(
        "$look, ${place.name}: its route's controller leads the page to its top",
        (tester) async {
          await _open(tester, look, place);
          final list = _list(tester);
          list.jumpTo(100);
          await _run(tester, 100);
          final route = _ofRoute(list);
          expect(route.hasClients, isTrue);
          route.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
          await _run(tester, 600);
          expect(list.pixels, 0);
          expect(tester.takeException(), isNull);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }

  // The other looks' screens don't answer that tap yet.
  for (final look in [
    'cupertino',
    'material',
    'minimal',
  ].where(looks.contains)) {
    testWidgets("$look: a tap on an iPhone's status bar leads to the top", (
      tester,
    ) async {
      await _open(tester, look, Place.today);
      final list = _list(tester);
      list.jumpTo(100);
      await _run(tester, 100);
      tester.simulateStatusBarTap();
      await _run(tester, 1500);
      expect(list.pixels, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
