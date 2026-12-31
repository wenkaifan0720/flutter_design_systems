// Where a menu that openAt opens ends, and that it closes with its own movement, as one that opens from its own button does.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a menu ends with a key in the end half of the window, '
        '${direction.name}', (tester) async {
      const first = Key('first'), last = Key('last');
      Widget sign(Key key) => SizedBox.square(key: key, dimension: 32);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: Directionality(
            textDirection: direction,
            child: Row(children: [sign(first), const Spacer(), sign(last)]),
          ),
        ),
      );
      expect(standsAtEnd(tester.element(find.byKey(first))), isFalse);
      expect(standsAtEnd(tester.element(find.byKey(last))), isTrue);
    });
  }

  for (final lessMotion in [false, true]) {
    testWidgets(
      'it fades out before it is gone${lessMotion ? ', with less motion too' : ''}',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: lessMotion);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        var closed = false, presses = 0;
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFFFFFFFF),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            home: Center(
              child: Builder(
                builder: (button) => GestureDetector(
                  onTap: () {
                    presses++;
                    unawaited(
                      openAt(
                        button,
                        label: 'People',
                        menu: (context, builder) => RawPopover(
                          anchorBuilder: builder,
                          overlayBuilder: (context, info) => FadeTransition(
                            opacity: info.animation,
                            child: const Text('Maya Reed'),
                          ),
                        ),
                      ).then((_) => closed = true),
                    );
                  },
                  child: const Text('Give to'),
                ),
              ),
            ),
          ),
        );
        final row = find.text('Maya Reed');
        await tester.tap(find.text('Give to'));
        await tester.pumpAndSettle();
        expect(row, findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        final seen = <double>[];
        while (row.evaluate().isNotEmpty && seen.length < 60) {
          await tester.pump(const Duration(milliseconds: 16));
          if (row.evaluate().isEmpty) break;
          seen.add(
            tester
                .widget<FadeTransition>(
                  find.ancestor(of: row, matching: find.byType(FadeTransition)),
                )
                .opacity
                .value,
          );
          // What was chosen is done at once, and the page can be pressed.
          if (seen.length == 2) {
            expect(closed, isTrue);
            expect(presses, 1);
          }
        }
        expect(seen, hasLength(greaterThan(3)));
        expect(seen.last, lessThan(0.1));

        await tester.pumpAndSettle();
        await tester.tap(find.text('Give to'));
        await tester.pumpAndSettle();
        expect(presses, 2);
        expect(row, findsOneWidget);
      },
    );
  }

  testWidgets('opened again while it fades, it is there', (tester) async {
    late BuildContext button;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Center(
          child: Builder(
            builder: (context) {
              button = context;
              return const Text('Give to');
            },
          ),
        ),
      ),
    );
    void open() => unawaited(
      openAt(
        button,
        label: 'People',
        menu: (context, builder) => RawPopover(
          anchorBuilder: builder,
          overlayBuilder: (context, info) => FadeTransition(
            opacity: info.animation,
            child: const Text('Maya Reed'),
          ),
        ),
      ),
    );
    open();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 32));
    open();
    await tester.pumpAndSettle();
    expect(find.text('Maya Reed'), findsOneWidget);
  });

  testWidgets('a press beside it closes it with its movement', (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Center(
          child: Builder(
            builder: (button) => GestureDetector(
              onTap: () => unawaited(
                openAt(
                  button,
                  label: 'People',
                  menu: (context, builder) => RawPopover(
                    anchorBuilder: builder,
                    overlayBuilder: (context, info) => FadeTransition(
                      opacity: info.animation,
                      child: const Text('Maya Reed'),
                    ),
                  ),
                ),
              ),
              child: const Text('Give to'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Give to'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    var pictures = 0;
    while (find.text('Maya Reed').evaluate().isNotEmpty && pictures < 60) {
      await tester.pump(const Duration(milliseconds: 16));
      pictures++;
    }
    expect(pictures, inInclusiveRange(4, 59));
  });
}
