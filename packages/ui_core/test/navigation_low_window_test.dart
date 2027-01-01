// A navigation at the side of a low window, as a phone held sideways: the arrow keys
// scroll to the destination they go to, and the notch is kept clear of.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _count = 12;

void main() {
  void low(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(874, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget face(int i) => SizedBox(
    key: ValueKey(i),
    height: 56,
    width: 80,
    child: Text('$i', textDirection: TextDirection.ltr),
  );

  Future<void> toTheEnds(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final (key, i) in [
      (LogicalKeyboardKey.end, _count - 1),
      (LogicalKeyboardKey.home, 0),
      (LogicalKeyboardKey.arrowDown, 1),
      (LogicalKeyboardKey.end, _count - 1),
      (LogicalKeyboardKey.arrowUp, _count - 2),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      final at = tester.getRect(find.byKey(ValueKey(i)));
      expect(at.top, greaterThanOrEqualTo(0), reason: '$key');
      expect(at.bottom, lessThanOrEqualTo(300), reason: '$key');
    }
  }

  testWidgets('the arrow keys scroll to a destination of a navigation group', (
    tester,
  ) async {
    low(tester);
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: RawNavigationGroup(
            mode: RawNavigationMode.rail,
            selectedIndex: 0,
            count: _count,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < _count; i++)
                    RawNavigationItem(
                      index: i,
                      child: RawButton(
                        onPressed: () {},
                        builder: (context, states, _) => face(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await toTheEnds(tester);
  });

  testWidgets('the arrow keys scroll to a destination of a shell', (
    tester,
  ) async {
    low(tester);
    await tester.pumpWidget(
      harness(
        RawAdaptiveShell(
          mode: RawNavigationMode.rail,
          destinations: [
            for (var i = 0; i < _count; i++)
              RawNavigationDestination(label: '$i', icon: const SizedBox()),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinationBuilder: (context, destination, details) =>
              face(details.index),
          navigationBuilder: (context, details) => SingleChildScrollView(
            primary: false,
            child: Column(children: details.destinations),
          ),
          body: const SizedBox(),
        ),
      ),
    );
    await toTheEnds(tester);
  });

  for (final direction in TextDirection.values) {
    testWidgets('a navigation keeps clear of the notch on its side, '
        '${direction.name}', (tester) async {
      low(tester);
      late EdgeInsets inside;
      late double taken;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            padding: EdgeInsets.fromLTRB(44, 10, 62, 21),
          ),
          child: Directionality(
            textDirection: direction,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Builder(
                builder: (context) {
                  taken = RawNavigationSafeArea.widthOf(context);
                  return RawNavigationSafeArea(
                    child: Builder(
                      builder: (context) {
                        inside = MediaQuery.paddingOf(context);
                        return const SizedBox(
                          key: ValueKey('rail'),
                          width: 80,
                          height: 200,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      final rail = tester.getRect(find.byKey(const ValueKey('rail')));
      expect(rail.width, 80);
      if (direction == TextDirection.ltr) {
        expect((rail.left, taken), (44, 44));
      } else {
        expect((rail.right, taken), (874 - 62, 62));
      }
      expect(inside, const EdgeInsets.only(top: 10, bottom: 21));
    });
  }
}
