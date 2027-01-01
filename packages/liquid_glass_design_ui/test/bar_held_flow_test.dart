import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// Two pieces of glass side by side in a bar flow together while a finger holds one of them, as on an iPhone, and are apart again after it.
void main() {
  SceneBinding.instance;
  const phone = Size(420, 912), icon = SizedBox.square(dimension: 18);

  GlassButtonGroup group(List<String> names, [GlassKind kind = .regular]) =>
      GlassButtonGroup(
        kind: kind,
        items: [
          for (final name in names)
            GlassBarItem(icon: icon, semanticLabel: name, onPressed: () {}),
        ],
      );

  // A bar on black; answers the middle of the room between its two pieces.
  Future<Offset> show(
    WidgetTester t, {
    bool foot = false,
    bool still = false,
    TargetPlatform platform = .iOS,
    GlassKind kind = .regular,
  }) async {
    await ready(t, size: phone);
    final groups = [
      group(['One', 'Two']),
      group(['Three'], kind),
    ];
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: stage(
          size: phone,
          color: const Color(0xFF000000),
          brightness: Brightness.dark,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: still),
              child: Align(
                alignment: foot ? Alignment.bottomCenter : Alignment.topCenter,
                child: foot
                    ? GlassToolbar(children: groups)
                    : GlassNavigationBar(trailing: groups),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final two = t.getRect(find.bySemanticsLabel('Two')),
        three = t.getRect(find.bySemanticsLabel('Three'));
    return Offset((two.right + three.left) / 2, two.center.dy);
  }

  // How bright it is before, .1 s and .4 s after a finger came to hold [name], and once it has gone and all rests: 4 points off the middle of the
  // room [between] the pieces, towards the one that rests. The held piece alone doesn't grow as far as that.
  Future<(double, double, double, double)> hold(
    WidgetTester t,
    String name,
    Offset between, {
    PointerDeviceKind kind = .touch,
  }) async {
    final at = between + Offset(name == 'Two' ? 4 : -4, 0),
        before = (await see(t)).at(at);
    final finger = await t.startGesture(
      t.getCenter(find.bySemanticsLabel(name)),
      kind: kind,
    );
    Future<double> after(int frames) async {
      for (var i = 1; i < frames; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      return (await see(t, const Duration(milliseconds: 16))).at(at);
    }

    await t.pump();
    final first = await after(2), joined = await after(23);
    await finger.up();
    await t.pumpAndSettle();
    return (before, first, joined, (await see(t)).at(at));
  }

  for (final foot in [false, true]) {
    testWidgets('in a bar at the ${foot ? 'foot' : 'top'}', (t) async {
      final between = await show(t, foot: foot);
      for (final name in ['Two', 'Three']) {
        final (before, first, joined, after) = await hold(t, name, between);
        expect(before, lessThan(12));
        expect(first, lessThan(12));
        expect(joined, greaterThan(28));
        expect(after, before);
      }
    });
  }

  testWidgets('not with Reduce Motion, a mouse on a Mac, or for clear glass', (
    t,
  ) async {
    for (final (still, platform, kind) in [
      (true, TargetPlatform.iOS, GlassKind.regular),
      (false, TargetPlatform.macOS, GlassKind.regular),
      (false, TargetPlatform.iOS, GlassKind.clear),
    ]) {
      await t.pumpWidget(const SizedBox());
      final between = await show(
        t,
        still: still,
        platform: platform,
        kind: kind,
      );
      final (before, _, joined, _) = await hold(
        t,
        'Two',
        between,
        kind: platform == TargetPlatform.macOS ? .mouse : .touch,
      );
      expect(joined, closeTo(before, 8), reason: '$still $platform $kind');
    }
  });

  testWidgets('it is drawn as before the finger once all rests', (t) async {
    await show(t);
    final before = (await see(t)).rgba.toList();
    final finger = await t.startGesture(
      t.getCenter(find.bySemanticsLabel('Two')),
    );
    await t.pump(const Duration(milliseconds: 300));
    await finger.up();
    await t.pumpAndSettle();
    expect((await see(t)).rgba, before);
  });
}
