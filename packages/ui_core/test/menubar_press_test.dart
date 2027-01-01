import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

final List<String> _ran = [];
final Map<String, Set<WidgetState>> _states = {};
final Map<String, bool> _letters = {};
bool? _asked;

// What an item draws with a `context` of its own, which a new build of the bar
// doesn't build again.
class _Asks extends StatelessWidget {
  const _Asks();

  @override
  Widget build(BuildContext context) {
    _asked = RawMenuBar.showsAccessKeysOf(context);
    return const SizedBox.shrink();
  }
}

List<RawMenuEntry> _menus({bool keys = false}) {
  String? key(String letter) => keys ? letter : null;
  return [
    RawMenuEntry(
      label: 'File',
      accessKey: key('F'),
      children: [
        RawMenuEntry(
          label: 'New',
          accessKey: key('N'),
          onPressed: () => _ran.add('New'),
        ),
        RawMenuEntry(label: 'Print', accessKey: key('P')),
        RawMenuEntry(
          label: 'Recent',
          accessKey: key('R'),
          children: [
            RawMenuEntry(
              label: 'Letter',
              accessKey: key('L'),
              onPressed: () => _ran.add('Letter'),
            ),
          ],
        ),
      ],
    ),
    RawMenuEntry(
      label: 'Edit',
      accessKey: key('E'),
      children: [
        RawMenuEntry(
          label: 'Undo',
          accessKey: key('U'),
          onPressed: () => _ran.add('Undo'),
        ),
      ],
    ),
  ];
}

late FocusNode _field;

Widget _page({
  bool openOnPress = false,
  bool keys = false,
  bool? usesAccessKeys,
  bool consumeOutsideTaps = false,
  VoidCallback? onBeside,
  FocusOnKeyEventCallback? onKeyEvent,
}) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RawMenuBar(
          menus: _menus(keys: keys),
          openOnPress: openOnPress,
          usesAccessKeys: usesAccessKeys,
          consumeOutsideTaps: consumeOutsideTaps,
          itemBuilder: (context, entry, level, states) {
            _states[entry.label] = states;
            _letters[entry.label] = RawMenuBar.showsAccessKeysOf(context);
            return SizedBox(
              width: level == RawMenuLevel.bar ? 60 : 160,
              height: 30,
              child: Row(children: [Text(entry.label), const _Asks()]),
            );
          },
          surfaceBuilder: (context, info, items) => ColoredBox(
            color: const Color(0xFFEEEEEE),
            child: Column(mainAxisSize: MainAxisSize.min, children: items),
          ),
        ),
        const SizedBox(height: 300),
        Focus(
          focusNode: _field,
          onKeyEvent: onKeyEvent,
          child: const SizedBox(width: 100, height: 30),
        ),
        RawButton(
          onPressed: onBeside ?? () {},
          builder: (context, states, _) => const Text('Beside'),
        ),
      ],
    ),
  ),
);

bool _has(String label, WidgetState state) =>
    _states[label]?.contains(state) ?? false;

Future<TestGesture> _press(WidgetTester tester, String label) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: const Offset(500, 500));
  await mouse.moveTo(tester.getCenter(find.text(label)));
  await mouse.down(tester.getCenter(find.text(label)));
  await tester.pumpAndSettle();
  return mouse;
}

Future<void> _altAnd(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pumpAndSettle();
}

Future<void> _alt(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.altLeft);
  await tester.pumpAndSettle();
}

const _windows = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.linux,
});

