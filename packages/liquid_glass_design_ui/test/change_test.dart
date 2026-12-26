import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/change.dart';

void main() {
  setUpAll(loadGlass);

  const light = (
        kind: GlassKind.regular,
        dark: false,
        dense: false,
        contrast: false,
        tint: null,
        fade: null,
        column: false,
        read: false,
        optics: null,
        thin: 0.0,
        glass: true,
        amount: null,
      ),
      dark = (
        kind: GlassKind.regular,
        dark: true,
        dense: false,
        contrast: false,
        tint: null,
        fade: null,
        column: false,
        read: false,
        optics: null,
        thin: 0.0,
        glass: true,
        amount: null,
      );

  testWidgets('one look turns evenly into another', (t) async {
    final change = GlassChange(const TestVSync());
    expect(change.before, isNull);
    final clock = GlassChange(t);
    final shares = <double>[];
    clock.addListener(() => shares.add(clock.share));
    clock.go(light, dark);
    expect(clock.before, light);
    expect(clock.share, 0);
    await t.pump();
    while (clock.before != null) {
      await t.pump(const Duration(milliseconds: 16));
    }
    for (var i = 1; i < shares.length; i++) {
      expect(shares[i], greaterThanOrEqualTo(shares[i - 1]));
      expect(shares[i] - shares[i - 1], lessThan(.12));
    }
    expect(shares.last, 1);
    expect(t.binding.hasScheduledFrame, isFalse);
    change.dispose();
    clock.dispose();
  });

  testWidgets('the light look comes late and leaves early', (t) async {
    final change = GlassChange(t);
    for (final (from, to, share) in [
      (light, dark, .675),
      (dark, light, .325),
    ]) {
      change.go(from, to);
      await t.pump();
      await t.pump(
        Duration(microseconds: (GlassChange.duration * 5e5).round()),
      );
      expect(change.share, closeTo(share, .005));
      await t.pumpAndSettle();
    }
    change.dispose();
  });

  testWidgets('a change of mind goes back from where it is', (t) async {
    final change = GlassChange(t)..go(light, dark);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final was = change.share;
    expect(was, inExclusiveRange(0, .5));
    change.go(dark, light);
    expect(change.before, dark);
    expect(change.share, closeTo(1 - was, 1e-6));
    await t.pumpAndSettle();
    expect(change.before, isNull);
    change.dispose();
  });

  for (final group in [false, true]) {
    for (final still in [false, true]) {
      testWidgets(
        'glass changes ${still ? 'at once without animations' : 'and then rests'}${group ? ', in a group' : ''}',
        (t) async {
          Widget page(GlassKind kind, Brightness brightness) {
            final pane = Glass(
              kind: kind,
              brightness: brightness,
              child: const SizedBox.square(dimension: 48),
            );
            return MediaQuery(
              data: MediaQueryData(disableAnimations: still),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: GlassScope(
                  child: Center(child: group ? GlassGroup(child: pane) : pane),
                ),
              ),
            );
          }

          await t.pumpWidget(page(GlassKind.regular, Brightness.light));
          expect(t.binding.hasScheduledFrame, isFalse);
          for (final (kind, brightness) in [
            (GlassKind.clear, Brightness.light),
            (GlassKind.clear, Brightness.dark),
            (GlassKind.regular, Brightness.light),
          ]) {
            await t.pumpWidget(page(kind, brightness));
            expect(t.binding.hasScheduledFrame, !still);
            final frames = await t.pumpAndSettle(
              const Duration(milliseconds: 16),
            );
            expect(frames * 16, lessThan(GlassChange.duration * 1000 + 50));
          }
        },
      );
    }
  }
}
