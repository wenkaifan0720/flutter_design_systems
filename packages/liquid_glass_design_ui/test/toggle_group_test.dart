import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'scene.dart';

enum _Format { bold, italic, underline }

void main() {
  SceneBinding.instance;
  final it = find.byType(GlassToggleGroup<_Format>);
  late Set<_Format> values;
  late List<Set<_Format>> told;
  setUp(() {
    values = {_Format.bold};
    told = [];
  });

  Widget group({bool enabled = true, GlassAccent? accent, Color? color}) =>
      StatefulBuilder(
        builder: (context, set) => GlassToggleGroup<_Format>(
          values: values,
          semanticLabel: 'Format',
          semanticLabels: const {
            _Format.bold: 'Bold',
            _Format.italic: 'Italic',
            _Format.underline: 'Underline',
          },
          color: color,
          onChanged: !enabled
              ? null
              : (v) {
                  told.add(v);
                  set(() => values = v);
                },
          children: const {
            _Format.bold: Text('B'),
            _Format.italic: Text('I'),
            _Format.underline: Text('U'),
          },
        ),
      );
  // The middle of a place, from the start of the reading.
  Offset at(WidgetTester t, int i, {TextDirection way = TextDirection.ltr}) {
    final r = t.getRect(it), w = r.width / 3;
    final x = way == TextDirection.ltr ? w * (i + .5) : r.width - w * (i + .5);
    return r.topLeft + Offset(x, r.height / 2);
  }

  // The marks of the places that are on.
  List<Color> marks(WidgetTester t) => [
    for (final box
        in t
            .widgetList<DecoratedBox>(
              find.descendant(of: it, matching: find.byType(DecoratedBox)),
            )
            .skip(1))
      if (box.decoration case ShapeDecoration(:final color?) when color.a > .99)
        color,
  ];

  testWidgets('a tap turns one on or off, and several can be on', (t) async {
    await t.pumpWidget(stage(group()));
    await t.tapAt(at(t, 2));
    await t.pumpAndSettle();
    expect(values, {_Format.bold, _Format.underline});
    await t.tapAt(at(t, 0));
    await t.pumpAndSettle();
    expect(values, {_Format.underline});
    await t.tapAt(at(t, 2));
    await t.pumpAndSettle();
    expect(values, isEmpty);
    expect(told.length, 3);
  });

  testWidgets('held, a place dims, and it turns on only when let go', (
    t,
  ) async {
    await t.pumpWidget(stage(group()));
    final finger = await t.startGesture(at(t, 1));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 500));
    expect(values, {_Format.bold}, reason: 'not before it is let go');
    final dim = [
      for (final o in t.widgetList<Opacity>(
        find.descendant(of: it, matching: find.byType(Opacity)),
      ))
        o.opacity,
    ];
    expect(dim.where((o) => o < .5), hasLength(1), reason: '$dim');
    await finger.up();
    await t.pumpAndSettle();
    expect(values, {_Format.bold, _Format.italic});
  });

  for (final way in TextDirection.values) {
    testWidgets('the arrows move along it and Space turns on, ${way.name}', (
      t,
    ) async {
      await t.pumpWidget(stage(group(), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(
        way == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft,
      );
      await t.pump();
      expect(values, {_Format.bold}, reason: 'an arrow only moves');
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(values, {_Format.bold, _Format.italic});
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(values, {_Format.bold, _Format.italic, _Format.underline});
    });

    testWidgets('the places run in reading order, ${way.name}', (t) async {
      await t.pumpWidget(stage(group(), way: way));
      await t.tapAt(at(t, 2, way: way));
      await t.pumpAndSettle();
      expect(values, {_Format.bold, _Format.underline});
    });
  }

  testWidgets('the keyboard rings the place it is on, and only that one', (
    t,
  ) async {
    final rings = find.descendant(
      of: it,
      matching: find.byWidgetPredicate((w) => w is Ring && w.shown),
    );
    await t.pumpWidget(stage(group()));
    expect(rings, findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(rings, findsOneWidget);
    final first = t.getRect(rings);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(rings, findsOneWidget);
    expect(t.getRect(rings).left, greaterThan(first.left));
  });

  testWidgets('a screen reader hears buttons that are selected or not', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await t.pumpWidget(stage(group()));
    expect(
      t.getSemantics(find.bySemanticsLabel('Bold')),
      matchesSemantics(
        label: 'Bold',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      t.getSemantics(find.bySemanticsLabel('Italic')),
      matchesSemantics(
        label: 'Italic',
        isButton: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    final node = t.getSemantics(find.bySemanticsLabel('Italic'));
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await t.pumpAndSettle();
    expect(values, {_Format.bold, _Format.italic});
    reader.dispose();
  });

  testWidgets('a finger has 32 points of height, a Mac 28', (t) async {
    final trough = find
        .descendant(of: it, matching: find.byType(DecoratedBox))
        .first;
    await t.pumpWidget(stage(group()));
    expect(t.getSize(trough).height, 32);
    expect(t.getSize(it).height, 40, reason: 'a finger reaches it');
    expect(t.getSize(trough).width, 3 * 44, reason: 'a place as wide as a key');
    await t.pumpWidget(stage(GlassSizes.desktop(child: group())));
    expect(t.getSize(trough).height, 28);
    expect(t.getSize(trough).width, greaterThanOrEqualTo(3 * 28));
  });

  testWidgets('at twice the text it grows and keeps its words whole', (
    t,
  ) async {
    await t.pumpWidget(stage(group(), text: 2));
    expect(t.getSize(it).height, greaterThan(32));
    expectWordsWhole(t, it);
  });

  for (final (name, brightness, contrast) in [
    ('light', Brightness.light, false),
    ('dark', Brightness.dark, false),
    ('light, more contrast', Brightness.light, true),
    ('dark, more contrast', Brightness.dark, true),
  ]) {
    testWidgets('white words on one that is on read at 4.5:1, $name', (
      t,
    ) async {
      for (final accent in [
        GlassAccent.blue,
        GlassAccent.from(const Color(0xFF34C759)),
        GlassAccent.from(const Color(0xFFFFCC00)),
      ]) {
        await t.pumpWidget(
          stage(
            group(),
            brightness: brightness,
            contrast: contrast,
            accent: accent,
          ),
        );
        await t.pumpAndSettle();
        final on = marks(t);
        expect(on, hasLength(1));
        expect(
          RawPalette.contrastRatio(const Color(0xFFFFFFFF), on.single),
          greaterThanOrEqualTo(4.5),
          reason: '${accent.light} ${on.single}',
        );
      }
    });
  }

  testWidgets('off, it is faint and a tap does nothing', (t) async {
    await t.pumpWidget(stage(group(enabled: false)));
    await t.tapAt(at(t, 1));
    await t.pumpAndSettle();
    expect(values, {_Format.bold});
  });

  testWidgets('a pointer over a place changes nothing, and shows the hand', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(group()));
    final before = await see(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(at(t, 1));
    await t.pumpAndSettle();
    expect((await see(t)).changed(before), Rect.zero);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
  });
}
