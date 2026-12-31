import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;

import 'scene.dart';

// A range slider: two of the slider's knobs on one line.
void main() {
  SceneBinding.instance;
  const wide = 300.0;
  // The knobs stand at least their width and 4 points apart.
  const gap = (37 + 4) / (wide - 37);
  final it = find.byType(GlassRangeSlider);
  late RawRangeValues values;
  late List<String> told;
  setUp(() {
    values = const RawRangeValues(.3, .7);
    told = [];
  });

  Widget one({
    bool enabled = true,
    double minGap = 0,
    bool words = false,
    double width = wide,
  }) => SizedBox(
    width: width,
    child: StatefulBuilder(
      builder: (context, set) => GlassRangeSlider(
        values: values,
        minGap: minGap,
        startLabel: 'From',
        endLabel: 'To',
        spanLabel: words
            ? (v) => '${((v.end - v.start) * 10).round()} nights'
            : null,
        semanticFormatterCallback: (v) => '${(v * 10).round()} of 10',
        onChangeStart: (v) => told.add('start'),
        onChangeEnd: (v) => told.add('end'),
        onChanged: !enabled ? null : (v) => set(() => values = v),
      ),
    ),
  );
  List<LensMotion> knobs(WidgetTester t) => [
    for (final e in find.byType(LensPane).evaluate())
      (e.widget as LensPane).motion,
  ]..sort((a, b) => a.middle.compareTo(b.middle));
  double placeOf(WidgetTester t, double share) =>
      t.getTopLeft(it).dx + 37 / 2 + share * (wide - 37);
  double at(WidgetTester t, int i) =>
      knobs(t)[i].middle + t.getTopLeft(find.byType(LensPane).first).dx;

  for (final way in TextDirection.values) {
    testWidgets(
      'each knob is a stop for the keys, and they don\'t pass each other, ${way.name}',
      (t) async {
        await t.pumpWidget(stage(one(), way: way));
        final up = way == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(up);
        await t.pumpAndSettle();
        expect(values.start, closeTo(.35, 1e-9));
        expect(values.end, .7);
        await t.sendKeyEvent(LogicalKeyboardKey.end);
        await t.pumpAndSettle();
        expect(
          values.start,
          closeTo(.7 - gap, 1e-9),
          reason: 'no nearer to the other knob than they can stand',
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.home);
        await t.pumpAndSettle();
        expect(
          values.end,
          closeTo(.7, 1e-9),
          reason: 'no nearer to the other knob than they can stand',
        );
        await t.sendKeyEvent(LogicalKeyboardKey.end);
        await t.pumpAndSettle();
        expect(values.start, closeTo(.7 - gap, 1e-9));
        expect(values.end, 1.0);
        final shares = way == TextDirection.ltr
            ? [.7 - gap, 1.0]
            : [0.0, .3 + gap];
        expect(at(t, 0), closeTo(placeOf(t, shares[0]), .1));
        expect(at(t, 1), closeTo(placeOf(t, shares[1]), .1));
      },
    );
  }

  testWidgets('a screen reader hears two sliders by their names', (t) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(stage(one()));
    expect(
      find.semantics.byLabel('From'),
      isSemantics(
        label: 'From',
        value: '3 of 10',
        isSlider: true,
        isFocusable: true,
        hasIncreaseAction: true,
      ),
    );
    expect(
      find.semantics.byLabel('To'),
      isSemantics(label: 'To', value: '7 of 10', isSlider: true),
    );
    // Two nodes, each where its knob is.
    final from = find.semantics.byLabel('From').evaluate().single,
        to = find.semantics.byLabel('To').evaluate().single;
    expect(from.id, isNot(to.id));
    expect(from.rect.width, lessThan(60));
    t.semantics.increase(find.semantics.byLabel('From'));
    await t.pumpAndSettle();
    expect(values.start, closeTo(.35, 1e-9));
    heard.dispose();
  });

  testWidgets(
    'a finger takes the knob it is on, after the slack, and it lifts into the lens',
    (t) async {
      await t.pumpWidget(stage(one()));
      final y = t.getCenter(it).dy,
          g = await t.startGesture(Offset(placeOf(t, .7), y));
      for (var i = 0; i < 15; i++) {
        await t.pump(const Duration(milliseconds: 17));
      }
      expect(knobs(t)[1].glass, greaterThan(.9));
      expect(knobs(t)[0].glass, 0);
      await g.moveBy(const Offset(-8, 0));
      await t.pump();
      expect(values.end, .7, reason: 'within the slack');
      await g.moveBy(const Offset(-40, 0));
      await t.pump();
      expect(values.end, closeTo(.7 - 38 / 300, .01));
      // At the other knob it stops, where they touch.
      await g.moveBy(const Offset(-200, 0));
      await t.pump();
      expect(values.end, closeTo(values.start + gap, 1e-9));
      await g.up();
      await t.pumpAndSettle();
      expect(told, ['start', 'end']);
      expect(knobs(t)[1].glass, 0);
    },
  );

  for (final way in TextDirection.values) {
    for (final (width, text) in const [(300.0, 1.0), (120.0, 2.0)]) {
      testWidgets(
        'pulled into each other they stop where they touch and stand apart, ${way.name}, $width wide, text $text',
        (t) async {
          await t.pumpWidget(
            stage(
              one(width: width),
              way: way,
              text: text,
            ),
          );
          double apart() => (knobs(t)[1].middle - knobs(t)[0].middle).abs();
          final y = t.getCenter(it).dy, end = way == TextDirection.ltr ? 1 : 0;
          final from =
              t.getTopLeft(it).dx +
              37 / 2 +
              (way == TextDirection.ltr ? .7 : .3) * (width - 37);
          final g = await t.startGesture(Offset(from, y));
          await t.pump(const Duration(milliseconds: 50));
          await g.moveBy(Offset(way == TextDirection.ltr ? -400 : 400, 0));
          await t.pump();
          await g.up();
          await t.pumpAndSettle();
          expect(
            apart(),
            greaterThanOrEqualTo(37 + 4 - .01),
            reason: 'two knobs at rest',
          );
          expect(end, isNotNull);
          // An app that puts both at one value still sees two knobs.
          values = const RawRangeValues(.5, .5);
          await t.pumpWidget(
            stage(
              one(width: width),
              way: way,
              text: text,
            ),
          );
          await t.pumpAndSettle();
          expect(apart(), closeTo(37 + 4, .01));
        },
      );
    }
  }

  testWidgets('with a gap they stay that far apart', (t) async {
    await t.pumpWidget(stage(one(minGap: .2)));
    final y = t.getCenter(it).dy,
        g = await t.startGesture(Offset(placeOf(t, .3), y));
    await t.pump(const Duration(milliseconds: 100));
    await g.moveBy(const Offset(300, 0));
    await t.pump();
    expect(values.start, closeTo(.5, 1e-9));
    await g.up();
    await t.pumpAndSettle();
  });

  testWidgets('a click on the line fetches the nearer knob', (t) async {
    await t.pumpWidget(GlassSizes.touch(child: stage(one())));
    final y = t.getCenter(it).dy,
        mouse = await t.startGesture(
          Offset(placeOf(t, .9), y),
          kind: PointerDeviceKind.mouse,
        );
    await t.pump();
    expect(values.end, closeTo(.9, .01));
    await mouse.up();
    await t.pumpAndSettle();
    final again = await t.startGesture(
      Offset(placeOf(t, .1), y),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    expect(values.start, closeTo(.1, .01));
    await again.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the span\'s words show while a knob is pulled', (t) async {
    await t.pumpWidget(stage(one(words: true)));
    double shown() => t
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.textContaining('nights'),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(shown(), 0);
    final g = await t.startGesture(Offset(placeOf(t, .3), t.getCenter(it).dy));
    await t.pump(const Duration(milliseconds: 100));
    expect(shown(), 1);
    expect(find.text('4 nights'), findsOneWidget);
    await g.up();
    await t.pumpAndSettle();
    expect(shown(), 0);
  });

  testWidgets('the keyboard shows a ring on its knob', (t) async {
    await ready(t);
    await t.pumpWidget(stage(one(), color: const Color(0xFFC0C0C0)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    final top = Offset(at(t, 1), t.getCenter(it).dy - 12 + .5),
        other = Offset(at(t, 0), t.getCenter(it).dy - 12 + .5);
    final seen = await see(t);
    expect(seen.colour(top), [0, 136, 255]);
    expect(seen.colour(other)[0], greaterThan(100));
  });

  testWidgets(
    'pulled over the other knob and back, no frame flashes or jumps',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(one(), color: const Color(0xFFD8D8D8)));
      await t.pumpAndSettle();
      final page = await see(t),
          y = t.getCenter(it).dy,
          g = await t.startGesture(Offset(placeOf(t, .3), y));
      final frames = <Seen>[...await film(t, 6)];
      for (var i = 0; i < 24; i++) {
        await g.moveBy(Offset(i < 12 ? 14 : -14, 0));
        frames.add(await see(t));
      }
      await g.up();
      frames.addAll(await film(t, 30));
      expectSteady(frames, page, what: 'range');
    },
  );

  testWidgets('off, it is faint and no finger or key moves it', (t) async {
    await t.pumpWidget(stage(one(enabled: false)));
    await t.tapAt(Offset(placeOf(t, .3), t.getCenter(it).dy));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect((values.start, values.end), (.3, .7));
    expect(told, isEmpty);
  });
}
