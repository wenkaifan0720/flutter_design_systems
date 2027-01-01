// Page Up, Page Down, Home and End scroll the page when nothing that uses them
// has the focus, and in a browser Space and the arrow keys do too.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
const _iPad = TargetPlatformVariant({TargetPlatform.iOS});

Widget _button(String label, [VoidCallback? onPressed]) => RawButton(
  onPressed: onPressed ?? () {},
  builder: (context, _, _) =>
      SizedBox(width: 160, height: 40, child: Text(label)),
);

Widget _list(ScrollController controller, {String name = 'Row'}) =>
    ListView.builder(
      controller: controller,
      itemCount: 60,
      itemBuilder: (context, index) =>
          SizedBox(height: 50, child: Text('$name $index')),
    );

ScrollController _controller() {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return controller;
}

// Shows [page] as in a browser, where WidgetsApp has shortcuts of its own
// ("_defaultWebShortcuts").
Future<void> _showInBrowser(WidgetTester tester, Widget page) {
  RawPageKeys.onWeb = true;
  addTearDown(() => RawPageKeys.onWeb = false);
  return tester.pumpWidget(
    harness(
      page,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.space): PrioritizedIntents(
          orderedIntents: [
            ActivateIntent(),
            ScrollIntent(
              direction: AxisDirection.down,
              type: ScrollIncrementType.page,
            ),
          ],
        ),
        SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        SingleActivator(LogicalKeyboardKey.tab): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): ScrollIntent(
          direction: AxisDirection.up,
        ),
        SingleActivator(LogicalKeyboardKey.arrowDown): ScrollIntent(
          direction: AxisDirection.down,
        ),
        SingleActivator(LogicalKeyboardKey.arrowLeft): ScrollIntent(
          direction: AxisDirection.left,
        ),
        SingleActivator(LogicalKeyboardKey.arrowRight): ScrollIntent(
          direction: AxisDirection.right,
        ),
        SingleActivator(LogicalKeyboardKey.pageUp): ScrollIntent(
          direction: AxisDirection.up,
          type: ScrollIncrementType.page,
        ),
        SingleActivator(LogicalKeyboardKey.pageDown): ScrollIntent(
          direction: AxisDirection.down,
          type: ScrollIncrementType.page,
        ),
      },
    ),
  );
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// Presses each of [keys] with the list in the middle, and says which way it
// went: 1 down, -1 up, 0 not at all.
Future<Map<LogicalKeyboardKey, int>> _ways(
  WidgetTester tester,
  ScrollController list, [
  List<LogicalKeyboardKey> keys = _all,
]) async {
  final ways = <LogicalKeyboardKey, int>{};
  for (final key in keys) {
    list.jumpTo(1000);
    await tester.pumpAndSettle();
    await _press(tester, key);
    ways[key] = (list.offset - 1000).sign.toInt();
  }
  return ways;
}

const _four = [
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.home,
  LogicalKeyboardKey.end,
];
const _all = [
  ..._four,
  LogicalKeyboardKey.space,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowUp,
];

Map<LogicalKeyboardKey, int> _expected({
  bool space = false,
  bool arrows = false,
}) => {
  LogicalKeyboardKey.pageDown: 1,
  LogicalKeyboardKey.pageUp: -1,
  LogicalKeyboardKey.home: -1,
  LogicalKeyboardKey.end: 1,
  LogicalKeyboardKey.space: space ? 1 : 0,
  LogicalKeyboardKey.arrowDown: arrows ? 1 : 0,
  LogicalKeyboardKey.arrowUp: arrows ? -1 : 0,
};

final _none = {for (final key in _all) key: 0};

