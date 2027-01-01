import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

void main() {
  const marks = Key('marks');
  final chosen = <String>[];
  var open = false;

  // A menu in the top right corner: three rows of 42 points, 10 from its sides, the last one out of use.
  Future<void> pump(
    WidgetTester t, {
    bool first = false,
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    chosen.clear();
    open = first;
    Widget row(String name, {bool on = true}) => GlassRow(
      onTap: on ? () => chosen.add(name) : null,
      child: SizedBox(height: 42, child: Text(name)),
    );
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: Overlay.wrap(
                child: Align(
                  alignment: Alignment.topRight,
                  child: StatefulBuilder(
                    builder: (context, set) => GlassUnfold(
                      open: open,
                      onOpenChanged: (on) => set(() => open = on),
                      content: (context) => SizedBox(
                        width: 250,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: GlassRows(
                            key: marks,
                            color: const Color(0x80000000),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                row('a'),
                                row('b'),
                                row('off', on: false),
                              ],
                            ),
                          ),
                        ),
                      ),
                      child: const SizedBox(width: 52, height: 42),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  const button = Offset(774, 21),
      a = Offset(700, 31),
      b = Offset(700, 73),
      off = Offset(700, 115),
      beside = Offset(700, 400);

  // Where the mark is in the rows and how strong, or null.
  (Rect, double)? mark(WidgetTester t) {
    final paint =
        find
                .descendant(
                  of: find.byKey(marks),
                  matching: find.byType(CustomPaint),
                )
                .evaluate()
                .first
                .renderObject!
            as RenderCustomPaint;
    final canvas = _Marks();
    paint.painter!.paint(canvas, paint.size);
    return canvas.seen;
  }

  testWidgets('the finger that opens it goes on into a row and chooses it', (
    t,
  ) async {
    await pump(t);
    final finger = await t.startGesture(button);
    // Where no page can scroll, as in a bar, the finger rests .18 s.
    await t.pump(const Duration(milliseconds: 160));
    expect(open, isFalse);
    await t.pump(const Duration(milliseconds: 40));
    expect(open, isTrue);
    await t.pumpAndSettle();
    expect(mark(t), isNull);
    await finger.moveTo(a);
    await t.pumpAndSettle();
    expect(mark(t), (const Rect.fromLTWH(0, 0, 230, 42), .5));
    await finger.moveTo(b);
    await t.pump();
    await t.pump(const Duration(milliseconds: 33));
    expect(mark(t)!.$1.top, inInclusiveRange(15, 27));
    await t.pumpAndSettle();
    expect(mark(t), (const Rect.fromLTWH(0, 42, 230, 42), .5));
    await finger.up();
    await t.pump();
    expect(chosen, ['b']);
    expect(mark(t), isNull);
  });

  testWidgets('let go off the rows, nothing is chosen and it stays open', (
    t,
  ) async {
    for (final at in [button, off, beside]) {
      await pump(t);
      final finger = await t.startGesture(button);
      await t.pump(const Duration(milliseconds: 160));
      await t.pumpAndSettle();
      await finger.moveTo(a);
      await t.pump(const Duration(milliseconds: 50));
      await finger.moveTo(at);
      await t.pumpAndSettle();
      if (at != button) expect(mark(t), isNull);
      if (at == button) await finger.moveTo(beside);
      await finger.up();
      await t.pumpAndSettle();
      expect((open, chosen.length), (true, 0), reason: '$at');
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a finger that leaves at once opens nothing, a mouse does', (
    t,
  ) async {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      await pump(t);
      final g = await t.startGesture(button, kind: kind);
      await t.pump(const Duration(milliseconds: 20));
      await g.moveTo(button + const Offset(-30, 0));
      await t.pump(const Duration(milliseconds: 20));
      await g.moveTo(b);
      await t.pump(const Duration(milliseconds: 500));
      await g.moveTo(b + const Offset(1, 0));
      await t.pump();
      await g.up();
      await t.pumpAndSettle();
      expect(
        (open, chosen.length),
        kind == PointerDeviceKind.mouse ? (true, 1) : (false, 0),
        reason: '$kind',
      );
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a mouse that is already on a row when it opens marks it', (
    t,
  ) async {
    await pump(t);
    final g = await t.startGesture(button, kind: PointerDeviceKind.mouse);
    await g.moveTo(button + const Offset(-30, 0));
    await g.moveTo(b);
    await t.pump();
    await t.pumpAndSettle();
    expect(mark(t), (const Rect.fromLTWH(0, 42, 230, 42), .5));
    await g.up();
    expect(chosen, ['b']);
  });

  testWidgets(
    'a quick tap chooses without a mark, a resting finger shows one',
    (t) async {
      await pump(t, first: true);
      await t.pumpAndSettle();
      var finger = await t.startGesture(a);
      await t.pump(const Duration(milliseconds: 80));
      expect(mark(t), isNull);
      await finger.up();
      expect(chosen, ['a']);
      finger = await t.startGesture(a);
      await t.pump(const Duration(milliseconds: 151));
      await t.pumpAndSettle();
      expect(mark(t)!.$2, .5);
      await finger.moveTo(beside);
      await t.pumpAndSettle();
      expect(mark(t), isNull);
      await finger.up();
      expect(chosen, ['a']);
    },
  );

  testWidgets(
    'a finger that lifts leaves no mark, though the web says it hovers there',
    (t) async {
      await pump(t, first: true);
      await t.pumpAndSettle();
      // On the web a lifted finger is added again where it lifted and hovers there, as a touch.
      final finger = await t.createGesture(kind: PointerDeviceKind.touch);
      await finger.down(b);
      await finger.up();
      await t.pumpAndSettle();
      chosen.clear();
      await finger.addPointer(location: b);
      await finger.moveTo(b + const Offset(0, 1));
      await t.pumpAndSettle();
      expect(mark(t), isNull);
      await finger.moveTo(a);
      await t.pumpAndSettle();
      expect(mark(t), isNull);
      expect(chosen, isEmpty);
    },
  );

  testWidgets(
    'a mouse press marks the row it is on; on a desktop a mouse resting on a row marks it too, half as strongly',
    (t) async {
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        await t.pumpWidget(const SizedBox());
        await pump(t, first: true, platform: platform);
        await t.pumpAndSettle();
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: beside);
        await mouse.moveTo(b);
        await t.pumpAndSettle();
        expect(
          mark(t),
          platform == TargetPlatform.macOS
              ? (const Rect.fromLTWH(0, 42, 230, 42), .25)
              : isNull,
          reason: '$platform',
        );
        await mouse.moveTo(off);
        await t.pumpAndSettle();
        expect(mark(t), isNull);
        await mouse.moveTo(a);
        await t.pumpAndSettle();
        await mouse.down(a);
        await t.pumpAndSettle();
        expect(mark(t), (
          const Rect.fromLTWH(0, 0, 230, 42),
          .5,
        ), reason: '$platform');
        await mouse.up();
        expect(chosen, ['a']);
        await mouse.moveTo(b);
        await t.pumpAndSettle();
        await mouse.moveTo(beside);
        await t.pumpAndSettle();
        expect(mark(t), isNull);
        await mouse.removePointer();
      }
    },
  );
}

class _Marks extends Fake implements Canvas {
  (Rect, double)? seen;

  @override
  void drawRRect(RRect rrect, Paint paint) =>
      seen = (rrect.outerRect, (paint.color.a * 100).round() / 100);
}
