// What lies on a pane of glass changes blurred, and the pane goes over to its size: GlassSwapStyle.blur.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

Widget _pane(
  bool on,
  Widget Function(bool on) says, {
  bool still = false,
  bool around = true,
}) {
  final swap = GlassSwap<bool>(
    value: on,
    style: GlassSwapStyle.blur,
    builder: (context, on) => around
        ? Padding(padding: const EdgeInsets.all(10), child: says(on))
        : says(on),
  );
  return stage(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: Glass(
          shape: const GlassShape.rounded(30),
          child: around
              ? swap
              : Padding(padding: const EdgeInsets.all(10), child: swap),
        ),
      ),
    ),
    color: _white,
  );
}

// A black box at the start, and one at the end once it is [on]; nothing when null.
Widget _box(bool? on) => SizedBox(
  width: 200,
  height: 60,
  child: on == null
      ? null
      : Align(
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: const SizedBox(
            width: 80,
            height: 60,
            child: ColoredBox(color: _black),
          ),
        ),
);

const _old = Offset(160, 240), _new = Offset(280, 240);
// Three points beside the old one.
const _beside = Offset(203, 240);

void main() {
  SceneBinding.instance;

  // How much of the black there is at [p], 0 to 1.
  double share(Seen seen, Seen bare, Offset p) =>
      ((bare.at(p) - seen.at(p)) / bare.at(p)).clamp(0, 1);

  Future<Seen> bare(WidgetTester t) async {
    await ready(t);
    await t.pumpWidget(_pane(false, (_) => _box(null)));
    await t.pumpAndSettle();
    final seen = await see(t);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(_pane(false, _box));
    await t.pumpAndSettle();
    return seen;
  }

  testWidgets('the old blurs away, and then the new clears', (t) async {
    final glass = await bare(t);
    await t.pumpWidget(_pane(true, _box));
    final frames = await film(t, 30);
    double at(int ms, Offset p) => share(frames[ms ~/ 16.67], glass, p);
    expect(at(100, _new), lessThan(.05));
    expect(at(170, _old), lessThan(.1));
    expect(at(320, _new), greaterThan(.9));
    for (final (i, seen) in frames.indexed) {
      expect(
        math.min(share(seen, glass, _old), share(seen, glass, _new)),
        lessThan(.3),
        reason: 'frame $i: the two are not read over each other',
      );
    }
    expect(at(0, _beside), lessThan(.03));
    expect(at(40, _beside), greaterThan(.1), reason: 'it is blurred');
    await t.pumpAndSettle();
    final seen = await see(t);
    expect(share(seen, glass, _new), greaterThan(.95));
    expect(share(seen, glass, _old), lessThan(.02));
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('turned back half way it goes back without a jump', (t) async {
    final glass = await bare(t);
    await t.pumpWidget(_pane(true, _box));
    var last = (await film(t, 9)).last;
    for (var i = 0; i < 30; i++) {
      if (i == 0 || i == 5) await t.pumpWidget(_pane(i == 5, _box));
      final seen = await see(t);
      for (final p in [_old, _new]) {
        expect(
          (share(seen, glass, p) - share(last, glass, p)).abs(),
          lessThan(.25),
          reason: 'frame $i at $p',
        );
      }
      last = seen;
    }
    await t.pumpAndSettle();
    expect(share(await see(t), glass, _new), greaterThan(.95));
  });

  for (final around in [true, false]) {
    testWidgets(
      'it is cut at the outline of the pane, ${around ? 'with' : 'in'} its padding',
      (t) async {
        await ready(t);
        Widget says(bool on) => SizedBox(
          width: on ? 260 : 60,
          height: on ? 90 : 40,
          child: ColoredBox(
            color: on ? const Color(0xFFFF0000) : const Color(0x00000000),
          ),
        );
        await t.pumpWidget(_pane(false, says, around: around));
        await t.pumpAndSettle();
        final from = t.getSize(find.byType(Glass)).width;
        await t.pumpWidget(_pane(true, says, around: around));
        var most = 0;
        final wide = <double>[];
        for (var i = 0; i < 40; i++) {
          final seen = await see(t), pane = t.getRect(find.byType(Glass));
          wide.add(pane.width);
          for (final p in [
            pane.centerLeft - const Offset(4, 0),
            pane.centerRight + const Offset(4, 0),
            pane.topLeft + const Offset(2, 2),
            pane.bottomRight - const Offset(2, 2),
          ]) {
            final [r, _, b] = seen.colour(p);
            expect(r - b, lessThan(12), reason: 'frame $i at $p of $pane');
          }
          final [r, _, b] = seen.colour(pane.center);
          most = math.max(most, r - b);
        }
        expect(most, greaterThan(200));
        // The pane sets off at once, and swings a little past its new size.
        expect(wide[6], inExclusiveRange(from + 40, 280));
        expect(wide.reduce(math.max), inExclusiveRange(283, 300));
        await t.pumpAndSettle();
        expect(t.getSize(find.byType(Glass)).width, 280);
      },
    );
  }

  testWidgets(
    'with Reduce Motion the size is there at once, and nothing blurs',
    (t) async {
      final glass = await bare(t);
      Widget says(bool on) => _box(on);
      await t.pumpWidget(_pane(false, says, still: true));
      await t.pumpAndSettle();
      await t.pumpWidget(_pane(true, says, still: true));
      for (final (i, seen) in (await film(t, 30)).indexed) {
        expect(share(seen, glass, _beside), lessThan(.03), reason: 'frame $i');
      }
      await t.pumpAndSettle();
      expect(share(await see(t), glass, _new), greaterThan(.95));
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'words in a quieter tone come to rest without a jump, ${brightness.name}',
      (t) async {
        await ready(t);
        Widget at(bool on) => stage(
          Glass(
            brightness: brightness,
            child: GlassSwap<bool>(
              value: on,
              style: GlassSwapStyle.blur,
              builder: (context, on) => Padding(
                padding: const EdgeInsets.all(20),
                child: DefaultGlassTextTone(
                  tone: GlassTextTone.secondary,
                  child: Text(
                    on ? 'MMMM' : 'MM',
                    style: const TextStyle(fontSize: 40),
                  ),
                ),
              ),
            ),
          ),
          color: brightness == Brightness.dark ? _black : _white,
        );
        await t.pumpWidget(at(false));
        await t.pumpAndSettle();
        await t.pumpWidget(at(true));
        final frames = await film(t, 45);
        const word = Offset(200, 240);
        for (var i = 15; i < frames.length; i++) {
          expect(
            (frames[i].at(word) - frames[i - 1].at(word)).abs(),
            lessThan(20),
            reason:
                'frame $i, ${frames[i - 1].at(word)} to ${frames[i].at(word)}',
          );
        }
      },
    );
  }
}
