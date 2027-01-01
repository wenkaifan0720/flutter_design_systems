import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;

import 'scene.dart';

// A slider that stands upright, as AppKit's (NSSlider.isVertical): its largest value at the top, its marks beside the line.
void main() {
  SceneBinding.instance;
  const long = 240.0;
  final it = find.byType(GlassSlider);
  late double value;
  late List<double> told;
  setUp(() {
    value = .25;
    told = [];
  });

  Widget one({
    bool desk = true,
    bool thumb = true,
    double? step,
    List<GlassSliderTick>? ticks,
  }) {
    final slider = Center(
      child: SizedBox(
        height: long,
        child: StatefulBuilder(
          builder: (context, set) => GlassSlider(
            axis: Axis.vertical,
            value: value,
            step: step,
            ticks: ticks,
            showThumb: thumb,
            semanticLabel: 'Volume',
            onChanged: (to) {
              told.add(to);
              set(() => value = to);
            },
          ),
        ),
      ),
    );
    return desk ? GlassSizes.desktop(child: slider) : slider;
  }

  // Where the knob is, in the window: a Mac's slider is laid out larger than it is drawn.
  Rect knobAt(WidgetTester t) {
    final pane = find.byType(LensPane),
        box = t.renderObject<RenderBox>(pane),
        rect = t.widget<LensPane>(pane).motion.rect;
    return Rect.fromPoints(
      box.localToGlobal(rect.topLeft),
      box.localToGlobal(rect.bottomRight),
    );
  }

  Offset knob(WidgetTester t) => knobAt(t).center;

  for (final (desk, size) in [
    (true, const Size(16, 20)),
    (false, const Size(24, 37)),
  ]) {
    for (final way in TextDirection.values) {
      testWidgets(
        'its largest value is at the top, ${desk ? 'a Mac' : 'an iPhone'}, ${way.name}',
        (t) async {
          await t.pumpWidget(stage(one(desk: desk), way: way));
          await t.pumpAndSettle();
          final line = t.getRect(it);
          expect(line.height, long);
          expect(line.width, lessThan(60));
          final at = knobAt(t);
          // Upright the knob is longer along the line, as it is on a lying one.
          expect(at.height, greaterThan(at.width));
          expect(at.width, closeTo(size.width, .01));
          expect(at.height, closeTo(size.height, .01));
          final inset = at.height / 2;
          for (final at in [0.0, .25, 1.0]) {
            value = at;
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(stage(one(desk: desk), way: way));
            await t.pumpAndSettle();
            expect(
              knob(t).dy,
              closeTo(line.bottom - inset - at * (long - 2 * inset), .1),
              reason: '$at',
            );
            expect(knob(t).dx, closeTo(line.center.dx, .1));
          }
        },
        variant: TargetPlatformVariant.only(
          desk ? TargetPlatform.macOS : TargetPlatform.iOS,
        ),
      );
    }
  }

  testWidgets(
    'a mouse that has the knob beside its middle takes it along point for point, and where it lets go the knob stays',
    (t) async {
      await t.pumpWidget(stage(one()));
      await t.pumpAndSettle();
      final was = knob(t);
      final mouse = await t.startGesture(
        was + const Offset(3, 5),
        kind: PointerDeviceKind.mouse,
      );
      // Held, its glass never comes to rest.
      await t.pump(const Duration(seconds: 1));
      expect(told, isEmpty);
      await mouse.moveBy(const Offset(0, -1));
      await t.pump(const Duration(seconds: 1));
      expect(knob(t).dy, closeTo(was.dy - 1, .05));
      for (var i = 0; i < 6; i++) {
        await mouse.moveBy(
          const Offset(2, -10),
          timeStamp: Duration(milliseconds: 1000 + 8 * i),
        );
        await t.pump(const Duration(milliseconds: 8));
      }
      final at = value;
      await mouse.up(timeStamp: const Duration(milliseconds: 1050));
      await t.pumpAndSettle();
      expect(value, at);
      expect(knob(t).dy, closeTo(was.dy - 61, .05));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('pulled up it gets more, and the arrow up raises it', (t) async {
    await t.pumpWidget(stage(one()));
    await t.pumpAndSettle();
    final mouse = await t.startGesture(knob(t), kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 10; i++) {
      await mouse.moveBy(const Offset(0, -10));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(value, greaterThan(.5));
    await t.pump(const Duration(milliseconds: 200));
    await mouse.up();
    await t.pumpAndSettle();
    final up = value;
    expect(up, greaterThan(.5));
    // A click on the line fetches the knob.
    await t.tapAt(
      t.getRect(it).bottomCenter - const Offset(0, 12),
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(value, lessThan(.05));

    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    final from = value;
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pumpAndSettle();
    expect(value, greaterThan(from));
    await t.sendKeyEvent(LogicalKeyboardKey.end);
    await t.pumpAndSettle();
    expect(value, 1);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(value, lessThan(1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a finger on the knob has it, and the page under it stays', (
    t,
  ) async {
    final page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      stage(
        SingleChildScrollView(
          controller: page,
          child: SizedBox(height: 2000, child: one(desk: false)),
        ),
      ),
    );
    await t.pumpAndSettle();
    page.jumpTo(600);
    await t.pumpAndSettle();
    final finger = await t.startGesture(knob(t));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, -10));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(value, greaterThan(.5));
    expect(page.offset, 600);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final way in TextDirection.values) {
    testWidgets('its line, its colour and its marks, ${way.name}', (t) async {
      await ready(t);
      await t.pumpWidget(stage(one(step: .25), way: way));
      await t.pumpAndSettle();
      final line = t.getRect(it), image = await see(t);
      List<int> at(double x, double y) => image.colour(Offset(x, y));
      final page = at(line.center.dx - 30, line.center.dy);
      // Coloured from the foot to the knob, grey over it.
      final foot = at(line.center.dx, line.bottom - 15),
          top = at(line.center.dx, line.top + 15);
      expect(foot[2] - foot[0], greaterThan(75));
      expect((top[2] - top[0]).abs(), lessThan(12));
      expect(top, isNot(page));
      // A mark for each step, beside the line at the end of the line of text, none on the other side.
      final end = way == TextDirection.ltr ? 1 : -1;
      bool marked(int side) => [
        for (var x = 4.0; x < 12; x += .5)
          at(line.center.dx + side * x, line.center.dy),
      ].any((spot) => (spot[0] - page[0]).abs() > 7);
      expect(marked(end), isTrue);
      expect(marked(-end), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('without a knob it is pulled from anywhere on it', (t) async {
    await t.pumpWidget(stage(one(desk: false, thumb: false)));
    await t.pumpAndSettle();
    final line = t.getRect(it);
    expect(line.size, const Size(44, long));
    final finger = await t.startGesture(line.topCenter + const Offset(0, 40));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, 5));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(value, lessThan(.25));
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a screen reader raises and lowers it', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(stage(one()));
    await t.pumpAndSettle();
    final node = t.getSemantics(find.bySemanticsLabel('Volume'));
    expect(node.value, '25%');
    t
        .renderObject(it)
        .owner!
        .semanticsOwner!
        .performAction(node.id, SemanticsAction.increase);
    await t.pumpAndSettle();
    expect(value, greaterThan(.25));
    handle.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
