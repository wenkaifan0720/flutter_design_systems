// An upright slider: its largest value is at the top, in either reading
// direction, and it is drawn as a lying one.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const _devices = [Fluent2Device.web, Fluent2Device.windows];

void main() {
  late double value;
  double? ended;

  setUp(() {
    value = 50;
    ended = null;
  });

  Widget slider({
    Axis axis = Axis.vertical,
    Fluent2SliderSize size = Fluent2SliderSize.medium,
    Fluent2Style? style,
    double? step,
  }) => StatefulBuilder(
    builder: (context, set) => Fluent2Slider(
      semanticLabel: 'Bass',
      axis: axis,
      size: size,
      style: style,
      step: step,
      value: value,
      onChanged: (next) => set(() => value = next),
      onChangeEnd: (next) => ended = next,
    ),
  );

  Future<void> pump(
    WidgetTester t,
    Widget child, {
    Fluent2Device device = Fluent2Device.web,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await t.pumpWidget(
      Fluent2App(
        key: UniqueKey(),
        device: device,
        brightness: Brightness.light,
        home: Directionality(
          textDirection: direction,
          child: Center(child: child),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget tall(Widget child) => SizedBox(height: 200, child: child);

  for (final device in _devices) {
    for (final direction in TextDirection.values) {
      testWidgets('on ${device.name}, ${direction.name}, the top is the '
          'largest value', (t) async {
        await pump(t, tall(slider()), device: device, direction: direction);
        final box = t.getRect(find.byType(Fluent2Slider));
        expect(box.size, const Size(32, 200));
        await t.tapAt(box.topCenter + const Offset(0, 1));
        await t.pump();
        expect(value, 100);
        await t.tapAt(box.bottomCenter - const Offset(0, 1));
        await t.pump();
        expect(value, 0);
        expect(ended, 0);
        await t.tapAt(box.center);
        await t.pump();
        expect(value, closeTo(50, 1));
        await t.dragFrom(box.center, const Offset(0, -45));
        await t.pump();
        // A quarter of the line, which is a thumb shorter than the slider.
        expect(value, closeTo(75, 1));
        // The thumb has the hand, wherever it is.
        final hand = find.byWidgetPredicate(
          (w) => w is MouseRegion && w.cursor == SystemMouseCursors.grab,
        );
        expect(
          t.getCenter(hand).dy,
          closeTo(box.bottom - 10 - 0.75 * 180, 2.5),
        );
        expect(t.getSize(hand).width, 32);
      });
    }
  }

  testWidgets('a finger moves it in a list that scrolls', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pump(
      t,
      ListView(
        controller: scroll,
        children: [
          Center(child: tall(slider())),
          const SizedBox(height: 2000),
        ],
      ),
    );
    final box = t.getRect(find.byType(Fluent2Slider));
    await t.dragFrom(box.center, const Offset(0, -60));
    await t.pump();
    expect(value, greaterThan(75));
    expect(scroll.offset, 0);
  });

  testWidgets('the keys change it', (t) async {
    await pump(t, tall(slider(step: 10)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    for (final (key, next) in [
      (LogicalKeyboardKey.arrowUp, 60),
      (LogicalKeyboardKey.arrowDown, 50),
      (LogicalKeyboardKey.end, 100),
      (LogicalKeyboardKey.home, 0),
    ]) {
      await t.sendKeyEvent(key);
      await t.pump();
      expect(value, next, reason: key.keyLabel);
    }
  });

  testWidgets('it is 240 tall where nothing says how tall, and as large as its '
      'style', (t) async {
    await pump(
      t,
      SingleChildScrollView(child: slider(size: Fluent2SliderSize.small)),
    );
    expect(t.getSize(find.byType(Fluent2Slider)), const Size(24, 240));
    const room = EdgeInsets.fromLTRB(1, 40, 3, 20);
    await pump(
      t,
      tall(
        slider(
          style: const Fluent2Style(
            padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(room),
          ),
        ),
      ),
    );
    final box = t.getRect(find.byType(Fluent2Slider));
    await t.tapAt(box.topCenter + const Offset(0, 40 + 70));
    await t.pump();
    // The middle of the 140 that the padding leaves.
    expect(value, closeTo(50, 1));
  });

  group('drawn', () {
    // The pixels of a slider, and how wide they are.
    Future<(Uint8List, int)> shot(WidgetTester t) async {
      final image = (await t.runAsync(
        () => t
            .renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey(1)))
            .toImage(pixelRatio: 2),
      ))!;
      final data = (await t.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawStraightRgba),
      ))!;
      final width = image.width;
      image.dispose();
      return (data.buffer.asUint8List(), width);
    }

    for (final device in _devices) {
      testWidgets('on ${device.name} it is as a lying one, with the light on '
          'its thumb from above', (t) async {
        Future<(Uint8List, int)> draw(Axis axis) async {
          final upright = axis == Axis.vertical;
          await pump(
            t,
            RepaintBoundary(
              key: const ValueKey(1),
              child: SizedBox(
                width: upright ? 32 : 200,
                height: upright ? 200 : 32,
                child: slider(axis: axis),
              ),
            ),
            device: device,
          );
          return shot(t);
        }

        final (lying, wide) = await draw(Axis.horizontal);
        final (upright, narrow) = await draw(Axis.vertical);
        List<int> at(Uint8List of, int width, double x, double y) {
          final i = ((y * 2).floor() * width + (x * 2).floor()) * 4;
          return of.sublist(i, i + 4);
        }

        // The line: filled below the thumb, as it is before a lying one.
        expect(
          at(upright, narrow, 16, 170),
          at(lying, wide, 30, 16),
          reason: 'below',
        );
        expect(
          at(upright, narrow, 16, 30),
          at(lying, wide, 170, 16),
          reason: 'above',
        );
        // The thumb, to just inside its edge.
        for (var dy = -8.0; dy <= 8; dy += 0.5) {
          for (var dx = -8.0; dx <= 8; dx += 0.5) {
            if (dx * dx + dy * dy > 8 * 8) continue;
            final a = at(lying, wide, 100 + dx, 16 + dy);
            final b = at(upright, narrow, 16 + dx, 100 + dy);
            for (var i = 0; i < 4; i++) {
              expect(b[i], closeTo(a[i], 24), reason: '$dx, $dy: $a, $b');
            }
          }
        }
      });
    }
  });
}
