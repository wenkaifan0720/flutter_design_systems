// The emitter is a part's own bottom edge: focus burns it into a bar across
// the straight width, and nothing is drawn under a part.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:hologram_ui/src/material/surface.dart'
    show hologramEmitter, hologramEmitterDepth;

import 'support.dart';

/// What [surface] paints, as (rect, paint) pairs in its own coordinates.
List<(Rect, Paint)> _painted(RenderHologramSurface surface) {
  final canvas = TestRecordingCanvas();
  surface.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawRect)
        (
          call.invocation.positionalArguments[0] as Rect,
          call.invocation.positionalArguments[1] as Paint,
        )
      else if (call.invocation.memberName == #drawRRect)
        (
          (call.invocation.positionalArguments[0] as RRect).outerRect,
          call.invocation.positionalArguments[1] as Paint,
        ),
  ];
}

RenderHologramSurface _surface(WidgetTester tester, Finder of) =>
    tester.renderObject<RenderHologramSurface>(
      find.descendant(of: of, matching: find.byType(HologramSurface)).first,
    );

/// The bar focus burns: the painted rect whose top lies in the bottom few
/// pixels and that is no taller than the burn.
(Rect, Paint)? _bar(RenderHologramSurface surface) {
  final h = surface.size.height;
  for (final (rect, paint) in _painted(surface)) {
    if (rect.top >= h - hologramEmitterDepth - 0.01 &&
        rect.bottom <= h + 0.01) {
      return (rect, paint);
    }
  }
  return null;
}

void main() {
  setUpAll(loadSora);

  test('the emitter is the straight part of the bottom edge', () {
    expect(
      hologramEmitter(const Size(300, 40), 10),
      const Rect.fromLTRB(10, 37.5, 290, 40),
    );
    // A pill's straight part, half its width at the least.
    expect(
      hologramEmitter(const Size(120, 40), 99),
      const Rect.fromLTRB(20, 37.5, 100, 40),
    );
    expect(
      hologramEmitter(const Size(40, 40), 20),
      const Rect.fromLTRB(10, 37.5, 30, 40),
    );
  });

  testWidgets('a field\'s focus burns its bottom edge across the straight '
      'width', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpHost(
      tester,
      SizedBox(
        width: 300,
        child: HologramTextField(labelText: 'Title', focusNode: focus),
      ),
    );
    final field = find.byType(HologramTextField);
    expect(_bar(_surface(tester, field)), isNull, reason: 'at rest');

    focus.requestFocus();
    await tester.pumpAndSettle();
    final surface = _surface(tester, field);
    final size = surface.size;
    final r = surface.light.radius;
    final (rect, paint) = _bar(surface)!;
    expect(
      rect,
      Rect.fromLTRB(r, size.height - 2.5, size.width - r, size.height),
    );
    expect(rect.width, size.width - 2 * r, reason: 'not a short bar');
    expect(rect.center.dx, size.width / 2, reason: 'centred');
    expect(paint.color.a, 1);
  });

  testWidgets('error and focus together: the bar burns in the error\'s light', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpHost(
      tester,
      SizedBox(
        width: 300,
        child: HologramTextField(
          labelText: 'Work note',
          errorText: 'Write what you worked on.',
          focusNode: focus,
        ),
      ),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    final surface = _surface(tester, find.byType(HologramTextField));
    final danger = HologramColors.night().toneLight(HologramTone.danger);
    expect(surface.light.light.r, closeTo(danger.r, 1e-6));
    expect(surface.light.light.g, closeTo(danger.g, 1e-6));
    final (rect, paint) = _bar(surface)!;
    final r = surface.light.radius;
    expect(rect.left, r);
    expect(rect.right, surface.size.width - r);
    expect(paint.color.r, closeTo(danger.r, 1e-6));
    expect(paint.color.g, closeTo(danger.g, 1e-6));
    expect(paint.color.b, closeTo(danger.b, 1e-6));
    expect(paint.color.a, 1);
  });

  for (final brightness in Brightness.values) {
    testWidgets('stacked cards (${brightness.name}): nothing is drawn under '
        'a card, the light lies in its shape', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HologramCard(
                  child: SizedBox(height: 60, width: double.infinity),
                ),
                SizedBox(height: 16),
                HologramCard(
                  child: SizedBox(height: 60, width: double.infinity),
                ),
              ],
            ),
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final cards = find.byType(HologramCard);
      expect(cards, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final surface = _surface(tester, cards.at(i));
        final painted = _painted(surface);
        expect(painted, isNotEmpty);
        for (final (rect, _) in painted) {
          expect(rect.bottom, lessThanOrEqualTo(surface.size.height));
          expect(rect.top, greaterThanOrEqualTo(0));
        }
        // At rest its base burns the bottom edge a little, inside the
        // shape, across the straight width.
        final r = surface.light.radius;
        final base = painted.last.$1;
        expect(base.bottom, surface.size.height);
        expect(base.height, lessThan(hologramEmitterDepth));
        expect(base.left, r);
        expect(base.right, surface.size.width - r);
        expect(painted.last.$2.color.a, lessThan(1));
      }
    });
  }
}
