import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What opens a menu for a mouse or a trackpad on an iPad: its press, not its click. On an iPad (iPadOS 27.0, a trackpad) the menu of a button was
// open 68 ms after the press and 45 before the button was let go, the menu of the second button 7 ms after the press. The second button opens
// the menu of a button too, also of one whose click does something else, and that isn't done then.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  List<GlassMenuItem> rows() => [
    for (final name in ['Copy', 'Share', 'Move'])
      GlassMenuItem(label: name, onPressed: () => ran.add(name)),
  ];

  Future<void> show(WidgetTester t, Widget child) async {
    await ready(t, size: const Size(834, 1210));
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: GlassSizes.touch(
          child: Align(alignment: const Alignment(0, -.5), child: child),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<TestGesture> press(
    WidgetTester t,
    Finder on, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
    int buttons = kPrimaryButton,
  }) async {
    final pointer = await t.startGesture(
      t.getCenter(on),
      kind: kind,
      buttons: buttons,
    );
    // Less than a finger has to rest there.
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    return pointer;
  }

  Finder opener(String name) => find.byKey(ValueKey(name));
  Widget face(String name) =>
      SizedBox(key: ValueKey(name), width: 60, height: 44);

  final buttons = <String, (Widget Function(), Finder, int)>{
    "a menu's button": (
      () => GlassMenu(
        semanticLabel: 'More',
        items: rows(),
        child: face('button'),
      ),
      opener('button'),
      kPrimaryButton,
    ),
    "a bar's menu button": (
      () => GlassButtonGroup(
        items: [
          GlassBarItem(
            icon: face('add'),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
          GlassBarItem.menu(
            icon: face('more'),
            semanticLabel: 'More',
            menu: rows(),
          ),
        ],
      ),
      opener('more'),
      kPrimaryButton,
    ),
    "a menu's button (the second button)": (
      () => GlassMenu(
        semanticLabel: 'More',
        items: rows(),
        child: face('button'),
      ),
      opener('button'),
      kSecondaryButton,
    ),
    "a bar's menu button (the second button)": (
      () => GlassButtonGroup(
        items: [
          GlassBarItem(
            icon: face('add'),
            semanticLabel: 'Add',
            onPressed: () => ran.add('added'),
          ),
          GlassBarItem.menu(
            icon: face('more'),
            semanticLabel: 'More',
            menu: rows(),
          ),
        ],
      ),
      opener('more'),
      kSecondaryButton,
    ),
    "a split button's words (the second button)": (
      () => GlassSplitButton(
        label: const Text('Send'),
        onPressed: () => ran.add('sent'),
        items: rows(),
      ),
      find.text('Send'),
      kSecondaryButton,
    ),
    'what has a context menu, by the second button': (
      () => GlassContextMenu(
        items: rows(),
        child: GestureDetector(
          onTap: () => ran.add('tapped'),
          child: const ColoredBox(
            key: ValueKey('card'),
            color: Color(0xFF888888),
            child: SizedBox(width: 200, height: 100),
          ),
        ),
      ),
      opener('card'),
      kSecondaryButton,
    ),
  };

  for (final MapEntry(key: name, value: (build, on, button))
      in buttons.entries) {
    testWidgets(
      'a mouse opens a menu as it presses $name, and a click leaves it',
      (t) async {
        await show(t, build());
        final mouse = await press(t, on, buttons: button);
        expect(find.text('Share'), findsOneWidget, reason: 'while it is down');
        await mouse.up();
        await t.pumpAndSettle();
        expect(find.text('Share'), findsOneWidget, reason: 'after the click');
        expect(ran, isEmpty);
      },
    );

    testWidgets('pressed on $name and let go on a row, that is chosen', (
      t,
    ) async {
      await show(t, build());
      final mouse = await press(t, on, buttons: button);
      await t.pumpAndSettle();
      await mouse.moveTo(t.getCenter(find.text('Share')));
      await t.pump(const Duration(milliseconds: 100));
      expect(ran, isEmpty);
      await mouse.up();
      await t.pumpAndSettle();
      expect(ran, ['Share']);
      expect(find.text('Share'), findsNothing);
    });

    testWidgets('pressed on $name and let go beside the rows, it stays open', (
      t,
    ) async {
      await show(t, build());
      final mouse = await press(t, on, buttons: button);
      await t.pumpAndSettle();
      await mouse.moveTo(const Offset(30, 1150));
      await t.pump(const Duration(milliseconds: 100));
      await mouse.up();
      await t.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget);
      expect(ran, isEmpty);
    });
  }

  testWidgets("a finger's tap opens it as it is let go, as before", (t) async {
    await show(
      t,
      GlassMenu(semanticLabel: 'More', items: rows(), child: face('button')),
    );
    final finger = await press(
      t,
      opener('button'),
      kind: PointerDeviceKind.touch,
    );
    expect(find.text('Share'), findsNothing);
    await finger.up();
    await t.pumpAndSettle();
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets('the first button on what has a context menu is its own', (
    t,
  ) async {
    await show(t, buttons.values.last.$1());
    await t.tap(opener('card'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(ran, ['tapped']);
    expect(find.text('Share'), findsNothing);
  });

  testWidgets(
    'on what has a context menu the second button opens the menu of the button '
    'it is on, and the context menu where that button has none',
    (t) async {
      await show(
        t,
        GlassContextMenu(
          items: [GlassMenuItem(label: 'Outer', onPressed: () {})],
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: face('add'),
                  semanticLabel: 'Add',
                  onPressed: () => ran.add('added'),
                ),
                GlassBarItem.menu(
                  icon: face('more'),
                  semanticLabel: 'More',
                  menu: rows(),
                ),
              ],
            ),
          ),
        ),
      );
      for (final (on, its, other) in [
        ('more', 'Share', 'Outer'),
        ('add', 'Outer', 'Share'),
      ]) {
        final mouse = await press(t, opener(on), buttons: kSecondaryButton);
        await mouse.up();
        await t.pumpAndSettle();
        expect(find.text(its), findsOneWidget);
        expect(find.text(other), findsNothing);
        await t.tapAt(const Offset(30, 1150));
        await t.pumpAndSettle();
      }
      expect(ran, isEmpty);
    },
  );

  testWidgets(
    "a long click on what has a context menu opens it as a finger's hold does",
    (t) async {
      await show(t, buttons.values.last.$1());
      final mouse = await press(t, opener('card'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Share'), findsNothing, reason: 'after .5 s');
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(find.text('Share'), findsOneWidget, reason: 'after 1.1 s');
      await mouse.up();
      await t.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget, reason: 'let go');
      expect(ran, isEmpty);
    },
  );

  testWidgets('a long click goes on to a row and chooses it', (t) async {
    await show(t, buttons.values.last.$1());
    final mouse = await press(t, opener('card'));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    await mouse.moveTo(t.getCenter(find.text('Move')));
    await t.pump(const Duration(milliseconds: 100));
    await mouse.up();
    await t.pumpAndSettle();
    expect(ran, ['Move']);
  });

  testWidgets("with a Mac's sizes a long click is a click", (t) async {
    await show(t, GlassSizes.desktop(child: buttons.values.last.$1()));
    final mouse = await press(t, opener('card'));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(find.text('Share'), findsNothing);
    await mouse.up();
    await t.pumpAndSettle();
    expect(ran, ['tapped']);
    expect(find.text('Share'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('of two context menus one in the other the inner one opens', (
    t,
  ) async {
    await show(
      t,
      GlassContextMenu(
        items: [GlassMenuItem(label: 'Outer', onPressed: () {})],
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: buttons.values.last.$1(),
        ),
      ),
    );
    final mouse = await press(t, opener('card'), buttons: kSecondaryButton);
    await mouse.up();
    await t.pumpAndSettle();
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Outer'), findsNothing);
  });
}
