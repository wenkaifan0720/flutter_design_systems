import 'dart:ui' show SemanticsAction, SemanticsActionEvent;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Back, held, opens a menu of the pages before, as iOS's does on every page (iOS 27.2, five pages deep): the nearest first and the first page
// last, each by its title. Chosen, the page is there in one move. Held .31 s it goes back as if tapped, from .42 s on the menu comes; lifted
// soon the finger leaves it open, and after .2 s over it chooses the row that has come under it.
void main() {
  const titles = ['Walks', 'Heather', 'Moor', null, 'Peak'];
  final nav = GlobalKey<NavigatorState>();

  Widget page(
    BuildContext context,
    int n, {
    bool before = true,
    bool holds = false,
    VoidCallback? asked,
    bool forward = false,
  }) => PopScope(
    canPop: !holds,
    onPopInvokedWithResult: (gone, _) => gone ? null : asked?.call(),
    child: Stack(
      children: [
        ListView(children: [Text('This is page $n')]),
        Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(
            title: titles[n] == null ? null : Text(titles[n]!),
            leading: [
              if (n > 0)
                GlassButtonGroup(
                  items: [
                    GlassBarItem.back(
                      pagesBefore: before,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    if (forward)
                      GlassBarItem(
                        icon: const SizedBox.square(dimension: 20),
                        semanticLabel: 'Forward',
                        onPressed: () {},
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> deep(
    WidgetTester t, {
    int pages = 4,
    bool before = true,
    int? holds,
    VoidCallback? asked,
    GlassDevice? device,
    bool forward = false,
  }) async {
    await ready(t, size: const Size(390, 800));
    await t.pumpWidget(
      GlassApp(
        navigatorKey: nav,
        device: device,
        home: Builder(builder: (context) => page(context, 0)),
      ),
    );
    for (var n = 1; n <= pages; n++) {
      nav.currentState!.push(
        GlassPageRoute<void>(
          builder: (context) => page(
            context,
            n,
            before: before,
            holds: n == holds,
            asked: asked,
            forward: forward,
          ),
        ),
      );
      await t.pumpAndSettle();
    }
  }

  const back = Offset(38, 34);
  Future<void> hold(WidgetTester t, int ms) async {
    final finger = await t.startGesture(back);
    for (var i = 0; i < ms; i += 20) {
      await t.pump(const Duration(milliseconds: 20));
    }
    await finger.up();
    await t.pumpAndSettle();
  }

  List<String> rows(WidgetTester t) {
    final found = [
      for (final name in ['Walks', 'Heather', 'Moor', 'Back'])
        if (find.text(name).evaluate().isNotEmpty)
          (name, t.getCenter(find.text(name).last).dy),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final (name, _) in found) name];
  }

  testWidgets('the nearest page first, one without a title called Back', (
    t,
  ) async {
    await deep(t);
    await hold(t, 500);
    expect(rows(t), ['Back', 'Moor', 'Heather', 'Walks']);
    expect(find.text('This is page 4'), findsOne);
  });

  testWidgets('one chosen, those over it go together', (t) async {
    await deep(t);
    await hold(t, 500);
    await t.tap(find.text('Heather'));
    await t.pump();
    // On their way those between aren't seen.
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 16));
      for (final n in [2, 3]) {
        final words = find.text('This is page $n');
        if (words.evaluate().isEmpty) continue;
        expect(
          t.getTopLeft(words).dx,
          greaterThanOrEqualTo(390),
          reason: 'page $n',
        );
      }
    }
    await t.pumpAndSettle();
    expect(find.text('This is page 1'), findsOne);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(find.text('This is page 0'), findsOne);
  });

  testWidgets('a tap, and a hold of .3 s, go back at once', (t) async {
    await deep(t);
    await t.tapAt(back);
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    expect(t.getTopLeft(find.text('This is page 4')).dx, greaterThan(0));
    await t.pumpAndSettle();
    await hold(t, 300);
    expect(find.text('This is page 2'), findsOne);
    expect(rows(t), ['Moor']);
  });

  testWidgets('held on, the finger chooses what is under it as it lifts', (
    t,
  ) async {
    await deep(t, pages: 3);
    await hold(t, 900);
    expect(find.text('This is page 2'), findsOne);
    expect(rows(t), ['Moor']);
  });

  testWidgets('it goes on to another row without lifting', (t) async {
    await deep(t);
    final finger = await t.startGesture(back);
    await t.pump(const Duration(milliseconds: 420));
    await t.pump(const Duration(milliseconds: 400));
    await finger.moveTo(t.getCenter(find.text('Walks')));
    await t.pump(const Duration(milliseconds: 100));
    await finger.up();
    await t.pumpAndSettle();
    expect(find.text('This is page 0'), findsOne);
  });

  testWidgets('a page that asks before it is left is the last, and asks', (
    t,
  ) async {
    var asked = 0;
    await deep(t, holds: 2, asked: () => asked++);
    await hold(t, 500);
    await t.tap(find.text('Walks'));
    await t.pumpAndSettle();
    expect(find.text('This is page 2'), findsOne);
    expect(asked, 1);
  });

  testWidgets('none where Back does something else', (t) async {
    await deep(t, before: false);
    await hold(t, 500);
    expect(find.text('This is page 3'), findsOne);
  });

  testWidgets(
    'with a Mac\'s design a mouse that is held, or its second button',
    (t) async {
      await deep(t, device: GlassDevice.desktop);
      final button = find.descendant(
        of: find.byType(GlassNavigationBar).last,
        matching: find.byType(GlassButtonGroup),
      );
      Future<void> press(int buttons, int ms) async {
        final mouse = await t.startGesture(
          t.getCenter(button),
          kind: PointerDeviceKind.mouse,
          buttons: buttons,
        );
        await t.pump();
        await t.pump(Duration(milliseconds: ms));
        await mouse.up();
        await t.pumpAndSettle();
      }

      await press(kPrimaryButton, 600);
      expect(rows(t), ['Back', 'Moor', 'Heather', 'Walks']);
      await t.tap(find.text('Moor'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(find.text('This is page 2'), findsOne);
      await press(kSecondaryButton, 50);
      await t.tap(find.text('Walks'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(find.text('This is page 0'), findsOne);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  testWidgets('with a Mac\'s design a click goes back at once', (t) async {
    await deep(t, pages: 2, device: GlassDevice.desktop);
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavigationBar).last,
        matching: find.byType(GlassButtonGroup),
      ),
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(find.text('This is page 1'), findsOne);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));

  testWidgets('a screen reader can hold it', (t) async {
    final reader = t.ensureSemantics();
    await deep(t, pages: 2);
    final node = t.semantics.find(find.bySemanticsLabel('Heather, Back'));
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.longPress),
      isTrue,
    );
    t.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.longPress,
        viewId: t.view.viewId,
        nodeId: node.id,
      ),
    );
    await t.pumpAndSettle();
    // Over them the page's own title.
    expect(rows(t), ['Moor', 'Heather', 'Walks']);
    reader.dispose();
  });

  testWidgets(
    'beside Forward in one group Back alone has the menu, with a Mac\'s design too',
    (t) async {
      await deep(t, device: GlassDevice.desktop, forward: true);
      Future<void> press(String name) async {
        final mouse = await t.startGesture(
          t.getCenter(find.bySemanticsLabel(RegExp(name)).last),
          kind: PointerDeviceKind.mouse,
        );
        await t.pump();
        await t.pump(const Duration(milliseconds: 700));
        await mouse.up();
        await t.pumpAndSettle();
      }

      await press('Forward');
      expect(rows(t), isEmpty);
      await press('Back');
      expect(rows(t), ['Back', 'Moor', 'Heather', 'Walks']);
      expect(find.text('This is page 4'), findsOne);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  // VoiceOver has no long press.
  testWidgets('a screen reader has it among the actions of Back', (t) async {
    final reader = t.ensureSemantics();
    await deep(t, pages: 2);
    t.semantics.customAction(
      find.semantics.byLabel('Heather, Back'),
      const CustomSemanticsAction(label: 'Show menu'),
    );
    await t.pumpAndSettle();
    expect(rows(t), ['Moor', 'Heather', 'Walks']);
    reader.dispose();
  });
}
