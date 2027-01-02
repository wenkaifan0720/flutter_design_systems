import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A sidebar, a list, a page and an inspector beside one another, by the mouse, the trackpad and the keys, with a Mac's sizes and an iPad's: what each
// does, side by side.
void main() {
  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(1280, 480));
    final scrolls = {
      for (final name in ['list', 'page', 'inspector'])
        name: ScrollController(),
    };
    addTearDown(() => [for (final s in scrolls.values) s.dispose()]);
    var place = 0, inspects = true;
    Widget rows(String name) => ListView(
      controller: scrolls[name],
      padding: const EdgeInsets.only(top: 80),
      children: [
        for (var i = 0; i < 60; i++)
          SizedBox(height: 44, child: Text('$name $i')),
      ],
    );
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: StatefulBuilder(
          builder: (context, set) => GlassSplitView(
            sidebar: GlassSidebar<int>(
              title: const Text('Places'),
              value: place,
              onChanged: (v) => set(() => place = v),
              sections: [
                GlassSidebarSection(
                  items: [
                    for (final (i, name) in ['Coast', 'Hills', 'Lakes'].indexed)
                      GlassSidebarItem(
                        value: i,
                        icon: const SizedBox.square(dimension: 16),
                        label: Text(name),
                      ),
                  ],
                ),
              ],
            ),
            // Show Sidebar stands in the list's bar with an iPad's sizes.
            content: Stack(
              children: [
                rows('list'),
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: GlassNavigationBar(title: Text('All')),
                ),
              ],
            ),
            detail: GlassInspector(
              open: inspects,
              onOpenChanged: (on) => set(() => inspects = on),
              inspector: rows('inspector'),
              child: Stack(
                children: [
                  rows('page'),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      title: Text('Place $place'),
                      trailing: [
                        GlassButtonGroup(
                          items: [
                            GlassBarItem(
                              icon: const SizedBox.square(dimension: 20),
                              semanticLabel: 'Share',
                              onPressed: () {},
                            ),
                            GlassBarItem(
                              icon: const SizedBox.square(dimension: 20),
                              semanticLabel: 'Inspector',
                              onPressed: () => set(() => inspects = !inspects),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    Offset at(String words) => t.getCenter(find.text(words).first);
    Future<void> key(
      LogicalKeyboardKey key, [
      List<LogicalKeyboardKey> held = const [],
    ]) async {
      for (final k in held) {
        await t.sendKeyDownEvent(k);
      }
      await t.sendKeyEvent(key);
      for (final k in held) {
        await t.sendKeyUpEvent(k);
      }
      await t.pumpAndSettle();
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(700, 470));
    Future<void> click(Offset at) async {
      await mouse.moveTo(at);
      await t.pump();
      await mouse.down(at);
      await t.pump(const Duration(milliseconds: 60));
      await mouse.up();
      await t.pumpAndSettle();
    }

    String moved() => [
      for (final MapEntry(:key, :value) in scrolls.entries)
        if (value.offset != 0) key,
    ].join(', ');
    Future<void> rest() async {
      for (final s in scrolls.values) {
        s.jumpTo(0);
      }
      await t.pumpAndSettle();
    }

    got['columns from the start'] = [
      for (final words in ['Coast', 'list 2', 'page 2', 'inspector 2'])
        find.text(words).hitTestable().evaluate().isNotEmpty,
    ].join(', ');
    for (final name in scrolls.keys) {
      await t.sendEventToBinding(
        PointerScrollEvent(
          position: at('$name 2'),
          scrollDelta: const Offset(0, 120),
        ),
      );
      await t.pumpAndSettle();
      got['a wheel over the $name moves'] = moved();
      await rest();
    }
    final pad = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await pad.panZoomStart(at('inspector 2'));
    for (var i = 1; i <= 6; i++) {
      await pad.panZoomUpdate(
        at('inspector 2'),
        pan: Offset(0, -20.0 * i),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await pad.panZoomEnd(timeStamp: const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    got['two fingers over the inspector move'] = moved();
    await rest();

    // Pulled past its top by two fingers, a list gives and comes back.
    await pad.panZoomStart(at('page 2'));
    for (var i = 1; i <= 6; i++) {
      await pad.panZoomUpdate(
        at('page 2'),
        pan: Offset(0, 20.0 * i),
        timeStamp: Duration(seconds: 1, milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    got['pulled down by 120 at its top, the page gives'] =
        switch (scrolls['page']!.offset) {
          < -20 => 'much',
          < -5 => 'a little',
          _ => 'nothing',
        };
    await pad.panZoomEnd(timeStamp: const Duration(milliseconds: 1300));
    await t.pumpAndSettle();
    got['and comes back'] = scrolls['page']!.offset;
    await t.sendEventToBinding(
      PointerScrollEvent(
        position: at('page 2'),
        scrollDelta: const Offset(0, -120),
      ),
    );
    await t.pump();
    got['a wheel at its top'] = scrolls['page']!.offset;
    await t.pumpAndSettle();

    Future<String> named(String words) async {
      await t.pump(const Duration(milliseconds: 1200));
      await t.pumpAndSettle();
      return [
        for (final name in ['Share', 'Inspector'])
          if (find.text(name).evaluate().isNotEmpty) name,
      ].join(', ');
    }

    await mouse.moveTo(t.getCenter(find.bySemanticsLabel('Share').first));
    await t.pump();
    got['a name after a second'] = await named('Share');
    await mouse.moveTo(t.getCenter(find.bySemanticsLabel('Inspector').first));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    got['.2 s after going on to the next'] = [
      for (final name in ['Share', 'Inspector'])
        if (find.text(name).evaluate().isNotEmpty) name,
    ].join(', ');

    Future<void> press(String name) async {
      final it = find.bySemanticsLabel(name).hitTestable();
      if (it.evaluate().isEmpty) {
        got['no $name'] = true;
        return;
      }
      await click(t.getCenter(it.first));
    }

    bool there(String words) =>
        find.text(words).hitTestable().evaluate().isNotEmpty;
    await press('Inspector');
    got['its button puts the inspector away'] = !there('inspector 2');
    await press('Inspector');
    got['and brings it back'] = there('inspector 2');
    await key(LogicalKeyboardKey.keyI, const [
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.altLeft,
    ]);
    got['Option-Command-I leaves it'] = there('inspector 2');
    await press('Hide Sidebar');
    got['Hide Sidebar leaves'] = [
      for (final words in ['Coast', 'list 2', 'page 2', 'inspector 2'])
        there(words),
    ].join(', ');
    await press('Show Sidebar');
    got['Show Sidebar'] = there('Coast');
    await key(LogicalKeyboardKey.keyS, const [
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.altLeft,
    ]);
    got['Option-Command-S leaves it'] = there('Coast');
    await click(at('Hills'));
    got['a click on a place'] = place;
    await key(LogicalKeyboardKey.arrowDown);
    got['and Down'] = place;
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      'columns from the start': 'true, true, true, true',
      'a wheel over the list moves': 'list',
      'a wheel over the page moves': 'page',
      'a wheel over the inspector moves': 'inspector',
      'two fingers over the inspector move': 'inspector',
      'pulled down by 120 at its top, the page gives': 'a little',
      'and comes back': 0.0,
      'a wheel at its top': 0.0,
      'a name after a second': 'Share',
      '.2 s after going on to the next': 'Inspector',
      'its button puts the inspector away': true,
      'and brings it back': true,
      // The app's keys.
      'Option-Command-I leaves it': true,
      'Hide Sidebar leaves': 'false, true, true, true',
      'Show Sidebar': true,
      'Option-Command-S leaves it': true,
      'a click on a place': 1,
      'and Down': 2,
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'columns from the start': 'true, true, true, true',
      'a wheel over the list moves': 'list',
      'a wheel over the page moves': 'page',
      'a wheel over the inspector moves': 'inspector',
      'two fingers over the inspector move': 'inspector',
      'pulled down by 120 at its top, the page gives': 'much',
      'and comes back': 0.0,
      'a wheel at its top': 0.0,
      'a name after a second': '',
      '.2 s after going on to the next': '',
      'its button puts the inspector away': true,
      'and brings it back': true,
      // The app's keys.
      'Option-Command-I leaves it': true,
      'Hide Sidebar leaves': 'false, true, true, true',
      'Show Sidebar': true,
      'Option-Command-S leaves it': true,
      'a click on a place': 1,
      'and Down': 2,
    }),
  );
}
