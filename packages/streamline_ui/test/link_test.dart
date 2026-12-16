// A link's states: its words read over the lamp by day and by night, the
// reflection comes with a mouse alone, and held it never goes dim.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

const _ground = Key('ground');

Future<void> _pump(WidgetTester tester, Brightness b) async {
  await tester.pumpWidget(
    StreamlineApp(
      brightness: b,
      home: Builder(
        builder: (context) => RepaintBoundary(
          key: _ground,
          child: ColoredBox(
            color: StreamlineTheme.of(context).colors.page,
            child: Center(
              child: StreamlineLink(
                onPressed: () {},
                child: const Text('Conditions of carriage'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<ByteData> _shot(WidgetTester tester, {double scale = 1}) async {
  final o = tester.renderObject<RenderRepaintBoundary>(find.byKey(_ground));
  return (await tester.runAsync(() async {
    final image = await o.toImage(pixelRatio: scale);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
}

Color _at(ByteData d, Offset p, {double scale = 1}) {
  final q = p * scale;
  final i = (q.dy.round() * (800 * scale).round() + q.dx.round()) * 4;
  return Color.fromARGB(
    255,
    d.getUint8(i),
    d.getUint8(i + 1),
    d.getUint8(i + 2),
  );
}

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

Color _ink(WidgetTester tester) => tester
    .renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Conditions of carriage'),
        matching: find.byType(RichText),
      ),
    )
    .text
    .style!
    .color!;

void main() {
  setUpAll(streamlineLoadFonts);

  for (final b in Brightness.values) {
    testWidgets('${b.name}: its words read over the focus lamp', (
      tester,
    ) async {
      await _pump(tester, b);
      final rest = await _shot(tester);
      final words = tester.getRect(find.text('Conditions of carriage'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lit = await _shot(tester);
      // Just before the words, where the lamp is as bright as behind them.
      for (var y = words.top; y <= words.bottom; y++) {
        expect(
          _contrast(_ink(tester), _at(lit, Offset(words.left - 2, y))),
          greaterThanOrEqualTo(4.5),
        );
      }
      // The lamp itself shows under them, without its colour too.
      var most = 1.0;
      for (var y = words.bottom; y < words.bottom + 12; y++) {
        final p = Offset(words.center.dx, y);
        final k = _contrast(_at(lit, p), _at(rest, p));
        if (k > most) most = k;
      }
      expect(most, greaterThan(3));
    });

    testWidgets('${b.name}: a mouse brings the reflection, a finger none', (
      tester,
    ) async {
      await _pump(tester, b);
      final rest = await _shot(tester);
      final at = tester.getCenter(find.byType(StreamlineLink));
      int changed(ByteData d) {
        var n = 0;
        for (var dx = -60; dx <= 60; dx++) {
          for (var dy = -10; dy <= 10; dy++) {
            final p = at + Offset(dx.toDouble(), dy.toDouble());
            if (_at(d, p) != _at(rest, p)) n++;
          }
        }
        return n;
      }

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(at);
      await tester.pumpAndSettle();
      final hovered = await _shot(tester);
      expect(changed(hovered), greaterThan(200));
      // The underline under the pointer, lit, against the ground by it: fine
      // enough to see the ink between its soft edges.
      final fine = await _shot(tester, scale: 4);
      final words = tester.getRect(find.text('Conditions of carriage'));
      var ink = 1.0;
      for (var y = words.top; y < words.bottom; y += 0.25) {
        final k = _contrast(
          _at(fine, Offset(at.dx, y), scale: 4),
          _at(fine, Offset(at.dx, words.bottom + 2), scale: 4),
        );
        if (k > ink) ink = k;
      }
      expect(ink, greaterThanOrEqualTo(4.5));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(changed(await _shot(tester)), 0);
      await mouse.removePointer();
    });
  }

  testWidgets('a dead link has no underline', (tester) async {
    await tester.pumpWidget(
      const StreamlineApp(
        home: Center(
          child: StreamlineLink(
            onPressed: null,
            child: Text('Conditions of carriage'),
          ),
        ),
      ),
    );
    final words = tester.renderObject<RenderParagraph>(find.byType(RichText));
    expect(words.text.style!.decoration, TextDecoration.none);
  });

  testWidgets('held, its ink deepens by day and lights by night', (
    tester,
  ) async {
    for (final b in Brightness.values) {
      await _pump(tester, b);
      final rest = _ink(tester).computeLuminance();
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(StreamlineLink)),
      );
      await tester.pumpAndSettle();
      final held = _ink(tester).computeLuminance();
      expect(held, b == Brightness.light ? lessThan(rest) : greaterThan(rest));
      await finger.up();
      await tester.pumpAndSettle();
    }
  });
}