void main() {
  setUp(() {
    _ran.clear();
    _states.clear();
    _letters.clear();
    _field = FocusNode(debugLabel: 'field');
    addTearDown(_field.dispose);
  });

  group('openOnPress', () {
    testWidgets('a press opens the menu, a held mouse goes on to an item or to '
        'another menu, and letting go chooses', (tester) async {
      await tester.pumpWidget(_page(openOnPress: true));
      final mouse = await _press(tester, 'File');
      expect(find.text('New'), findsOneWidget);

      await mouse.moveTo(tester.getCenter(find.text('New')));
      await tester.pumpAndSettle();
      expect(_has('New', WidgetState.hovered), isTrue);

      await mouse.moveTo(tester.getCenter(find.text('Edit')));
      await tester.pumpAndSettle();
      expect(find.text('New'), findsNothing);

      await mouse.moveTo(tester.getCenter(find.text('Undo')));
      await tester.pumpAndSettle();
      expect(_ran, isEmpty);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_ran, ['Undo']);
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('let go on the name, the menu stays open; the next click there '
        'closes it', (tester) async {
      await tester.pumpWidget(_page(openOnPress: true));
      final mouse = await _press(tester, 'File');
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);

      await mouse.down(tester.getCenter(find.text('File')));
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('New'), findsNothing);
      expect(_ran, isEmpty);
    });

    testWidgets(
      'let go beside the menu, it closes; over an item that is off or '
      'has a submenu, it stays',
      (tester) async {
        await tester.pumpWidget(_page(openOnPress: true));
        final mouse = await _press(tester, 'File');
        await mouse.moveTo(const Offset(500, 500));
        await mouse.up();
        await tester.pumpAndSettle();
        expect(find.text('New'), findsNothing);

        await mouse.moveTo(tester.getCenter(find.text('File')));
        await mouse.down(tester.getCenter(find.text('File')));
        await tester.pumpAndSettle();
        await mouse.moveTo(tester.getCenter(find.text('Print')));
        await mouse.up();
        await tester.pumpAndSettle();
        expect(find.text('New'), findsOneWidget);

        await mouse.down(tester.getCenter(find.text('File')));
        await mouse.moveTo(tester.getCenter(find.text('Recent')));
        await tester.pumpAndSettle();
        await mouse.up();
        await tester.pumpAndSettle();
        expect(find.text('Letter'), findsOneWidget);
        expect(_ran, isEmpty);
      },
    );

    testWidgets('a held mouse chooses in a submenu', (tester) async {
      await tester.pumpWidget(_page(openOnPress: true));
      final mouse = await _press(tester, 'File');
      await mouse.moveTo(tester.getCenter(find.text('Recent')));
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(find.text('Letter')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_ran, ['Letter']);
    });

    testWidgets('a press on the row of an open submenu leaves it open', (
      tester,
    ) async {
      await tester.pumpWidget(_page());
      // With the mouse, which opens it as it comes over the row.
      final mouse = await _press(tester, 'File');
      await mouse.up();
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(find.text('Recent')));
      await tester.pumpAndSettle();
      expect(find.text('Letter'), findsOneWidget);
      await mouse.down(tester.getCenter(find.text('Recent')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('Letter'), findsOneWidget);
      await mouse.moveTo(tester.getCenter(find.text('Letter')));
      await mouse.down(tester.getCenter(find.text('Letter')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_ran, ['Letter']);
      await mouse.removePointer();

      // With a finger, which opens it with its first tap.
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      for (var taps = 0; taps < 2; taps++) {
        await tester.tap(find.text('Recent'));
        await tester.pumpAndSettle();
        expect(find.text('Letter'), findsOneWidget);
      }
      await tester.tapAt(const Offset(500, 500));
      await tester.pumpAndSettle();
      expect(find.text('Letter'), findsNothing);
    });

    testWidgets('a command gives the focus back to where it was', (
      tester,
    ) async {
      await tester.pumpWidget(_page(openOnPress: true));
      _field.requestFocus();
      await tester.pump();
      final mouse = await _press(tester, 'Edit');
      expect(_field.hasFocus, isFalse);
      await mouse.moveTo(tester.getCenter(find.text('Undo')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_ran, ['Undo']);
      expect(_field.hasPrimaryFocus, isTrue);
    });

    testWidgets('a finger and the second button open nothing on their way '
        'down', (tester) async {
      await tester.pumpWidget(_page(openOnPress: true));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('File')),
      );
      await tester.pumpAndSettle();
      expect(find.text('New'), findsNothing);
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();

      final second = await tester.startGesture(
        tester.getCenter(find.text('File')),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(find.text('New'), findsNothing);
      await second.up();
    });

    testWidgets('without it a menu opens as the mouse is let go', (
      tester,
    ) async {
      await tester.pumpWidget(_page());
      final mouse = await _press(tester, 'File');
      expect(find.text('New'), findsNothing);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
    });
  });

  testWidgets('consumeOutsideTaps: the press that closes a menu does nothing '
      'else, and one on another menu opens that', (tester) async {
    for (final (consumes, openOnPress) in [
      (false, false),
      (true, false),
      (true, true),
    ]) {
      var beside = 0;
      await tester.pumpWidget(
        _page(
          openOnPress: openOnPress,
          consumeOutsideTaps: consumes,
          onBeside: () => beside++,
        ),
      );
      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        beside = 0;
        await tester.tap(find.text('File'), kind: kind);
        await tester.pumpAndSettle();
        expect(find.text('New'), findsOneWidget);
        await tester.tap(find.text('Beside'), kind: kind, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('New'), findsNothing);
        expect(beside, consumes ? 0 : 1, reason: '$consumes, $kind');
        await tester.tap(find.text('Beside'), kind: kind);
        await tester.pumpAndSettle();
        expect(beside, consumes ? 1 : 2, reason: '$consumes, $kind');
      }
      // A mouse has opened the other menu before it is pressed.
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('New'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(_ran, ['Undo'], reason: '$consumes, $openOnPress');
      _ran.clear();
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('placement says where a menu opens', (tester) async {
    Widget bar(RawPopoverPlacement? placement) {
      const menus = [
        RawMenuEntry(
          label: 'File',
          children: [RawMenuEntry(label: 'New')],
        ),
      ];
      Widget item(_, RawMenuEntry entry, _, _) =>
          SizedBox(width: 60, height: 30, child: Text(entry.label));
      Widget surface(_, _, List<Widget> items) => Column(children: items);
      return harness(
        Align(
          alignment: Alignment.topLeft,
          child: placement == null
              ? RawMenuBar(
                  menus: menus,
                  itemBuilder: item,
                  surfaceBuilder: surface,
                )
              : RawMenuBar(
                  menus: menus,
                  itemBuilder: item,
                  surfaceBuilder: surface,
                  placement: placement,
                ),
        ),
      );
    }

    for (final (placement, at) in [
      (null, const Offset(8, 34)),
      (const RawPopoverPlacement(gap: 0, margin: 0), const Offset(0, 30)),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(bar(placement));
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('New')), at);
    }
  });

  group('accessKey', () {
    testWidgets('Alt with its letter opens a menu, and a letter chooses there', (
      tester,
    ) async {
      await tester.pumpWidget(_page(keys: true));
      _field.requestFocus();
      await tester.pump();
      await _altAnd(tester, LogicalKeyboardKey.keyF);
      expect(_has('New', WidgetState.focused), isTrue);

      // The one that is off isn't chosen, and the submenu has its own letters.
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pumpAndSettle();
      expect(_has('Letter', WidgetState.focused), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();
      expect(_ran, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
      await tester.pumpAndSettle();
      expect(_ran, ['Letter']);
      expect(find.text('New'), findsNothing);
      expect(_field.hasPrimaryFocus, isTrue);
    }, variant: _windows);

    testWidgets('Alt alone or F10 goes to the bar, and back', (tester) async {
      await tester.pumpWidget(_page(keys: true));
      _field.requestFocus();
      await tester.pump();
      for (final key in [LogicalKeyboardKey.altLeft, LogicalKeyboardKey.f10]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(_has('File', WidgetState.focused), isTrue);
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(_field.hasPrimaryFocus, isTrue);
      }

      await _alt(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
      await tester.pumpAndSettle();
      expect(_has('Undo', WidgetState.focused), isTrue);
      // The first Escape closes the menu, the second leaves the bar.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_has('Edit', WidgetState.focused), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_field.hasPrimaryFocus, isTrue);
    }, variant: _windows);

    testWidgets('Alt with a click or another key, and AltGr, go nowhere', (
      tester,
    ) async {
      await tester.pumpWidget(_page(keys: true));
      _field.requestFocus();
      await tester.pump();
      await _altAnd(tester, LogicalKeyboardKey.f4);
      expect(_field.hasPrimaryFocus, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.tapAt(const Offset(500, 500));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(_field.hasPrimaryFocus, isTrue);

      // AltGr with F, as Windows sends it.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altRight);
      await tester.pumpAndSettle();
      expect(find.text('New'), findsNothing);
      expect(_field.hasPrimaryFocus, isTrue);
    }, variant: _windows);

    testWidgets('the letters are shown while Alt is held, and after it while '
        'the focus is in the bar', (tester) async {
      await tester.pumpWidget(_page(keys: true));
      _field.requestFocus();
      await tester.pumpAndSettle();
      expect(_letters, {'File': false, 'Edit': false});
      Future<void> down(LogicalKeyboardKey key) async {
        await tester.sendKeyDownEvent(key);
        await tester.pumpAndSettle();
      }

      Future<void> up(LogicalKeyboardKey key) async {
        await tester.sendKeyUpEvent(key);
        await tester.pumpAndSettle();
      }

      const alt = LogicalKeyboardKey.altLeft;
      await down(alt);
      expect(_letters, {'File': true, 'Edit': true});
      expect(_asked, isTrue);
      // Alt alone goes to the bar: the letters stay, in the menus too.
      await up(alt);
      expect(_letters['Edit'], isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(_letters['New'], isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pumpAndSettle();
      expect(_letters['Letter'], isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
      await tester.pumpAndSettle();
      expect(_field.hasPrimaryFocus, isTrue);
      expect(_letters['File'], isFalse);

      // A second Alt leaves the bar.
      await _alt(tester);
      expect(_letters['File'], isTrue);
      await _alt(tester);
      expect(_letters['File'], isFalse);

      // Alt with another key goes nowhere.
      await down(alt);
      await tester.sendKeyEvent(LogicalKeyboardKey.f4);
      await tester.pumpAndSettle();
      await up(alt);
      expect(_letters['File'], isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.pumpAndSettle();
      expect(_letters['File'], isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_letters['File'], isFalse);
    }, variant: _windows);

    testWidgets('outside of a menu bar there are none', (tester) async {
      await tester.pumpWidget(harness(const _Asks()));
      expect(_asked, isFalse);
    });

    testWidgets('a press, another window and a page over it hide the letters', (
      tester,
    ) async {
      const alt = LogicalKeyboardKey.altLeft;
      await tester.pumpWidget(_page(keys: true));
      _field.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(alt);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(500, 500));
      await tester.pumpAndSettle();
      expect(_letters['File'], isFalse);
      await tester.sendKeyUpEvent(alt);

      await tester.sendKeyDownEvent(alt);
      await tester.pumpAndSettle();
      expect(_letters['File'], isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(_letters['File'], isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.sendKeyUpEvent(alt);
      await tester.pumpAndSettle();
      _field.requestFocus();
      await tester.pumpAndSettle();

      // AltGr types.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altRight);
      await tester.pumpAndSettle();
      expect(_letters['File'], isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      Navigator.of(tester.element(find.text('File'))).push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => const Text('Dialog'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(alt);
      await tester.pumpAndSettle();
      expect(_letters['File'], isFalse);
      await tester.sendKeyUpEvent(alt);
    }, variant: _windows);

    testWidgets('a key that the page uses stays there', (tester) async {
      var used = 0;
      await tester.pumpWidget(
        _page(
          keys: true,
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent ||
                event.logicalKey != LogicalKeyboardKey.keyF) {
              return KeyEventResult.ignored;
            }
            used++;
            return KeyEventResult.handled;
          },
        ),
      );
      _field.requestFocus();
      await tester.pump();
      await _altAnd(tester, LogicalKeyboardKey.keyF);
      expect(used, 1);
      expect(find.text('New'), findsNothing);
      expect(_field.hasPrimaryFocus, isTrue);
    }, variant: _windows);

    testWidgets('a bar under a dialog hears nothing', (tester) async {
      await tester.pumpWidget(_page(keys: true));
      Navigator.of(tester.element(find.text('File'))).push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => const Text('Dialog'),
        ),
      );
      await tester.pumpAndSettle();
      await _altAnd(tester, LogicalKeyboardKey.keyF);
      await _alt(tester);
      expect(find.text('New'), findsNothing);
      expect(_has('File', WidgetState.focused), isFalse);
    }, variant: _windows);

    testWidgets('on a Mac only if the app says so', (tester) async {
      await tester.pumpWidget(_page(keys: true));
      await _altAnd(tester, LogicalKeyboardKey.keyF);
      await _alt(tester);
      expect(find.text('New'), findsNothing);
      expect(_has('File', WidgetState.focused), isFalse);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(_letters['File'], isFalse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);

      await tester.pumpWidget(_page(keys: true, usesAccessKeys: true));
      await _altAnd(tester, LogicalKeyboardKey.keyF);
      expect(find.text('New'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('without a letter Alt does nothing', (tester) async {
      await tester.pumpWidget(_page());
      await _alt(tester);
      await _altAnd(tester, LogicalKeyboardKey.keyF);
      expect(find.text('New'), findsNothing);
      expect(_has('File', WidgetState.focused), isFalse);
    }, variant: _windows);
  });
}
