import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  late List<String> did;
  setUp(() => did = []);

  // A tap beside it is seen as an app sees it: WidgetsApp puts a TapRegionSurface round everything.
  Widget fab({AxisDirection direction = AxisDirection.up}) => TapRegionSurface(
    child: ColoredBox(
      color: const Color(0x00000000),
      child: SizedBox(
        width: 400,
        height: 400,
        child: Align(
          alignment: Alignment.bottomRight,
          child: GlassFab(
            icon: const SizedBox.square(dimension: 24),
            semanticLabel: 'New',
            direction: direction,
            actions: [
              for (final name in ['Photo', 'Note', 'Folder'])
                GlassFabAction(
                  icon: const SizedBox.square(dimension: 20),
                  label: name,
                  onPressed: () => did.add(name),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  Finder button(String name) => find.bySemanticsLabel(name);
  // What a screen reader can reach now.
  bool there(String name) => find.semantics.byLabel(name).evaluate().isNotEmpty;
  Future<void> wait(WidgetTester t, [int ms = 800]) async {
    for (var i = 0; i < ms ~/ 16; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets(
    'a tap parts it into its actions above it; an action runs and they go back',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(fab()));
      expect(
        there('Photo'),
        isFalse,
        reason: 'closed, the actions are not there',
      );
      await t.tap(button('New'));
      await wait(t);
      expect(there('Photo'), isTrue);
      expect(
        t.getCenter(button('Photo')).dy,
        lessThan(t.getCenter(button('New')).dy),
      );
      expect(
        t.getCenter(button('Folder')).dy,
        lessThan(t.getCenter(button('Note')).dy),
        reason: 'nearest first',
      );
      await t.tap(button('Note'));
      await wait(t);
      expect(did, ['Note']);
      expect(there('Photo'), isFalse);
      heard.dispose();
    },
  );

  testWidgets('a tap beside it and Escape take them back', (t) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(fab()));
    await t.tap(button('New'));
    await wait(t);
    await t.tapAt(const Offset(260, 160));
    await wait(t);
    expect(there('Photo'), isFalse);
    await t.tap(button('New'));
    await wait(t);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(t);
    expect(there('Photo'), isFalse);
    expect(did, isEmpty);
    heard.dispose();
  });

  testWidgets(
    'the keyboard: Enter opens it, Shift Tab reaches the nearest action, Enter runs it',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(fab()));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(t);
      expect(
        t
            .getSemantics(button('New'))
            .getSemanticsData()
            .flagsCollection
            .isExpanded,
        isNotNull,
      );
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await wait(t);
      expect(did, ['Photo']);
      heard.dispose();
    },
  );

  testWidgets('a screen reader hears the button as a button, expanded or not', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(fab()));
    final closed = t.getSemantics(button('New')).getSemanticsData();
    expect(
      (closed.flagsCollection.isButton, closed.flagsCollection.isExpanded),
      (true, Tristate.isFalse),
    );
    await t.tap(button('New'));
    await wait(t);
    final open = t.getSemantics(button('New')).getSemanticsData();
    expect(
      (open.flagsCollection.isButton, open.flagsCollection.isExpanded),
      (true, Tristate.isTrue),
    );
    heard.dispose();
  });

  testWidgets('along a bar to the left, nearest first', (t) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(fab(direction: AxisDirection.left)));
    await t.tap(button('New'));
    await wait(t);
    expect(
      t.getCenter(button('Photo')).dx,
      lessThan(t.getCenter(button('New')).dx),
    );
    expect(
      t.getCenter(button('Note')).dx,
      lessThan(t.getCenter(button('Photo')).dx),
    );
    heard.dispose();
  });

  testWidgets('opening and closing shows no flash', (t) async {
    await ready(t);
    await t.pumpWidget(stage(fab(), color: const Color(0xFFE0E0E0)));
    await t.pumpAndSettle();
    final page = await see(t);
    await t.tap(find.byType(GlassFab));
    final frames = await film(t, 40);
    await t.tapAt(const Offset(260, 160));
    frames.addAll(await film(t, 40));
    expectSteady(frames, page, what: 'fab');
  });
}
