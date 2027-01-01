import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A button that does one thing when it is tapped and has a menu for the rest: GlassMenu.onPressed, and GlassBarItem.menu's. Measured on iOS
// 27.2, SwiftUI's Menu with a primaryAction: lifted after .25 s it acts, held .63 s its menu is open, and the finger goes on to a row.
void main() {
  late List<String> did;
  setUp(() => did = []);

  List<GlassMenuItem> items() => [
    for (final name in ['New List', 'New Folder'])
      GlassMenuItem(label: name, onPressed: () => did.add(name)),
  ];
  const note = Key('note');
  Widget button({bool rows = true}) => GlassMenu(
    semanticLabel: 'New Note',
    onPressed: () => did.add('New Note'),
    items: rows ? items() : const [],
    child: const SizedBox.square(key: note, dimension: 48),
  );
  Widget group() => GlassButtonGroup(
    items: [
      GlassBarItem(
        icon: const SizedBox.square(key: Key('share'), dimension: 20),
        semanticLabel: 'Share',
        onPressed: () => did.add('Share'),
      ),
      GlassBarItem.menu(
        icon: const SizedBox.square(key: note, dimension: 20),
        semanticLabel: 'New Note',
        onPressed: () => did.add('New Note'),
        menu: items(),
      ),
    ],
  );

  Future<void> show(
    WidgetTester t,
    Widget child, {
    required Size size,
    required GlassDevice device,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: GlassScope(
          child: Align(alignment: const Alignment(0, -.5), child: child),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  var pointer = 0;
  Future<TestGesture> press(
    WidgetTester t,
    Finder on,
    PointerDeviceKind kind, {
    int buttons = kPrimaryButton,
  }) async {
    final g = await t.createGesture(
      pointer: ++pointer,
      kind: kind,
      buttons: buttons,
    );
    if (kind == PointerDeviceKind.mouse) {
      await g.addPointer(location: t.getCenter(on));
    }
    await g.down(t.getCenter(on));
    return g;
  }

  final list = find.text('New List');

  for (final (where, size, device, kind) in [
    (
      'an iPhone',
      const Size(390, 844),
      GlassDevice.mobile,
      PointerDeviceKind.touch,
    ),
    (
      'an iPad',
      const Size(1100, 800),
      GlassDevice.mobile,
      PointerDeviceKind.touch,
    ),
    (
      'an iPad with a mouse',
      const Size(1100, 800),
      GlassDevice.mobile,
      PointerDeviceKind.mouse,
    ),
    (
      'a Mac',
      const Size(1100, 800),
      GlassDevice.desktop,
      PointerDeviceKind.mouse,
    ),
    (
      'a Mac design under a finger',
      const Size(1100, 800),
      GlassDevice.desktop,
      PointerDeviceKind.touch,
    ),
  ]) {
    for (final (what, build) in [
      ('a button', button),
      ('one of a bar', group),
    ]) {
      group_('$where, $what', device, (platform) {
        testWidgets('a tap does its own, a hold opens the menu', (t) async {
          debugDefaultTargetPlatformOverride = platform;
          await show(t, build(), size: size, device: device);
          for (final held in [40, 250]) {
            final g = await press(t, find.byKey(note), kind);
            await t.pump(Duration(milliseconds: held));
            await g.up();
            await g.removePointer();
            await t.pumpAndSettle();
            expect(did, ['New Note'], reason: 'held $held ms');
            expect(list, findsNothing);
            did.clear();
          }
          final g = await press(t, find.byKey(note), kind);
          await t.pump(const Duration(milliseconds: 630));
          for (var i = 0; i < 6; i++) {
            await t.pump(const Duration(milliseconds: 16));
          }
          expect(list, findsOneWidget);
          await g.up();
          await t.pumpAndSettle();
          expect(
            list,
            findsOneWidget,
            reason: 'let go where it was, the menu stays',
          );
          expect(did, isEmpty);
          await t.tap(list, kind: kind);
          await t.pumpAndSettle();
          expect(did, ['New List']);
          expect(list, findsNothing);
          debugDefaultTargetPlatformOverride = null;
        });

        testWidgets('the same press goes on to a row', (t) async {
          debugDefaultTargetPlatformOverride = platform;
          await show(t, build(), size: size, device: device);
          final g = await press(t, find.byKey(note), kind);
          await t.pump(const Duration(milliseconds: 630));
          await t.pumpAndSettle();
          final to = t.getCenter(find.text('New Folder'));
          await g.moveTo(Offset.lerp(t.getCenter(find.byKey(note)), to, .5)!);
          await t.pump(const Duration(milliseconds: 50));
          await g.moveTo(to);
          await t.pump(const Duration(milliseconds: 50));
          await g.up();
          await t.pumpAndSettle();
          expect(did, ['New Folder']);
          expect(list, findsNothing);
          debugDefaultTargetPlatformOverride = null;
        });

        if (kind == PointerDeviceKind.mouse) {
          testWidgets('the second button opens the menu', (t) async {
            debugDefaultTargetPlatformOverride = platform;
            await show(t, build(), size: size, device: device);
            final g = await press(
              t,
              find.byKey(note),
              kind,
              buttons: kSecondaryButton,
            );
            await t.pump(const Duration(milliseconds: 60));
            await g.up();
            await t.pumpAndSettle();
            expect(list, findsOneWidget);
            expect(did, isEmpty);
            debugDefaultTargetPlatformOverride = null;
          });
        }

        testWidgets(
          'Enter and Space do its own, the arrow down opens the menu on its first row',
          (t) async {
            debugDefaultTargetPlatformOverride = platform;
            await show(t, build(), size: size, device: device);
            // After a click, which must not be taken for what opens it.
            await t.tap(find.byKey(note), kind: kind);
            await t.pumpAndSettle();
            did.clear();
            for (var i = 0; i < (what == 'a button' ? 1 : 2); i++) {
              await t.sendKeyEvent(LogicalKeyboardKey.tab);
              await t.pumpAndSettle();
            }
            for (final key in [
              LogicalKeyboardKey.enter,
              LogicalKeyboardKey.space,
            ]) {
              await t.sendKeyEvent(key);
              await t.pumpAndSettle();
              expect(did, ['New Note']);
              did.clear();
            }
            await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
            await t.pumpAndSettle();
            expect(list, findsOneWidget);
            await t.sendKeyEvent(LogicalKeyboardKey.enter);
            await t.pumpAndSettle();
            expect(did, ['New List']);
            debugDefaultTargetPlatformOverride = null;
          },
        );

        testWidgets('a screen reader has both', (t) async {
          debugDefaultTargetPlatformOverride = platform;
          final heard = t.ensureSemantics();
          await show(t, build(), size: size, device: device);
          final node = find.semantics.byLabel('New Note');
          final said = node.evaluate().single.getSemanticsData();
          expect(said.flagsCollection.isButton, isTrue);
          expect(said.flagsCollection.isExpanded, Tristate.none);
          expect(said.hasAction(SemanticsAction.tap), isTrue);
          t.semantics.tap(node);
          await t.pumpAndSettle();
          expect(did, ['New Note']);
          did.clear();
          expect(list, findsNothing);
          t.semantics.customAction(
            node,
            const CustomSemanticsAction(label: 'Show menu'),
          );
          await t.pumpAndSettle();
          expect(list, findsOneWidget);
          expect(did, isEmpty);
          debugDefaultTargetPlatformOverride = null;
          heard.dispose();
        });
      });
    }

    testWidgets('$where: the menu is the one button’s, not its neighbour’s', (
      t,
    ) async {
      debugDefaultTargetPlatformOverride = device == GlassDevice.desktop
          ? TargetPlatform.macOS
          : TargetPlatform.iOS;
      await show(t, group(), size: size, device: device);
      final g = await press(t, find.byKey(const Key('share')), kind);
      await t.pump(const Duration(milliseconds: 900));
      await g.up();
      await t.pumpAndSettle();
      expect(list, findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('$where: without rows a long press is a tap', (t) async {
      debugDefaultTargetPlatformOverride = device == GlassDevice.desktop
          ? TargetPlatform.macOS
          : TargetPlatform.iOS;
      await show(t, button(rows: false), size: size, device: device);
      final g = await press(t, find.byKey(note), kind);
      await t.pump(const Duration(milliseconds: 900));
      await g.up();
      await t.pumpAndSettle();
      expect(did, ['New Note']);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}

void group_(
  String name,
  GlassDevice device,
  void Function(TargetPlatform platform) body,
) => group(
  name,
  () => body(
    device == GlassDevice.desktop ? TargetPlatform.macOS : TargetPlatform.iOS,
  ),
);
