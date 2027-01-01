import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A segment with a menu of its own, as AppKit's: a click chooses the segment, a press that is held opens the menu. And what a segment is for,
// told to a pointer that rests on it.
void main() {
  late String value;
  late List<String> did;
  setUp(() {
    value = 'Board';
    did = [];
  });

  const names = ['Board', 'List', 'Plan'];
  const tips = {
    'Board': 'In columns',
    'List': 'One under another',
    'Plan': 'By day',
  };

  Widget control({
    bool menu = true,
    bool tabs = false,
    bool on = true,
    Set<String> off = const {},
  }) => StatefulBuilder(
    builder: (context, set) => GlassSegmentedControl<String>(
      value: value,
      tabs: tabs,
      disabledChildren: off,
      onChanged: !on
          ? null
          : (to) {
              did.add(to);
              set(() => value = to);
            },
      tooltips: tips,
      menus: {
        if (menu)
          'List': [
            for (final by in ['By name', 'By date'])
              GlassMenuItem(label: by, onPressed: () => did.add(by)),
          ],
      },
      children: {for (final name in names) name: Text(name)},
    ),
  );

  Future<void> show(
    WidgetTester t,
    Widget child, {
    bool desk = true,
    bool bar = false,
    Size size = const Size(700, 500),
  }) async {
    await ready(t, size: size);
    final page = bar
        ? GlassNavigationBar(title: const Text('Tasks'), trailing: [child])
        : Padding(padding: const EdgeInsets.all(40), child: child);
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) {
            final all = Align(alignment: Alignment.topLeft, child: page);
            return desk ? GlassSizes.desktop(child: all) : all;
          },
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Offset on(WidgetTester t, String name) => t.getCenter(find.text(name).first);

  Future<TestGesture> press(WidgetTester t, String name) async {
    final mouse = await t.startGesture(
      on(t, name),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    return mouse;
  }

  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  for (final (where, bar, tabs) in [
    ('in a page', false, false),
    ('as tabs', false, true),
    ('in a bar', true, false),
  ]) {
    testWidgets('a click chooses, a press that is held opens, $where', (
      t,
    ) async {
      await show(t, control(tabs: tabs), bar: bar);
      var mouse = await press(t, 'List');
      await t.pump(const Duration(milliseconds: 300));
      await mouse.up();
      await t.pumpAndSettle();
      expect(did, ['List']);
      expect(find.text('By name'), findsNothing);

      // Held on the chosen one and on another, which stays what it is.
      for (final chosen in ['List', 'Plan']) {
        if (value != chosen) {
          await t.tapAt(on(t, chosen), kind: PointerDeviceKind.mouse);
          await t.pumpAndSettle();
        }
        did.clear();
        mouse = await press(t, 'List');
        await t.pump(const Duration(milliseconds: 400));
        expect(find.text('By name'), findsNothing);
        await t.pump(const Duration(milliseconds: 150));
        await t.pump();
        expect(find.text('By name'), findsOne, reason: chosen);
        final list = t.getRect(find.text('List').first),
            row = t.getRect(find.text('By name'));
        expect(row.top, greaterThan(list.bottom));
        // Let go where it pressed, the menu stays.
        await mouse.up();
        await t.pumpAndSettle();
        expect(find.text('By name'), findsOne);
        expect(did, isEmpty);
        expect(value, chosen);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.text('By name'), findsNothing);
      }
    }, variant: mac);
  }

  testWidgets('held and moved on to a row, letting go chooses it', (t) async {
    await show(t, control());
    final mouse = await press(t, 'List');
    await t.pump(const Duration(milliseconds: 550));
    await t.pump();
    await mouse.moveTo(t.getCenter(find.text('By date')));
    await t.pump(const Duration(milliseconds: 50));
    await mouse.up();
    await t.pumpAndSettle();
    expect(did, ['By date']);
    expect(value, 'Board');
    expect(find.text('By date'), findsNothing);
  }, variant: mac);

  testWidgets(
    'pulled along before it opens, the mark goes along and no menu comes',
    (t) async {
      value = 'List';
      await show(t, control());
      final mouse = await press(t, 'List');
      for (var i = 1; i <= 10; i++) {
        await mouse.moveTo(Offset.lerp(on(t, 'List'), on(t, 'Plan'), i / 10)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(seconds: 1));
      expect(find.text('By name'), findsNothing);
      await mouse.up();
      await t.pumpAndSettle();
      expect(did, ['Plan']);
    },
    variant: mac,
  );

  testWidgets('a secondary click opens it, and so does the arrow down', (
    t,
  ) async {
    value = 'List';
    await show(t, control());
    await t.tapAt(
      on(t, 'List'),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(find.text('By name'), findsOne);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();

    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(find.text('By name'), findsOne);
    expect(did, isEmpty);
    // It starts on its first row, and the segment has the keyboard again after it.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(did, ['By name']);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(value, 'Plan');
    // One without a menu has the key for the next one, as all had.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(value, 'Board');
  }, variant: mac);

  testWidgets('one that is off has no menu and no tip', (t) async {
    await show(t, control(off: {'List'}));
    final mouse = await press(t, 'List');
    await t.pump(const Duration(seconds: 2));
    await t.pump();
    expect(find.text('By name'), findsNothing);
    expect(find.text('One under another'), findsNothing);
    await mouse.up();
    await t.pumpAndSettle();
    expect(did, isEmpty);
  }, variant: mac);

  testWidgets(
    'an arrow after the words says that there is a menu, and has its room',
    (t) async {
      await show(t, control(menu: false));
      final plain = t.getSize(find.byType(GlassSegmentedControl<String>));
      await show(t, control());
      final list = t.getSize(find.byType(GlassSegmentedControl<String>));
      expect(list.height, plain.height);
      // All are of one width, that of the widest: here not the one with the menu.
      expect(list.width, greaterThanOrEqualTo(plain.width));
      final words = t.getRect(find.text('List').first);
      expect(
        find.byWidgetPredicate(
          (part) => part is CustomPaint && part.size == const Size(14, 5),
        ),
        findsNWidgets(2), // the row and what the mark shows of it
      );
      final arrow = t.getRect(
        find
            .byWidgetPredicate(
              (part) => part is CustomPaint && part.size == const Size(14, 5),
            )
            .first,
      );
      expect(arrow.left, closeTo(words.right, .1));
      expect(arrow.center.dy, closeTo(words.center.dy, 1));
    },
    variant: mac,
  );

  testWidgets('a pointer that rests on one is told what it is for', (t) async {
    await show(t, control());
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    for (final name in names) {
      await mouse.moveTo(on(t, name));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.text(tips[name]!), findsOne, reason: name);
    }
    // A press takes it away, and it doesn't lie over the menu.
    await mouse.moveTo(on(t, 'List'));
    await mouse.down(on(t, 'List'));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('By name'), findsOne);
    expect(find.text('One under another'), findsNothing);
    await mouse.up();
    await mouse.removePointer();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
  }, variant: mac);

  for (final desk in [true, false]) {
    testWidgets(
      'a screen reader hears what each is for and gets to the rows, ${desk ? 'on a Mac' : 'on a phone, which has no menu there'}',
      (t) async {
        final handle = t.ensureSemantics();
        await show(
          t,
          control(),
          desk: desk,
          size: desk ? const Size(700, 500) : const Size(402, 600),
        );
        for (final name in names) {
          final heard = t
              .getSemantics(find.text(name).first)
              .getSemanticsData();
          expect(heard.tooltip, tips[name], reason: name);
          expect(
            [
              for (final id in heard.customSemanticsActionIds ?? const <int>[])
                CustomSemanticsAction.getAction(id)?.label,
            ],
            name == 'List' ? ['By name', 'By date'] : isEmpty,
            reason: name,
          );
        }
        if (!desk) {
          expect(
            find.byWidgetPredicate(
              (part) => part is CustomPaint && part.size == const Size(14, 5),
            ),
            findsNothing,
          );
          await t.longPressAt(on(t, 'List'));
          await t.pumpAndSettle();
          expect(find.text('By name'), findsNothing);
        }
        handle.dispose();
      },
      variant: TargetPlatformVariant.only(
        desk ? TargetPlatform.macOS : TargetPlatform.iOS,
      ),
    );
  }
}
