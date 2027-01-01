import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A sheet that all but reaches the full height is as at that: opaque, as wide as the screen and on its foot. Apple's on an iPhone Air
// (simulator, iOS 27.2; 420 by 912, 68 over the full height, a keyboard of 347): with 800 points it is, with 790 it is glass 8 in from the
// sides; with the keyboard up the half-height one is, 77.3 from the top, and one of 450 points is glass, 104.7 from it.
void main() {
  SceneBinding.instance;
  const size = Size(420, 912), page = Color(0xFF0000FF);
  final keys = ValueNotifier<double>(0);
  setUp(() => keys.value = 0);

  Future<void> show(
    WidgetTester t,
    List<double>? heights, {
    double own = 300,
    bool calm = false,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: ValueListenableBuilder<double>(
          valueListenable: keys,
          builder: (context, k, child) => MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: EdgeInsets.only(top: 68, bottom: math.max(34 - k, 0)),
              viewPadding: const EdgeInsets.only(top: 68, bottom: 34),
              viewInsets: EdgeInsets.only(bottom: k),
              disableAnimations: calm,
            ),
            child: child!,
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: ColoredBox(
                color: page,
                child: Overlay.wrap(
                  child: GlassSheet(
                    open: true,
                    onOpenChanged: (_) {},
                    heights: heights,
                    content: (_) => SizedBox(
                      height: heights == null ? own : null,
                      child: const Align(
                        key: Key('all'),
                        alignment: Alignment.topCenter,
                        child: GlassTextField(
                          autofocus: true,
                          semanticLabel: 'Name',
                        ),
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Rect sheet(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.byKey(const Key('all')),
          matching: find.byType(RepaintBoundary),
        )
        .first,
  );

  // The keyboard as iOS moves it, a frame at a time; where the sheet was at each.
  Future<List<Rect>> move(WidgetTester t, double from, double to) async {
    final seen = <Rect>[];
    for (var i = 1; i <= 40; i++) {
      final s = i / 60 * 24;
      keys.value = to + (from - to) * (1 + s) * math.exp(-s);
      await t.pump(const Duration(microseconds: 16667));
      seen.add(sheet(t));
    }
    keys.value = to;
    await t.pumpAndSettle();
    return seen;
  }

  // Whether the page's blue shows through it over its foot, off the field.
  Future<bool> opaque(WidgetTester t) async {
    final seen = await see(t),
        at = seen.colour(Offset(210, sheet(t).top + 150));
    return at.every((c) => c == 0xFF);
  }

  void isAt(WidgetTester t, double top, {required bool full}) {
    final it = sheet(t);
    expect(it.top, closeTo(top, .4));
    expect(it.left, full ? 0 : 8);
    expect(it.right, full ? 420 : 412);
    expect(it.bottom, full ? 912 : 904);
  }

  for (final (height, top, full) in [
    (770.0, 130.6, false),
    (790.0, 111.4, false),
    (800.0, 78.0, true),
    (808.0, 70.0, true),
    // A share of the 810 points above the safe area.
    (.3, 637.6, false),
    (.56, 434.9, false),
  ]) {
    testWidgets('at rest with a height of $height', (t) async {
      await show(t, [height]);
      isAt(t, top, full: full);
      expect(await opaque(t), full);
    });
  }

  for (final (height, top, full) in [
    (243.0, 303.8, false),
    (450.0, 104.7, false),
    (453.667, 77.3, true),
  ]) {
    testWidgets('with a keyboard, $height points without it', (t) async {
      await show(t, [height]);
      final rest = sheet(t);
      isAt(t, 904 - (height + 34) * 404 / 420, full: false);
      final came = await move(t, 0, 347);
      isAt(t, top, full: full);
      expect(await opaque(t), full);
      // It comes out to the sides in step with its way up.
      for (final it in came) {
        final up = (rest.top - it.top) / (rest.top - top);
        expect(it.left, closeTo(full ? 8 * (1 - up) : 8, 1), reason: '$it');
      }
      await move(t, 347, 0);
      expect(sheet(t), rectMoreOrLessEquals(rest, epsilon: .1));
      expect(await opaque(t), isFalse);
    });
  }

  testWidgets('one of several heights is raised at its highest', (t) async {
    await show(t, const [243, 453.667]);
    await move(t, 0, 347);
    isAt(t, 77.3, full: true);
    expect(await opaque(t), isTrue);
    await move(t, 347, 0);
    isAt(t, 904 - 277 * 404 / 420, full: false);
  });

  testWidgets('one as high as its content, at rest and with a keyboard', (
    t,
  ) async {
    await show(t, null, own: 834);
    isAt(t, 78, full: true);
    expect(await opaque(t), isTrue);
    await show(t, null, own: 487.667);
    isAt(t, 434.9, full: false);
    await move(t, 0, 347);
    isAt(t, 77.3, full: true);
    expect(await opaque(t), isTrue);
  });

  testWidgets('a lower keyboard than expected leaves it glass', (t) async {
    await show(t, const [453.667]);
    await move(t, 0, 292);
    expect(sheet(t).left, 8);
    expect(await opaque(t), isFalse);
  });

  testWidgets('with Reduce Motion it is there at once', (t) async {
    await show(t, const [453.667], calm: true);
    keys.value = 347;
    await t.pump();
    await t.pump();
    isAt(t, 77.3, full: true);
  });
}
