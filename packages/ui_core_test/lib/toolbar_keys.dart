/// A test for the keyboard in a design system's toolbar ([testToolbarKeys]).
///
/// ```dart
/// testToolbarKeys(
///   app: (home) => PlannerApp(home: home),
///   toolbar: (children) => PlannerToolbar(children: children),
///   button: (label, onPressed) =>
///       PlannerButton(onPressed: onPressed, child: Text(label)),
///   controls: const {'a search field': PlannerSearchField()},
/// );
/// ```
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that the keyboard reaches every control in a [toolbar], also beside a control that uses the arrow keys itself,
/// such as a text field or a slider.
///
/// [app] puts a home page in the design system's app. [button] builds a button. Each of the [controls] is the first
/// control of a toolbar, with a button after it; its key is its name in the test. If a test fails for a control that you
/// draw yourself, put a `RawArrowKeyControl` (ui_core 3.24.0) round it.
void testToolbarKeys({
  required Widget Function(Widget home) app,
  required Widget Function(List<Widget> children) toolbar,
  required Widget Function(String label, VoidCallback onPressed) button,
  required Map<String, Widget> controls,
}) {
  for (final MapEntry(key: name, value: control) in controls.entries) {
    testWidgets('the keyboard reaches the button after $name in a toolbar', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1200, 800);
      addTearDown(tester.view.reset);
      // The key is one step inside, as some toolbars take over the key of a
      // child.
      Widget named(String name, Widget child) => SizedBox(
        child: KeyedSubtree(key: ValueKey(name), child: child),
      );
      Widget press(String label) => named(label, button(label, () {}));
      await tester.pumpWidget(
        app(
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  press('Start'),
                  toolbar([
                    named(name, SizedBox(width: 280, child: control)),
                    press('After'),
                  ]),
                  press('End'),
                ],
              ),
            ),
          ),
        ),
      );
      await _rest(tester);
      final all = ['Start', name, 'After', 'End'];
      String? here() {
        final focus = FocusManager.instance.primaryFocus;
        if (focus == null || focus is FocusScopeNode) return null;
        final at = focus.rect.center;
        return all
            .where(
              (one) => tester.getRect(find.byKey(ValueKey(one))).contains(at),
            )
            .firstOrNull;
      }

      // Tab from the start to the end, and from each stop in the toolbar
      // the Right key.
      final reached = <String?>{};
      final stops = <FocusNode>[];
      for (var i = 0; i < 16 && here() != 'End'; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _rest(tester);
        reached.add(here());
        if (here() == name) stops.add(FocusManager.instance.primaryFocus!);
      }
      expect(here(), 'End', reason: 'Tab leaves the toolbar.');
      for (final stop in stops) {
        stop.requestFocus();
        await _rest(tester);
        for (var i = 0; i < 6; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await _rest(tester);
          reached.add(here());
        }
      }
      expect(
        reached,
        containsAll(all),
        reason: 'Tab and Right reach every control.',
      );
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }
}

Future<void> _rest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
