/// Tests that the keyboard scrolls a design system's page.
///
/// ```dart
/// testPageKeys(
///   app: (home) => PlannerApp(home: home),
///   page: (content) => PlannerPage(body: content),
/// );
/// ```
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

/// Tests that Page Down, Page Up, End and Home scroll a page on which nothing has the focus, or a button has it, that
/// Space then presses the button, and that nothing scrolls under a dialog. On iOS the arrow keys scroll too.
///
/// [app] puts a home page in the design system's app. [page] puts its content, which is higher than the window, on a
/// page of the design system that scrolls.
void testPageKeys({
  required Widget Function(Widget home) app,
  required Widget Function(Widget content) page,
}) {
  testWidgets(
    'the keyboard scrolls the page',
    (tester) async {
      late NavigatorState navigator;
      var presses = 0;
      await tester.pumpWidget(
        app(
          page(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Builder(
                  builder: (context) {
                    navigator = Navigator.of(context, rootNavigator: true);
                    return RawButton(
                      onPressed: () => presses++,
                      builder: (context, _, _) =>
                          const SizedBox(key: _button, width: 120, height: 40),
                    );
                  },
                ),
                for (var i = 0; i < 50; i++) const SizedBox(height: 60),
                const SizedBox(key: _last, width: 120, height: 40),
              ],
            ),
          ),
        ),
      );
      await _rest(tester);
      final rest = _top(tester);
      Future<double> after(LogicalKeyboardKey key) async {
        final before = _top(tester);
        await tester.sendKeyEvent(key);
        await _rest(tester);
        return before - _top(tester);
      }

      Future<void> scrolls(String when) async {
        expect(
          await after(LogicalKeyboardKey.pageDown),
          greaterThan(100),
          reason: 'Page Down $when',
        );
        expect(
          await after(LogicalKeyboardKey.pageUp),
          lessThan(-100),
          reason: 'Page Up $when',
        );
        await after(LogicalKeyboardKey.end);
        expect(
          tester.getRect(find.byKey(_last)).bottom,
          lessThanOrEqualTo(tester.view.physicalSize.height),
          reason: 'End $when',
        );
        await after(LogicalKeyboardKey.home);
        expect(_top(tester), moreOrLessEquals(rest), reason: 'Home $when');
      }

      await scrolls('with nothing focused');
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        expect(await after(LogicalKeyboardKey.arrowDown), greaterThan(0));
        await after(LogicalKeyboardKey.home);
      }
      Focus.of(tester.element(find.byKey(_button))).requestFocus();
      await _rest(tester);
      await scrolls('with a button focused');
      expect(await after(LogicalKeyboardKey.space), 0, reason: 'Space');
      expect(presses, 1);
      navigator.push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (context, _, _) => const SizedBox(),
        ),
      );
      await _rest(tester);
      expect(
        await after(LogicalKeyboardKey.pageDown),
        0,
        reason: 'The page scrolled under a dialog.',
      );
      navigator.pop();
      await tester.pumpWidget(const SizedBox());
      await _rest(tester);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.iOS,
    }),
  );
}

const _button = ValueKey('the button of the page');
const _last = ValueKey('the end of the page');

double _top(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(_button, skipOffstage: false)).dy;

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}
