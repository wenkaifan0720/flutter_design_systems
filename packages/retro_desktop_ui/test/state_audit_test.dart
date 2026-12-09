import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawNavigationMode;

import 'support.dart';
import 'support/painted.dart';

// The state audit's finding on Retro Desktop: a place of the app shell's strip
// or sidebar took the keyboard's focus and drew no ring, where a folder tab and
// a place on the menu bar draw one. The ring stands inside the place, in the
// colour on the highlight where the place is lit.

const _frame = ValueKey('frame');
const _inbox = ValueKey('inbox');
const _settings = ValueKey('settings');

Widget _shell(RawNavigationMode mode, {int selected = 0}) => RepaintBoundary(
  key: _frame,
  child: RetroDesktopAppShell(
    brand: 'Mail',
    destinations: const [
      RetroDesktopNavItem(
        key: _inbox,
        label: 'Inbox',
        short: 'Inbox',
        icon: Icon(RetroDesktopGlyphs.folder),
      ),
      RetroDesktopNavItem(
        key: _settings,
        label: 'Settings',
        short: 'Settings',
        icon: Icon(RetroDesktopGlyphs.settings),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (_) {},
    modeForWidth: (_) => mode,
    body: const RetroDesktopScaffold(body: Text('Mail')),
  ),
);

/// Tabs until the place [key] names holds the keyboard's focus.
Future<void> _tabTo(WidgetTester tester, Key key) async {
  final place = find.byKey(key);
  for (var i = 0; i < 24; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    if (Focus.of(tester.element(place)).hasPrimaryFocus) return;
  }
  fail('Tab never reached $key');
}

/// How far the place [key] names stands from [rest] now.
Future<PaintedChange> _change(
  WidgetTester tester,
  Key key,
  List<int> rest,
) async {
  final now = await paintedPixels(tester, find.byKey(_frame));
  final width = tester.getSize(find.byKey(_frame)).width.ceil();
  final box = tester.getRect(find.byKey(key));
  final before = <int>[];
  final after = <int>[];
  for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
    for (var x = box.left.floor(); x < box.right.ceil(); x++) {
      final i = 4 * (y * width + x);
      before.addAll(rest.sublist(i, i + 4));
      after.addAll(now.sublist(i, i + 4));
    }
  }
  return paintedChange(Uint8List.fromList(before), Uint8List.fromList(after));
}

void main() {
  for (final mode in const [
    RawNavigationMode.bar,
    RawNavigationMode.rail,
    RawNavigationMode.sidebar,
  ]) {
    for (final dark in const [false, true]) {
      for (final direction in TextDirection.values) {
        testWidgets("the shell's ${mode.name} rings the place the keys are on "
            '(${dark ? 'dark' : 'light'}, ${direction.name})', (tester) async {
          tester.view
            ..physicalSize = Size(
              mode == RawNavigationMode.bar ? 390 : 900,
              700,
            )
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            retroDesktopApp(_shell(mode), dark: dark, direction: direction),
          );
          await tester.pumpAndSettle();
          final rest = await paintedPixels(tester, find.byKey(_frame));
          // The lit place, where the ring takes the colour on the highlight.
          await _tabTo(tester, _inbox);
          final lit = await _change(tester, _inbox, rest);
          expect(lit, readsAtAGlance, reason: 'the lit place: $lit');
          // Its neighbour, by the arrows: one Tab stop, as a tab bar is.
          await tester.sendKeyEvent(
            mode == RawNavigationMode.bar
                ? (direction == TextDirection.ltr
                      ? LogicalKeyboardKey.arrowRight
                      : LogicalKeyboardKey.arrowLeft)
                : LogicalKeyboardKey.arrowDown,
          );
          await tester.pumpAndSettle();
          expect(
            Focus.of(tester.element(find.byKey(_settings))).hasPrimaryFocus,
            isTrue,
            reason: 'the arrow moved to the next place',
          );
          final plain = await _change(tester, _settings, rest);
          expect(plain, readsAtAGlance, reason: 'a plain place: $plain');
          expect(await _change(tester, _inbox, rest), (
            strong: 0.0,
            any: 0.0,
            most: 0,
          ), reason: 'the ring stayed on the place the keys left');
        });
      }
    }
  }
}
