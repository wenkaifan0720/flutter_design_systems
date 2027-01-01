import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A sheet's grabber, as Apple's (iPhone 17 Pro Max simulator, iOS 27.2). With more than one height a
// sheet has one at its top: a button that takes the sheet to its next height and from the highest back to the lowest, critically damped at
// about 18 a second; a bar 60 by 4 points, 6 below the sheet's top, as large as all that lies on it, of what lies under it made darker by 56 levels (lighter by 71 in
// the dark). Up and Down and a screen reader's increase and decrease move it a height, as ui_core's drag handle does.
void main() {
  late bool open;
  late List<bool> asked;
  setUp(() {
    open = true;
    asked = [];
  });
  final body = find.byKey(const Key('body'));
  Finder grabber() => find.bySemanticsLabel('Drag handle');
  final bar = find.byWidgetPredicate((w) => w is SizedBox && w.width == 60);

  Widget page(List<double>? heights, {bool dark = false, bool calm = false}) =>
      MediaQuery(
        data: MediaQueryData(
          size: const Size(440, 956),
          padding: const EdgeInsets.only(top: 62, bottom: 34),
          platformBrightness: dark ? Brightness.dark : Brightness.light,
          disableAnimations: calm,
        ),
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: FocusScope(
              autofocus: true,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: GlassScope(
                  child: Overlay.wrap(
                    child: StatefulBuilder(
                      builder: (context, set) => GlassSheet(
                        open: open,
                        heights: heights,
                        onOpenChanged: (on) {
                          asked.add(on);
                          set(() => open = on);
                        },
                        content: (context) => SizedBox.expand(
                          key: const Key('body'),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: GlassButton(
                                key: const Key('done'),
                                onPressed: () {},
                                child: const Text('Done'),
                              ),
                            ),
                          ),
                        ),
                        child: ColoredBox(
                          color: dark
                              ? const Color(0xFF1C2B47)
                              : const Color(0xFF2E4A7A),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: GlassButton(
                              key: const Key('page'),
                              onPressed: () => set(() => open = true),
                              child: const Text('Open'),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Future<void> show(
    WidgetTester t,
    List<double>? heights, {
    bool dark = false,
    bool calm = false,
  }) async {
    await ready(t, size: const Size(440, 956));
    await t.pumpWidget(page(heights, dark: dark, calm: calm));
    await t.pumpAndSettle();
  }

  double top(WidgetTester t) => t.getRect(body).top;
  // A share of what is under the full height, drawn as much smaller as the sheet stands in from the screen's sides.
  const room = (956 - 62) * (440 - 16) / 440;
  // At the full height of the room it comes out to the sides and up to the safe area, as Apple's at its large height.
  double topAt(double share) => share >= 1 ? 62 : 956 - 8 - share * room;

  testWidgets(
    'with two heights or more a sheet has a grabber at its top; with one it has none',
    (t) async {
      final s = t.ensureSemantics();
      await show(t, const [.5, 1]);
      expect(grabber(), findsOneWidget);
      // Short of the full height all of it is drawn as much smaller as the sheet stands in from the screen's sides.
      const drawn = (440 - 16) / 440;
      final sheet = top(t), place = t.getRect(bar);
      expect(
        place.top - sheet,
        closeTo(6 * drawn, .01),
        reason: 'Apple: 6 below the top at its full height',
      );
      expect(place.width, closeTo(60 * drawn, .01));
      expect(place.height, closeTo(4 * drawn, .01));
      expect(place.center.dx, 220);
      expect(
        t.getRect(grabber()).width,
        closeTo(100 * drawn, .01),
        reason: 'a place to press as wide as Apple\'s',
      );
      await t.pumpWidget(const SizedBox());
      for (final heights in [
        null,
        const [.5],
      ]) {
        await show(t, heights);
        expect(grabber(), findsNothing, reason: '$heights');
        await t.pumpWidget(const SizedBox());
      }
      s.dispose();
    },
  );

  testWidgets(
    'pressed, it takes the sheet to its next height, from the highest back to the lowest, as Apple\'s does',
    (t) async {
      final s = t.ensureSemantics();
      await show(t, const [.3, .5, 1]);
      expect(top(t), closeTo(topAt(.3), .5));
      for (final next in [.5, 1.0, .3, .5]) {
        final from = top(t), to = topAt(next), seen = <double>[];
        await t.tap(grabber());
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(microseconds: 16667));
          seen.add((top(t) - from) / (to - from));
        }
        expect(top(t), closeTo(to, .5), reason: 'to $next');
        // Apple's: critically damped at 18 to 18.5 a second; ours sets off a frame after the press.
        double apple(int frame, double w) =>
            1 - (1 + w * frame / 60) * math.exp(-w * frame / 60);
        for (final i in [3, 6, 10, 15]) {
          expect(
            seen[i - 1],
            inInclusiveRange(apple(i - 1, 18) - .01, apple(i, 18.5) + .01),
            reason: 'to $next, frame $i',
          );
        }
      }
      expect(asked, isEmpty);
      s.dispose();
    },
  );

  testWidgets(
    'with Reduce Motion the sheet opens at its lowest height, and the grabber takes it to the next at once',
    (t) async {
      final s = t.ensureSemantics();
      await show(t, const [.5, 1], calm: true);
      expect(
        top(t),
        closeTo(topAt(.5), .5),
        reason: 'at its lowest, as without Reduce Motion',
      );
      expect(t.getSemantics(grabber()).value, 'Half screen');
      await t.tap(grabber());
      await t.pump();
      await t.pump();
      expect(top(t), closeTo(topAt(1), .5));
      s.dispose();
    },
  );

  testWidgets(
    'the keyboard reaches it after the content, and Space, Up and Down move the sheet',
    (t) async {
      final s = t.ensureSemantics();
      await show(t, const [.5, 1]);
      // On the page, the keyboard opens the sheet: its first stop is the content's, as Apple's with Full Keyboard Access.
      await t.pumpWidget(const SizedBox());
      open = false;
      await t.pumpWidget(page(const [.5, 1]));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      bool focused(Finder f) {
        final now = FocusManager.instance.primaryFocus?.context;
        if (now == null) return false;
        final at = find.byWidget(now.widget);
        return find.ancestor(of: f, matching: at).evaluate().isNotEmpty ||
            find.descendant(of: f, matching: at).evaluate().isNotEmpty;
      }

      expect(
        focused(find.byKey(const Key('done'))),
        isTrue,
        reason: 'the content first',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(focused(grabber()), isTrue, reason: 'then the grabber');
      final low = top(t);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(top(t), closeTo(topAt(1), .5), reason: 'Space presses it');
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pumpAndSettle();
      expect(top(t), closeTo(topAt(1), .5), reason: 'nothing higher');
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(top(t), closeTo(low, .5), reason: 'Down: a height lower');
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pumpAndSettle();
      expect(top(t), closeTo(topAt(1), .5), reason: 'Up: a height higher');
      s.dispose();
    },
  );

  testWidgets(
    'a screen reader hears a button with the height it stands at, and can make it larger and smaller',
    (t) async {
      final s = t.ensureSemantics();
      await show(t, const [.3, .5, 1]);
      final node = t.getSemantics(grabber());
      expect(
        node,
        matchesSemantics(
          label: 'Drag handle',
          value: '30%',
          increasedValue: 'Half screen',
          isButton: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
        ),
      );
      t
          .renderObject(grabber())
          .owner!
          .semanticsOwner!
          .performAction(node.id, SemanticsAction.increase);
      await t.pumpAndSettle();
      expect(top(t), closeTo(topAt(.5), .5));
      final up = t.getSemantics(grabber());
      expect(up.value, 'Half screen');
      expect(up.increasedValue, 'Full screen');
      expect(up.getSemanticsData().hasAction(SemanticsAction.decrease), isTrue);
      t
          .renderObject(grabber())
          .owner!
          .semanticsOwner!
          .performAction(up.id, SemanticsAction.tap);
      await t.pumpAndSettle();
      expect(top(t), closeTo(topAt(1), .5));
      expect(
        t
            .getSemantics(grabber())
            .getSemanticsData()
            .hasAction(SemanticsAction.increase),
        isFalse,
        reason: 'nothing larger',
      );
      s.dispose();
    },
  );
}
