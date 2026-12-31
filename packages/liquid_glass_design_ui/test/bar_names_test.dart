import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tooltip.dart' show TipPlate;

import 'scene.dart';

// A Mac's toolbar names a button without words to a pointer that rests on it. One with words says it already.
void main() {
  late List<String> did;
  setUp(() => did = []);

  const share = Icon(IconData(0x41), key: Key('share'));
  Future<void> show(
    WidgetTester t, {
    bool desktop = true,
    List<GlassBarItem>? items,
  }) async {
    await ready(t, size: const Size(900, 500));
    final group = Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: GlassButtonGroup(
          items:
              items ??
              [
                GlassBarItem(
                  icon: share,
                  semanticLabel: 'Share',
                  onPressed: () => did.add('share'),
                ),
              ],
        ),
      ),
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: desktop ? GlassSizes.desktop(child: group) : group,
      ),
    );
    await t.pump();
  }

  Finder plate() => find.byType(TipPlate);
  Finder says(String name) =>
      find.descendant(of: plate(), matching: find.text(name));

  Future<TestGesture> rest(
    WidgetTester t,
    Finder on, {
    Duration long = const Duration(milliseconds: 1100),
  }) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(800, 400));
    await t.pump();
    await mouse.moveTo(t.getCenter(on));
    await t.pump(long);
    await t.pump(const Duration(milliseconds: 200));
    return mouse;
  }

  testWidgets('one with an icon alone shows its name after a second, and '
      'loses it as the pointer goes', (t) async {
    await show(t);
    final mouse = await rest(
      t,
      find.byKey(const Key('share')),
      long: const Duration(milliseconds: 700),
    );
    expect(plate(), findsNothing);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 200));
    expect(says('Share'), findsOneWidget);
    await mouse.moveTo(const Offset(800, 400));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(plate(), findsNothing);
  });

  testWidgets('a press takes it away, and the button does what it does', (
    t,
  ) async {
    await show(t);
    final mouse = await rest(t, find.byKey(const Key('share')));
    expect(says('Share'), findsOneWidget);
    await mouse.down(t.getCenter(find.byKey(const Key('share'))));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(plate(), findsNothing);
    await mouse.up();
    await t.pump(const Duration(seconds: 2));
    expect(did, ['share']);
    expect(plate(), findsNothing, reason: 'the pointer has not left it since');
  });

  testWidgets('one with words shows none', (t) async {
    await show(
      t,
      items: [
        GlassBarItem(
          icon: share,
          label: const Text('Share'),
          semanticLabel: 'Share this',
          onPressed: () {},
        ),
      ],
    );
    await rest(t, find.byKey(const Key('share')));
    expect(plate(), findsNothing);
  });

  testWidgets('without the sizes of a Mac there is none', (t) async {
    await show(t, desktop: false);
    await rest(t, find.byKey(const Key('share')));
    expect(plate(), findsNothing);
  });

  testWidgets('one that is off shows none, and shows it once it is on', (
    t,
  ) async {
    GlassBarItem item(bool on) => GlassBarItem(
      icon: share,
      semanticLabel: 'Share',
      onPressed: on ? () {} : null,
    );
    await show(t, items: [item(false)]);
    final mouse = await rest(t, find.byKey(const Key('share')));
    expect(plate(), findsNothing);
    await mouse.moveTo(const Offset(800, 400));
    await show(t, items: [item(true)]);
    await mouse.moveTo(t.getCenter(find.byKey(const Key('share'))));
    await t.pump(const Duration(milliseconds: 1100));
    await t.pump(const Duration(milliseconds: 200));
    expect(says('Share'), findsOneWidget);
  });

  testWidgets('neither a finger nor the keys show it', (t) async {
    await show(t);
    final finger = await t.startGesture(
      t.getCenter(find.byKey(const Key('share'))),
    );
    await t.pump(const Duration(milliseconds: 1500));
    expect(plate(), findsNothing);
    await finger.up();
    await t.pump(const Duration(seconds: 1));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump(const Duration(milliseconds: 1500));
    expect(plate(), findsNothing);
  });

  testWidgets('a menu that is open has no name over it', (t) async {
    await show(
      t,
      items: [
        GlassBarItem.menu(
          icon: share,
          semanticLabel: 'More',
          menu: [GlassMenuItem(label: 'Rename', onPressed: () {})],
        ),
      ],
    );
    final at = t.getCenter(find.byKey(const Key('share')));
    final mouse = await rest(t, find.byKey(const Key('share')));
    expect(says('More'), findsOneWidget);
    await mouse.down(at);
    await t.pump(const Duration(milliseconds: 60));
    await mouse.up();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Rename'), findsOneWidget);
    expect(plate(), findsNothing);
    await mouse.moveTo(const Offset(800, 400));
    await t.pump(const Duration(milliseconds: 100));
    await mouse.moveTo(at);
    await t.pump(const Duration(milliseconds: 1500));
    expect(find.text('Rename'), findsOneWidget);
    expect(plate(), findsNothing, reason: 'back on it with the menu open');
  });

  testWidgets('Back shows its word alone, and says where it goes', (t) async {
    final reader = t.ensureSemantics(), nav = GlobalKey<NavigatorState>();
    await ready(t, size: const Size(900, 500));
    Widget page(String title, {VoidCallback? back}) => GlassSizes.desktop(
      child: Align(
        alignment: Alignment.topCenter,
        child: GlassNavigationBar(
          title: Text(title),
          leading: [
            if (back != null)
              GlassButtonGroup(items: [GlassBarItem.back(onPressed: back)]),
          ],
        ),
      ),
    );
    await t.pumpWidget(GlassApp(navigatorKey: nav, home: page('Letters')));
    nav.currentState!.push(
      GlassPageRoute<void>(builder: (_) => page('To Ada', back: () {})),
    );
    await t.pumpAndSettle();
    final back = find.bySemanticsLabel('Letters, Back');
    expect(back, findsOne);
    await rest(t, back);
    expect(says('Back'), findsOne);
    reader.dispose();
  });

  testWidgets('a screen reader hears the name once', (t) async {
    final reader = t.ensureSemantics();
    await show(t);
    final node = t.getSemantics(find.byKey(const Key('share')));
    expect(node.label, 'Share');
    expect(node.tooltip, isEmpty);
    reader.dispose();
  });

  testWidgets('the sidebar\'s own button has its name too', (t) async {
    await ready(t, size: const Size(1200, 700));
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: GlassSizes.desktop(
          child: GlassSplitView(
            sidebar: GlassSidebar<int>(
              title: const Text('Files'),
              value: 0,
              onChanged: (_) {},
              sections: const [
                GlassSidebarSection(
                  items: [
                    GlassSidebarItem(value: 0, icon: share, label: Text('All')),
                  ],
                ),
              ],
            ),
            detail: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    await rest(t, find.bySemanticsLabel('Hide Sidebar'));
    expect(says('Hide Sidebar'), findsOneWidget);
  });
}