void main() {
  testWidgets('with nothing focused a desktop app has four keys', (
    tester,
  ) async {
    final list = _controller();
    await tester.pumpWidget(harness(RawPageKeys(child: _list(list))));
    expect(await _ways(tester, list), _expected());
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('an iPad has the arrow keys too', (tester) async {
    final list = _controller();
    await tester.pumpWidget(harness(RawPageKeys(child: _list(list))));
    expect(await _ways(tester, list), _expected(arrows: true));
  }, variant: _iPad);

  testWidgets('a browser has them all, and Shift+Space goes up', (
    tester,
  ) async {
    final list = _controller();
    await _showInBrowser(tester, RawPageKeys(child: _list(list)));
    expect(await _ways(tester, list), _expected(space: true, arrows: true));
    list.jumpTo(1000);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await _press(tester, LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(list.offset, lessThan(1000));
  }, variant: TargetPlatformVariant.all());

  testWidgets('Page Down moves by most of the height, presses add up, and End '
      'reaches the last row of a list that builds them as they come', (
    tester,
  ) async {
    final list = _controller();
    await tester.pumpWidget(
      harness(
        RawPageKeys(
          child: ListView.builder(
            controller: list,
            itemCount: 200,
            itemBuilder: (context, index) => SizedBox(
              height: index < 100 ? 20 : 90,
              child: Text('Row $index'),
            ),
          ),
        ),
      ),
    );
    final page = list.position.viewportDimension * 0.8;
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(list.offset, moreOrLessEquals(page));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump(const Duration(milliseconds: 20));
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(list.offset, moreOrLessEquals(page * 3));
    await _press(tester, LogicalKeyboardKey.end);
    expect(find.text('Row 199'), findsOneWidget);
    expect(list.offset, list.position.maxScrollExtent);
    await _press(tester, LogicalKeyboardKey.home);
    expect(list.offset, 0);
  }, variant: _mac);

  testWidgets('with Reduce Motion it is there at once', (tester) async {
    final list = _controller();
    await tester.pumpWidget(
      harness(RawPageKeys(child: _list(list)), reduceMotion: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pump();
    expect(list.offset, moreOrLessEquals(480));
  }, variant: _mac);

  testWidgets('Space on a button presses it, also while it is held, and the '
      'other keys scroll', (tester) async {
    final list = _controller();
    var presses = 0;
    await _showInBrowser(
      tester,
      RawPageKeys(
        child: Column(
          children: [
            _button('Save', () => presses++),
            Expanded(child: _list(list)),
          ],
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(presses, isPositive);
    expect(list.offset, 0);
    presses = 0;
    expect(await _ways(tester, list), _expected(arrows: true));
    expect(presses, 1);
  }, variant: _mac);

  testWidgets('a field, a slider and a toolbar keep their keys', (
    tester,
  ) async {
    final list = _controller();
    final text = TextEditingController(text: 'Tide');
    final field = FocusNode();
    addTearDown(text.dispose);
    addTearDown(field.dispose);
    var value = 0.5;
    await _showInBrowser(
      tester,
      RawPageKeys(
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              plainField(controller: text, focusNode: field),
              SizedBox(
                width: 200,
                child: RawSlider(
                  value: value,
                  onChanged: (to) => setState(() => value = to),
                  trackBuilder: (context, _) => const SizedBox(height: 40),
                ),
              ),
              RawToolbar(
                child: Row(children: [_button('Bold'), _button('Italic')]),
              ),
              Expanded(child: _list(list)),
            ],
          ),
        ),
      ),
    );
    field.requestFocus();
    await tester.pumpAndSettle();
    expect(await _ways(tester, list), _none);
    expect(text.text, 'Tide');
    await _press(tester, LogicalKeyboardKey.tab);
    expect(
      await _ways(tester, list, [
        ..._four,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
      ]),
      {..._none}..remove(LogicalKeyboardKey.space),
    );
    expect(value, isNot(0.5));
    await _press(tester, LogicalKeyboardKey.tab);
    expect(Focus.of(tester.element(find.text('Bold'))).hasPrimaryFocus, isTrue);
    list.jumpTo(1000);
    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(
      Focus.of(tester.element(find.text('Italic'))).hasPrimaryFocus,
      isTrue,
    );
    expect(list.offset, 1000);
  }, variant: _mac);

  testWidgets('nothing scrolls under a dialog or a menu', (tester) async {
    final list = _controller();
    late BuildContext page;
    await _showInBrowser(
      tester,
      RawPageKeys(
        child: Builder(
          builder: (context) {
            page = context;
            return Column(
              children: [
                RawPopover(
                  arrowKeyNavigation: true,
                  anchorBuilder: (context, anchor) =>
                      _button('More', anchor.toggle),
                  overlayBuilder: (context, info) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_button('Copy'), _button('Paste')],
                  ),
                ),
                Expanded(child: _list(list)),
              ],
            );
          },
        ),
      ),
    );
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      await tester.tap(find.text('More'), kind: kind);
      await tester.pumpAndSettle();
      expect(await _ways(tester, list, [..._four, ..._all.sublist(5)]), {
        for (final key in [..._four, ..._all.sublist(5)]) key: 0,
      }, reason: kind.name);
      await _press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Copy'), findsNothing);
      expect((await _ways(tester, list, _four)).values, everyElement(isNot(0)));
    }
    Navigator.of(page).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, _, _) => const Center(child: Text('Delete?')),
      ),
    );
    await tester.pumpAndSettle();
    expect(await _ways(tester, list), _none);
    Navigator.of(page).pop();
    await tester.pumpAndSettle();
    expect((await _ways(tester, list, _four)).values, everyElement(isNot(0)));
  }, variant: _mac);

  testWidgets('of two lists the one last pressed, scrolled or focused, else '
      'the larger', (tester) async {
    final side = _controller();
    final main = _controller();
    Future<(bool, bool)> moved() async {
      side.jumpTo(0);
      main.jumpTo(0);
      await _press(tester, LogicalKeyboardKey.pageDown);
      return (side.offset > 0, main.offset > 0);
    }

    await tester.pumpWidget(
      harness(
        RawPageKeys(
          child: Row(
            children: [
              SizedBox(
                width: 200,
                child: ListView(
                  controller: side,
                  children: [for (var i = 0; i < 40; i++) _button('Folder $i')],
                ),
              ),
              Expanded(child: _list(main)),
            ],
          ),
        ),
      ),
    );
    expect(await moved(), (false, true));
    await tester.tap(find.text('Folder 3'), kind: PointerDeviceKind.mouse);
    expect(await moved(), (true, false));
    final mouse = TestPointer(9, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.text('Row 4')));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 40)));
    await tester.pumpAndSettle();
    expect(await moved(), (false, true));
    side.jumpTo(0);
    await tester.pumpAndSettle();
    await _press(tester, LogicalKeyboardKey.tab);
    expect(await moved(), (true, false));
  }, variant: _mac);

  testWidgets(
    'on a tablet, too, where a list takes the controller of its page',
    (tester) async {
      Widget rows(String name) => ListView(
        children: [
          for (var i = 0; i < 40; i++)
            SizedBox(height: 50, child: Text('$name $i')),
        ],
      );
      await tester.pumpWidget(
        harness(
          RawPageKeys(
            child: Row(
              children: [
                SizedBox(width: 200, child: rows('Folder')),
                Expanded(child: rows('Row')),
              ],
            ),
          ),
        ),
      );
      double top(String name) => tester
          .state<ScrollableState>(
            find.ancestor(
              of: find.textContaining(name).first,
              matching: find.byType(Scrollable),
            ),
          )
          .position
          .pixels;
      await _press(tester, LogicalKeyboardKey.pageDown);
      expect(tester.takeException(), isNull);
      expect(top('Folder'), 0);
      expect(top('Row'), greaterThan(0));
      await _press(tester, LogicalKeyboardKey.pageUp);
      expect((top('Folder'), top('Row')), (0, 0));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'the strip of a status bar in a page\'s bar leaves the keys to the '
    'page',
    (tester) async {
      final list = _controller();
      await _showInBrowser(
        tester,
        RawStatusBarScrollToTop(
          child: Stack(
            children: [
              _list(list),
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 40,
                child: RawStatusBarScrollToTop(child: SizedBox.expand()),
              ),
            ],
          ),
        ),
      );
      expect(await _ways(tester, list), _expected(space: true, arrows: true));
    },
    variant: TargetPlatformVariant.all(),
  );

  testWidgets('beside a page without a list the keys leave the list of the '
      'sidebar alone', (tester) async {
    final side = _controller();
    await _showInBrowser(
      tester,
      RawPageKeys(
        child: Row(
          children: [
            SizedBox(width: 200, child: _list(side)),
            const Expanded(
              child: RawPageKeys(child: Center(child: Text('Nothing here'))),
            ),
          ],
        ),
      ),
    );
    expect(await _ways(tester, side), _none);
  }, variant: _mac);

  testWidgets('two lists of one size: none until the user presses one', (
    tester,
  ) async {
    final left = _controller();
    final right = _controller();
    await tester.pumpWidget(
      harness(
        RawPageKeys(
          child: Row(
            children: [
              Expanded(child: _list(left, name: 'Left')),
              Expanded(child: _list(right, name: 'Right')),
            ],
          ),
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect((left.offset, right.offset), (0, 0));
    await tester.tap(find.text('Right 3'));
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(left.offset, 0);
    expect(right.offset, greaterThan(0));
  }, variant: _mac);

  testWidgets('a list at its end leaves the key to the one round it, and a '
      'held key does not begin that', (tester) async {
    final page = _controller();
    final inner = _controller();
    await tester.pumpWidget(
      harness(
        RawPageKeys(
          child: ListView(
            controller: page,
            children: [
              SizedBox(height: 300, child: _list(inner, name: 'Inner')),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Inner 2'));
    await _press(tester, LogicalKeyboardKey.end);
    expect(inner.offset, inner.position.maxScrollExtent);
    expect(page.offset, 0);
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(page.offset, greaterThan(0));
  }, variant: _mac);

  testWidgets('the shell scrolls the tab in front, without a RawPageKeys of '
      'its own', (tester) async {
    final lists = [_controller(), _controller()];
    var tab = 0;
    late StateSetter set;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return RawAdaptiveShell.branches(
              destinations: const [
                RawNavigationDestination(label: 'Home', icon: Text('H')),
                RawNavigationDestination(label: 'Mail', icon: Text('M')),
              ],
              selectedIndex: tab,
              onDestinationSelected: (_) {},
              destinationBuilder: (context, destination, _) =>
                  SizedBox(height: 40, child: Text(destination.label)),
              navigationBuilder: (context, details) => Column(
                mainAxisSize: MainAxisSize.min,
                children: details.destinations,
              ),
              branches: [for (final list in lists) (context) => _list(list)],
            );
          },
        ),
      ),
    );
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(lists[0].offset, greaterThan(0));
    lists[0].jumpTo(0);
    set(() => tab = 1);
    await tester.pumpAndSettle();
    await _press(tester, LogicalKeyboardKey.pageDown);
    expect(lists[0].offset, 0);
    expect(lists[1].offset, greaterThan(0));
  }, variant: _mac);

  testWidgets(
    'enabled: false leaves the keys to Flutter, on every page in it',
    (tester) async {
      final list = _controller();
      await _showInBrowser(
        tester,
        RawPageKeys(
          enabled: false,
          child: RawStatusBarScrollToTop(child: _list(list)),
        ),
      );
      expect(await _ways(tester, list), _none);
    },
    variant: _mac,
  );

  for (final web in [false, true]) {
    for (final platform in TargetPlatform.values) {
      final apple =
          platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
      testWidgets(
        'Command with Up and Down goes to the ends, ${web ? 'in a browser, ' : ''}'
        '${apple ? 'on' : 'not on'} ${platform.name}',
        (tester) async {
          final list = _controller();
          final page = RawPageKeys(
            child: Column(
              children: [
                _button('Done'),
                Expanded(child: _list(list)),
              ],
            ),
          );
          web
              ? await _showInBrowser(tester, page)
              : await tester.pumpWidget(harness(page));
          Future<void> held(LogicalKeyboardKey key) async {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
            await _press(tester, key);
            await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
          }

          // With the keyboard nowhere, then on a button.
          for (var i = 0; i < 2; i++) {
            if (i == 1) await _press(tester, LogicalKeyboardKey.tab);
            await held(LogicalKeyboardKey.arrowDown);
            expect(
              list.offset,
              apple ? list.position.maxScrollExtent : 0,
              reason: 'down, $i',
            );
            list.jumpTo(1000);
            await tester.pump();
            await held(LogicalKeyboardKey.arrowUp);
            expect(list.offset, apple ? 0 : 1000, reason: 'up, $i');
            list.jumpTo(0);
            await tester.pump();
          }
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }
  }

  testWidgets('a shortcut with Control, Command or Alt scrolls nothing', (
    tester,
  ) async {
    final list = _controller();
    await _showInBrowser(tester, RawPageKeys(child: _list(list)));
    for (final held in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.altLeft,
    ]) {
      await tester.sendKeyDownEvent(held);
      await _press(tester, LogicalKeyboardKey.pageDown);
      await _press(tester, LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(held);
      expect(list.offset, 0, reason: held.keyLabel);
    }
  }, variant: _mac);
}
