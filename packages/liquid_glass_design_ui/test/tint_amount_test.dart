import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// How tinted all glass is (GlassScope.tintAmount), as Apple's Tint Amount slider in Settings > Appearance > Liquid Glass.
void main() {
  SceneBinding.instance;
  const middle = Offset(220, 240);

  // Glass over stripes 24 points wide, black and white, on a page as given.
  Widget striped({
    Key? key,
    double? amount,
    Brightness brightness = Brightness.light,
    bool? dense,
    bool contrast = false,
    bool plain = false,
    GlassStyle? style,
  }) => stage(
    GlassScope(
      tintAmount: amount,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: plain ? const SizedBox() : const _Stripes()),
          Glass(key: key, child: const SizedBox(width: 200, height: 64)),
        ],
      ),
    ),
    brightness: brightness,
    dense: dense,
    contrast: contrast,
    style: style,
  );

  // How far apart the brightest and the darkest of the glass's middle are, and how bright it is on average: across 120 points of its middle
  // row, clear of its rim.
  Future<({double spread, double mean})> through(WidgetTester t) async {
    final seen = await see(t, const Duration(milliseconds: 100));
    var lo = 255.0, hi = 0.0, sum = 0.0;
    for (var x = -60; x <= 60; x++) {
      final y = seen.at(middle + Offset(x.toDouble(), 0));
      lo = y < lo ? y : lo;
      hi = y > hi ? y : hi;
      sum += y;
    }
    return (spread: hi - lo, mean: sum / 121);
  }

  testWidgets('at 0 the glass is as with no amount, to the pixel', (t) async {
    await ready(t);
    for (final brightness in Brightness.values) {
      for (final (name, style) in [
        ('default', GlassStyle.standard),
        ('ice', GlassStyle.ice),
        ('soap bubble', GlassStyle.soapBubble),
      ]) {
        final key = ValueKey('${brightness.name} $name');
        await t.pumpWidget(
          striped(key: key, brightness: brightness, style: style),
        );
        await t.pumpAndSettle();
        final none = await see(t);
        await t.pumpWidget(
          striped(key: key, amount: 0, brightness: brightness, style: style),
        );
        await t.pumpAndSettle();
        expect(
          (await see(t)).changed(none, by: 0),
          Rect.zero,
          reason: '${brightness.name} $name',
        );
      }
    }
  });

  testWidgets(
    'towards the clear end more of the page shows through the glass, towards the tinted end less, and by day the glass gets lighter',
    (t) async {
      await ready(t);
      for (final brightness in Brightness.values) {
        final seen = <double, ({double spread, double mean})>{};
        for (final amount in [-1.0, 0.0, 1.0]) {
          await t.pumpWidget(striped(amount: amount, brightness: brightness));
          seen[amount] = await through(t);
        }
        final reason = '${brightness.name}: $seen';
        expect(
          seen[-1]!.spread,
          greaterThan(seen[0]!.spread + 4),
          reason: reason,
        );
        expect(
          seen[0]!.spread,
          greaterThan(seen[1]!.spread + 4),
          reason: reason,
        );
        if (brightness == Brightness.light) {
          expect(seen[1]!.mean, greaterThan(seen[0]!.mean + 4), reason: reason);
        }
      }
    },
  );

  testWidgets('with Reduce Transparency the amount changes nothing', (t) async {
    await ready(t);
    await t.pumpWidget(striped(amount: 0, dense: true));
    final zero = await see(t, const Duration(milliseconds: 100));
    for (final amount in [-1.0, 1.0]) {
      await t.pumpWidget(striped(amount: amount, dense: true));
      expect(
        (await see(t, const Duration(milliseconds: 100))).changed(zero, by: 0),
        Rect.zero,
        reason: '$amount',
      );
    }
  });

  testWidgets(
    'with Increase Contrast only the frost follows the amount: the tone stays',
    (t) async {
      await ready(t);
      Future<({double spread, double mean})> at(
        double amount, {
        bool plain = false,
      }) async {
        await t.pumpWidget(
          striped(amount: amount, contrast: true, plain: plain),
        );
        return through(t);
      }

      final tones = [
        for (final a in [-1.0, 0.0, 1.0]) (await at(a, plain: true)).mean,
      ];
      expect(tones[0], closeTo(tones[1], 1), reason: '$tones');
      expect(tones[2], closeTo(tones[1], 1), reason: '$tones');
      expect((await at(-1)).spread, greaterThan((await at(1)).spread + 4));
    },
  );

  testWidgets(
    'a scope inside the page that sets no amount keeps the one around it',
    (t) async {
      await ready(t);
      // The same page in a scope of its own inside one with the amount, which sets it again or leaves it to the one around it.
      Widget page({required double outer, double? inner}) => stage(
        GlassScope(
          tintAmount: outer,
          child: GlassScope(
            tintAmount: inner,
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: _Stripes()),
                Glass(
                  key: Key('glass'),
                  child: SizedBox(width: 200, height: 64),
                ),
              ],
            ),
          ),
        ),
      );
      Future<Seen> shot(Widget page) async {
        await t.pumpWidget(page);
        await t.pumpAndSettle();
        return see(t);
      }

      final own = await shot(page(outer: 1, inner: 1));
      expect((await shot(page(outer: 1))).changed(own, by: 0), Rect.zero);
      expect(
        (await shot(page(outer: 0))).changed(own),
        isNot(Rect.zero),
        reason: 'the amount shows',
      );
    },
  );

  testWidgets(
    'a new amount draws the glass again, and nothing on the page builds or paints again',
    (t) async {
      await ready(t);
      final amount = ValueNotifier<double>(0);
      addTearDown(amount.dispose);
      var builds = 0;
      _Stripes.paints = 0;
      await t.pumpWidget(
        stage(
          ValueListenableBuilder<double>(
            valueListenable: amount,
            builder: (context, value, child) =>
                GlassScope(tintAmount: value, child: child),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(child: _Stripes()),
                Builder(
                  builder: (context) {
                    builds++;
                    return const Glass(child: SizedBox(width: 200, height: 64));
                  },
                ),
              ],
            ),
          ),
        ),
      );
      final before = await see(t, const Duration(milliseconds: 100));
      final (paints, built) = (_Stripes.paints, builds);
      amount.value = 1;
      final after = await see(t, const Duration(milliseconds: 100));
      expect(
        after.changed(before),
        isNot(Rect.zero),
        reason: 'the glass changes',
      );
      expect(_Stripes.paints, paints, reason: 'the page paints nothing again');
      expect(builds, built, reason: 'nothing on the page builds again');
    },
  );
}

// Upright stripes 24 points wide, black and white.
class _Stripes extends StatelessWidget {
  const _Stripes();

  static int paints = 0;

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _StripesPainter());
}

class _StripesPainter extends CustomPainter {
  const _StripesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _Stripes.paints++;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 48) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 24, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) => false;
}
