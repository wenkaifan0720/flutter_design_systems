import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'scene.dart';

// How far a press may slide off a part before it is let go, as Apple's (iPhone 17 simulator, iOS 27.2, SwiftUI and UIKit, a finger
// drawn at 150 points a second): a button keeps it to 70 points past its edge and acts where the finger lifts nearer than that, a row
// only to its own edge. Both are pressed again when the finger comes back. A mouse or a trackpad keeps it only on the part, as a Mac's
// controls do. A list that scrolls, a sheet that is pulled and a menu that opens under the finger still take it as before.
void main() {
  SceneBinding.instance;
  late List<String> acted;
  setUp(() => acted = []);

  // The box that takes the part's taps: its button's.
  Rect box(WidgetTester t, Finder part) => t.getRect(
    find.descendant(of: part, matching: find.byType(RawButton)).first,
  );

  // A finger (or a mouse) down at [from], drawn 2 points a step through each of [through] in turn, and lifted at the last.
  Future<void> slide(
    WidgetTester t,
    Offset from,
    List<Offset> through, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    final g = await t.startGesture(from, kind: kind);
    if (kind == PointerDeviceKind.mouse) addTearDown(g.removePointer);
    await t.pump(const Duration(milliseconds: 100));
    var at = from;
    for (final next in through) {
      final steps = ((next - at).distance / 2).ceil();
      for (var i = 1; i <= steps; i++) {
        await g.moveTo(Offset.lerp(at, next, i / steps)!);
        await t.pump(const Duration(milliseconds: 8));
      }
      at = next;
    }
    await g.up();
    await t.pumpAndSettle();
  }

  const saveKey = Key('save');
  final save = find.byKey(saveKey);
  Widget button() => GlassButton(
    key: saveKey,
    onPressed: () => acted.add('save'),
    child: const Text('Save'),
  );

  testWidgets(
    'a finger slid off a button keeps it to 70 points past its edge and acts there; further off it does nothing',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(Center(child: button())));
      final b = box(t, save);
      for (final (beyond, acts) in [
        (30.0, true),
        (65.0, true),
        (80.0, false),
      ]) {
        for (final out in [
          Offset(b.right + beyond, b.center.dy),
          Offset(b.center.dx, b.bottom + beyond),
          Offset(b.left - beyond, b.center.dy),
        ]) {
          acted = [];
          await slide(t, b.center, [out]);
          expect(
            acted,
            acts ? ['save'] : isEmpty,
            reason: '$beyond off, at $out',
          );
        }
      }
    },
  );

  testWidgets(
    "a finger slid off a bar's button keeps it to 25 points past its edge, as Apple's bar buttons; a mouse only on it",
    (t) async {
      await ready(t);
      const addKey = Key('add');
      await t.pumpWidget(
        stage(
          SizedBox.expand(
            child: Stack(
              children: [
                GlassNavigationBar(
                  title: const Text('Notes'),
                  trailing: [
                    GlassButton.round(
                      key: addKey,
                      onPressed: () => acted.add('add'),
                      semanticLabel: 'Add',
                      icon: const Text('+'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final b = box(t, find.byKey(addKey));
      for (final (beyond, acts) in [
        (20.0, true),
        (24.0, true),
        (27.0, false),
        (60.0, false),
      ]) {
        for (final out in [
          Offset(b.center.dx, b.bottom + beyond),
          Offset(b.left - beyond, b.center.dy),
        ]) {
          acted = [];
          await slide(t, b.center, [out]);
          expect(
            acted,
            acts ? ['add'] : isEmpty,
            reason: '$beyond off, at $out',
          );
        }
      }
      acted = [];
      await slide(t, b.center, [
        Offset(b.center.dx, b.bottom + 4),
      ], kind: PointerDeviceKind.mouse);
      expect(acted, isEmpty, reason: 'a mouse past its edge');
    },
  );

  testWidgets(
    'slid further than that and back, it is pressed again and acts; slid off again, it does not',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(Center(child: button())));
      final b = box(t, save);
      final far = Offset(b.right + 120, b.center.dy),
          near = Offset(b.right + 20, b.center.dy);
      await slide(t, b.center, [far, near]);
      expect(acted, ['save']);
      acted = [];
      await slide(t, b.center, [far, near, far]);
      expect(acted, isEmpty);
    },
  );

  testWidgets(
    'a row is let go at its own edge: lifted on the next row or 5 points past its side it does nothing, and back on it it acts',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: GlassListSection(
                children: [
                  for (final name in ['Wi-Fi', 'Bluetooth'])
                    GlassListRow(
                      title: Text(name),
                      onTap: () => acted.add(name),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      final r = box(
        t,
        find.ancestor(
          of: find.text('Wi-Fi'),
          matching: find.byType(GlassListRow),
        ),
      );
      await slide(t, r.center, [Offset(r.center.dx, r.bottom + 5)]);
      expect(acted, isEmpty, reason: 'on the next row');
      await slide(t, r.center, [Offset(r.right + 5, r.center.dy)]);
      expect(acted, isEmpty, reason: '5 past its side');
      await slide(t, r.center, [
        Offset(r.center.dx, r.bottom + 30),
        Offset(r.center.dx, r.center.dy + 4),
      ]);
      expect(acted, ['Wi-Fi'], reason: 'back on it');
    },
  );

  testWidgets(
    'in a list that scrolls the list takes the finger as before, up and down or sideways, and the button does nothing',
    (t) async {
      await ready(t);
      final list = ScrollController();
      addTearDown(list.dispose);
      await t.pumpWidget(
        stage(
          ListView(
            controller: list,
            children: [
              const SizedBox(height: 120),
              Center(child: button()),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      );
      final b = box(t, save);
      await slide(t, b.center, [b.center.translate(0, -40)]);
      expect(list.offset, greaterThan(15));
      expect(acted, isEmpty, reason: 'scrolled');
      list.jumpTo(0);
      await t.pumpAndSettle();
      await slide(t, b.center, [b.center.translate(30, 0)]);
      expect(list.offset, 0);
      expect(
        acted,
        isEmpty,
        reason: '30 sideways, which a list lets go of as before',
      );
    },
  );

  for (final desk in [false, true]) {
    testWidgets(
      'a mouse ${desk ? "with a Mac's sizes" : 'with an iPad\'s'} lets a button go ${desk ? 'as it leaves it' : 'over 25 past its edge'}, and presses it again as it comes back',
      (t) async {
        await ready(t, size: const Size(800, 600));
        final page = stage(Center(child: button()), size: const Size(800, 600));
        await t.pumpWidget(desk ? GlassSizes.desktop(child: page) : page);
        final b = box(t, save);
        final far = desk ? 1.0 : 26.0;
        await slide(t, b.center, [
          Offset(b.right + far, b.center.dy),
        ], kind: PointerDeviceKind.mouse);
        expect(acted, isEmpty, reason: 'let go $far past its edge');
        if (!desk) {
          await slide(t, b.center, [
            Offset(b.right + 24, b.center.dy),
          ], kind: PointerDeviceKind.mouse);
          expect(acted, ['save'], reason: 'let go 24 past its edge');
          acted.clear();
        }
        await slide(t, b.center, [
          Offset(b.right + 30, b.center.dy),
          Offset(b.right - 2, b.center.dy),
        ], kind: PointerDeviceKind.mouse);
        expect(acted, ['save'], reason: 'back on it');
      },
    );
  }

  testWidgets(
    'a finger that rests on a menu button opens the menu, and slid on to a row it chooses that row as it lifts, as before',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: GlassMenu(
                  semanticLabel: 'Options',
                  items: [
                    for (final name in ['Copy', 'Share', 'Delete'])
                      GlassMenuItem(
                        label: name,
                        onPressed: () => acted.add(name),
                      ),
                  ],
                  child: const SizedBox.square(
                    key: Key('button'),
                    dimension: 48,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final from = t.getCenter(find.byKey(const Key('button')));
      final g = await t.startGesture(from);
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Share'), findsOneWidget);
      final to = t.getCenter(find.text('Share'));
      for (var i = 1; i <= 20; i++) {
        await g.moveTo(Offset.lerp(from, to, i / 20)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 200));
      await g.up();
      await t.pumpAndSettle();
      expect(acted, ['Share']);
    },
  );

  testWidgets(
    'on a sheet that can be pulled down the sheet takes a finger off a button at its own 10 points, and the button does nothing',
    (t) async {
      var open = true;
      const body = Key('body');
      await ready(t, size: const Size(440, 956));
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(440, 956),
            padding: EdgeInsets.only(top: 62, bottom: 34),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Overlay.wrap(
                child: StatefulBuilder(
                  builder: (context, set) => GlassSheet(
                    open: open,
                    onOpenChanged: (on) => set(() => open = on),
                    content: (context) => SizedBox.expand(
                      key: body,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: button(),
                        ),
                      ),
                    ),
                    child: const ColoredBox(
                      color: Color(0xFF2E4A7A),
                      child: SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      // A held sheet swells a little round its middle, so its middle tells
      // whether it has moved.
      double middle() => t.getRect(find.byKey(body)).center.dy;
      final rest = middle();
      final g = await t.startGesture(box(t, save).center);
      await t.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 3; i++) {
        await g.moveBy(const Offset(0, 3));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(middle(), closeTo(rest, 0.01), reason: 'not yet at 9 points');
      for (var i = 0; i < 17; i++) {
        await g.moveBy(const Offset(0, 3));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(
        middle() - rest,
        greaterThan(30),
        reason: 'the sheet follows the finger',
      );
      await g.up();
      await t.pumpAndSettle();
      expect(acted, isEmpty);
    },
  );

  testWidgets(
    "an alert's answer is let go at its own edge: slid on to the answer beside it that one is chosen, and back on it, it is",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          Center(
            child: GlassAlert(
              title: 'Discard it?',
              actions: [
                for (final name in ['Keep', 'Discard'])
                  GlassAlertAction(
                    label: name,
                    cancel: name == 'Keep',
                    onPressed: () => acted.add(name),
                  ),
              ],
            ),
          ),
        ),
      );
      final keep = t.getCenter(find.text('Keep')),
          discard = t.getCenter(find.text('Discard'));
      await slide(t, keep, [discard]);
      expect(acted, ['Discard']);
      acted.clear();
      await slide(t, keep, [discard, keep]);
      expect(acted, ['Keep']);
    },
  );
}
