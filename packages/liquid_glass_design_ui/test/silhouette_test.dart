import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';
import 'shape_scene.dart';

void main() {
  SceneBinding.instance;
  const size = Size(160, 100), childSize = Size(120, 72);
  const left = Offset(44, 50), right = Offset(116, 50);
  const red = Color(0xFFFF0000), blue = Color(0xFF0000FF);

  Widget mark(bool end, [Color colour = red]) => SizedBox.fromSize(
    size: childSize,
    child: Align(
      alignment: end ? Alignment.centerRight : Alignment.centerLeft,
      child: SizedBox.square(dimension: 48, child: ColoredBox(color: colour)),
    ),
  );

  void expectMark(Seen frame, bool end) {
    expect((frame.at(end ? right : left) - 128).abs(), greaterThan(25));
    expect(frame.colour(end ? left : right), [128, 128, 128]);
  }

  testWidgets('only where the child paints is there glass', (t) async {
    await readyForShapes(t, size);
    Future<Seen> paint(
      Color ink, [
      Color page = const Color(0xFF808080),
    ]) async {
      await t.pumpWidget(
        stage(GlassSilhouette(child: mark(false, ink)), color: page),
      );
      return see(t);
    }

    final first = await paint(red);
    expectMark(first, false);
    expect(first.colour(left).toSet(), hasLength(1));
    expect((await paint(blue)).rgba, first.rgba);
    final light = await paint(red, const Color(0xFFFFFFFF));
    expect((light.at(left) - first.at(left)).abs(), greaterThan(20));

    final faint = await paint(const Color(0x66FF0000));
    final clear = await paint(const Color(0x00FF0000));
    expect(clear.colour(left), [128, 128, 128]);
    expect(faint.colour(left), isNot(clear.colour(left)));
    expect(
      (faint.at(left) - 128).abs(),
      lessThan((first.at(left) - 128).abs()),
    );
    expect(first.changed(clear).contains(left), isTrue);
    expect(
      first.changed(clear).overlaps(const Rect.fromLTWH(80, 0, 80, 100)),
      isFalse,
    );
  });

  testWidgets('a new value flows into place', (t) async {
    await readyForShapes(t, size);
    Widget page(bool end) =>
        stage(GlassSilhouette(value: end, child: mark(end)));
    await t.pumpWidget(page(false));
    final before = await see(t);
    expectMark(before, false);
    await t.pumpWidget(page(true));
    await waitForFlow(t);
    final between = await seeLast(t, 10);
    await t.pumpAndSettle();
    final after = await see(t);
    expect(shapeOf(t).motion.isAtRest, isTrue);
    expectMark(after, true);
    for (final still in [before, after]) {
      expect(
        difference(still, between, Offset.zero & size).mean,
        greaterThan(2),
      );
    }
  });

  for (final apart in [false, true]) {
    final how = apart ? 'behind a repaint boundary' : 'with the same value';
    testWidgets('the glass follows a new drawing $how', (t) async {
      await readyForShapes(t, size);
      final end = ValueNotifier(false);
      addTearDown(end.dispose);
      Widget glass(Widget child) =>
          GlassSilhouette(value: 'place', child: child);
      final changing = ValueListenableBuilder(
        valueListenable: end,
        builder: (context, value, _) =>
            apart ? mark(value) : glass(mark(value)),
      );
      await t.pumpWidget(
        stage(apart ? glass(RepaintBoundary(child: changing)) : changing),
      );
      final motion = shapeOf(t).motion;
      expectMark(await see(t), false);
      for (final next in [true, false]) {
        end.value = next;
        if (apart) await pass(t);
        expectMark(await see(t), next);
        expect(motion.isAtRest, isTrue);
      }
    });
  }

  testWidgets('the child keeps its size, its name and its taps', (t) async {
    await readyForShapes(t, size);
    var taps = 0;
    await t.pumpWidget(
      stage(
        GlassSilhouette(
          child: Semantics(
            label: 'Play',
            child: GestureDetector(onTap: () => taps++, child: mark(false)),
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(GlassSilhouette)), childSize);
    expect(find.semantics.byLabel('Play'), findsOneWidget);
    await t.tapAt(left);
    expect(taps, 1);
  });
}
