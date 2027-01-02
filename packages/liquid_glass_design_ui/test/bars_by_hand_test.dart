import 'dart:async' show unawaited;

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A bar with Back and a popover, segments, a choice of actions and a tab bar on one page, by the mouse and the keys, with a Mac's sizes and an
// iPad's: what each does, side by side.
void main() {
  SceneBinding.instance;
  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(1100, 800));
    final told = <String>[], scroll = ScrollController();
    addTearDown(scroll.dispose);
    var view = 'Day', tab = 0, about = false, asks = false;
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: StatefulBuilder(
          builder: (context, set) => Stack(
            children: [
              GlassBarRoom(
                bar: GlassNavigationBar(
                  controller: scroll,
                  title: const Text('Plan'),
                  leading: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem.back(onPressed: () => told.add('Back')),
                      ],
                    ),
                  ],
                  trailing: [
                    GlassPopover(
                      open: about,
                      onOpenChanged: (on) => set(() => about = on),
                      semanticLabel: 'About',
                      content: (context) => Padding(
                        padding: const EdgeInsets.all(20),
                        child: GlassButton(
                          onPressed: () => told.add('More'),
                          child: const Text('More'),
                        ),
                      ),
                      child: GlassButton(
                        onPressed: () => set(() => about = !about),
                        child: const Text('About'),
                      ),
                    ),
                  ],
                ),
                builder: (context, top) => ListView(
                  controller: scroll,
                  padding: EdgeInsets.only(top: top + 20, left: 20, right: 300),
                  children: [
                    GlassSegmentedControl<String>(
                      value: view,
                      onChanged: (v) {
                        told.add(v);
                        set(() => view = v);
                      },
                      children: const {
                        'Day': Text('Day'),
                        'Week': Text('Week'),
                        'Month': Text('Month'),
                      },
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlassConfirmationDialog(
                        open: asks,
                        onOpenChanged: (on) => set(() => asks = on),
                        title: 'Delete this plan?',
                        actions: [
                          GlassAlertAction(
                            label: 'Delete Plan',
                            isDestructiveAction: true,
                            onPressed: () => told.add('deleted'),
                          ),
                          GlassAlertAction(
                            label: 'Archive',
                            onPressed: () => told.add('archived'),
                          ),
                        ],
                        child: GlassButton(
                          onPressed: () => set(() => asks = true),
                          child: const Text('Delete'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2000),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: GlassTabBar(
                  index: tab,
                  onChanged: (i) => set(() => tab = i),
                  onChosenAgain: () => told.add('again'),
                  tabs: const [
                    GlassTab(label: 'Today'),
                    GlassTab(label: 'Plans'),
                    GlassTab(label: 'People'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    Future<void> key(LogicalKeyboardKey key, [LogicalKeyboardKey? held]) async {
      if (held != null) await t.sendKeyDownEvent(held);
      await t.sendKeyEvent(key);
      if (held != null) await t.sendKeyUpEvent(held);
      await t.pumpAndSettle();
    }

    bool within<W extends Widget>() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<W>() !=
        null;
    Future<void> tabTo(bool Function() there) async {
      for (var i = 0; i < 30 && !there(); i++) {
        await key(LogicalKeyboardKey.tab);
      }
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1099, 400));
    Future<void> down(Offset at) async {
      await mouse.moveTo(at);
      await t.pump();
      await mouse.down(at);
      await t.pump(const Duration(milliseconds: 60));
    }

    Future<void> click(Offset at) async {
      await down(at);
      await mouse.up();
      await t.pumpAndSettle();
    }

    List<String> said() {
      final all = [...told];
      told.clear();
      return all;
    }

    Offset at(String words) => t.getCenter(find.text(words).first);

    // The bar.
    final back = t.getCenter(find.byType(GlassButtonGroup));
    await click(back);
    got['a click on Back'] = said();
    await key(LogicalKeyboardKey.bracketLeft, LogicalKeyboardKey.metaLeft);
    got['Command-['] = said();
    await tabTo(() => within<GlassButtonGroup>());
    await key(LogicalKeyboardKey.space);
    got['Tab to Back, and Space'] = said();
    await click(at('About'));
    got['a click opens the popover'] = about;
    await click(at('Week'));
    got['a click on a segment beside it'] = '$about, ${said()}';
    await tabTo(() => within<GlassPopover>());
    await key(LogicalKeyboardKey.space);
    got['Space opens it'] = about;
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.enter);
    got['Tab goes into it, Return presses'] = said();
    await key(LogicalKeyboardKey.escape);
    got['Escape closes it'] = !about;
    await t.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(550, 20),
        scrollDelta: Offset(0, 90),
      ),
    );
    await t.pumpAndSettle();
    got['a wheel over the bar scrolls the page by'] = scroll.offset;
    scroll.jumpTo(0);
    await t.pumpAndSettle();

    // Segments.
    view = 'Day';
    await down(at('Month'));
    await t.pump(const Duration(seconds: 1));
    got['held for a second'] = said();
    await mouse.up();
    await t.pumpAndSettle();
    got['and let go'] = said();
    await down(at('Day'));
    await mouse.moveTo(at('Day') + const Offset(0, 200));
    await mouse.up();
    await t.pumpAndSettle();
    got['pressed and let go far below'] = said();
    await click(at('Week'));
    await click(at('Week'));
    got['twice on one'] = said();
    await tabTo(() => within<GlassSegmentedControl<String>>());
    await key(LogicalKeyboardKey.arrowRight);
    await key(LogicalKeyboardKey.arrowRight);
    got['Right, and once more at the end'] = said();

    // A choice of actions.
    await tabTo(() => within<GlassConfirmationDialog>());
    await key(LogicalKeyboardKey.space);
    got['Space asks'] = asks;
    await key(LogicalKeyboardKey.enter);
    got['Return at once'] = '$asks, ${said()}';
    if (!asks) await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.arrowDown);
    await key(LogicalKeyboardKey.enter);
    got['Down and Return'] = '$asks, ${said()}';
    if (!asks) await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.space);
    got['Tab and Space'] = '$asks, ${said()}';
    if (!asks) await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.escape);
    got['Escape'] = '$asks, ${said()}';

    // A sheet.
    final page = t.element(find.text('Day').first);
    unawaited(
      showGlassSheet<void>(
        page,
        builder: (context) => Column(
          children: [
            const GlassTextField(autofocus: true),
            GlassButton(
              isDefaultAction: true,
              onPressed: () => told.add('done'),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    await key(LogicalKeyboardKey.enter);
    got['Return in a sheet'] = said();
    await key(LogicalKeyboardKey.escape);
    got['Escape leaves it open'] = find.text('Done').evaluate().isNotEmpty;

    // The tab bar.
    await click(at('Plans'));
    got['a click on a tab'] = tab;
    await click(at('Plans'));
    got['and on it again'] = said();
    await down(at('Plans'));
    for (var i = 1; i <= 10; i++) {
      await mouse.moveTo(Offset.lerp(at('Plans'), at('People'), i / 10)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    await mouse.up();
    await t.pumpAndSettle();
    got['pressed on one and let go on the next'] = tab;
    await tabTo(() => within<GlassTabBar>());
    await key(LogicalKeyboardKey.home);
    await key(LogicalKeyboardKey.arrowRight);
    got['Tab, Home and Right'] = tab;
    await key(LogicalKeyboardKey.enter);
    got['and Return there'] = said();
    await key(LogicalKeyboardKey.digit1, LogicalKeyboardKey.metaLeft);
    got['Command-1'] = tab;
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      'a click on Back': ['Back'],
      'Command-[': <String>[],
      'Tab to Back, and Space': ['Back'],
      'a click opens the popover': true,
      // It closes the one and chooses the other.
      'a click on a segment beside it': 'false, [Week]',
      'Space opens it': true,
      'Tab goes into it, Return presses': ['More'],
      'Escape closes it': true,
      'a wheel over the bar scrolls the page by': 0.0,
      'held for a second': <String>[],
      'and let go': ['Month'],
      'pressed and let go far below': <String>[],
      'twice on one': ['Week'],
      'Right, and once more at the end': ['Month', 'Day'],
      'Space asks': true,
      // The first answer that isn't red, wherever the keyboard is, as SwiftUI's; the arrows go to none.
      'Return at once': 'false, [archived]',
      'Down and Return': 'false, [archived]',
      'Tab and Space': 'false, [deleted]',
      'Escape': 'false, []',
      'Return in a sheet': ['done'],
      'Escape leaves it open': false,
      'a click on a tab': 1,
      'and on it again': ['again'],
      'pressed on one and let go on the next': 2,
      'Tab, Home and Right': 1,
      'and Return there': ['again'],
      'Command-1': 1,
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'a click on Back': ['Back'],
      'Command-[': <String>[],
      'Tab to Back, and Space': ['Back'],
      'a click opens the popover': true,
      // It closes the popover and nothing else.
      'a click on a segment beside it': 'false, []',
      'Space opens it': true,
      'Tab goes into it, Return presses': ['More'],
      'Escape closes it': true,
      'a wheel over the bar scrolls the page by': 0.0,
      'held for a second': <String>[],
      'and let go': ['Month'],
      'pressed and let go far below': ['Day'],
      'twice on one': ['Week'],
      'Right, and once more at the end': ['Month', 'Day'],
      'Space asks': true,
      // It starts on the first that isn't red: ours on purpose.
      'Return at once': 'false, [archived]',
      'Down and Return': 'false, [archived]',
      'Tab and Space': 'false, [deleted]',
      'Escape': 'false, []',
      'Return in a sheet': ['done'],
      'Escape leaves it open': false,
      'a click on a tab': 1,
      'and on it again': ['again'],
      'pressed on one and let go on the next': 2,
      'Tab, Home and Right': 1,
      'and Return there': ['again'],
      'Command-1': 1,
    }),
  );
}
