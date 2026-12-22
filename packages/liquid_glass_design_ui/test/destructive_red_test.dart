import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The red of a command that destroys something, in a menu and on an alert's answer, keeps the system red's hue while its shade follows the
// glass under it, as Apple's does over white, grey, near-black and photographs: by day .38 of the glass's shade and 20 levels, by night .54
// of it and 117. With more contrast it is the red for more contrast itself.
void main() {
  SceneBinding.instance;

  // Shade as the colour blend reads it, 0 to 255.
  double shade(List<num> c) => .3 * c[0] + .59 * c[1] + .11 * c[2];

  // [hue] at [l], as the colour blend sets it.
  List<double> withShade(List<num> hue, double l) {
    final d = l - shade(hue);
    var c = [for (final v in hue) v + d];
    final low = c.reduce(math.min), high = c.reduce(math.max);
    if (low < 0) c = [for (final v in c) l + (v - l) * l / (l - low)];
    if (high > 255) {
      c = [for (final v in c) l + (v - l) * (255 - l) / (high - l)];
    }
    return c;
  }

  void expectRed(
    List<int> word,
    List<int> glass, {
    required bool dark,
    bool contrast = false,
    required String what,
  }) {
    final List<num> hue = contrast
        ? (dark ? const [255, 132, 136] : const [229, 19, 42])
        : (dark ? const [255, 66, 69] : const [255, 56, 60]);
    final g = shade(glass),
        l = contrast
            ? shade(hue)
            : (dark ? .46 * 255 + .54 * g : .62 * 32 + .38 * g),
        want = withShade(hue, l);
    for (var c = 0; c < 3; c++) {
      expect(
        word[c],
        closeTo(want[c], 4),
        reason: '$what, channel $c: glass $glass, word $word, want $want',
      );
    }
  }

  Widget menu() => Overlay.wrap(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: GlassMenu(
          items: [
            GlassMenuItem(label: 'Copy', onSelected: () {}),
            GlassMenuItem(label: 'XXXX', destructive: true, onSelected: () {}),
          ],
          child: const SizedBox.square(key: Key('button'), dimension: 48),
        ),
      ),
    ),
  );

  for (final (dark, contrast, page) in const [
    (false, false, 0xFFFFFFFF),
    (false, false, 0xFF808080),
    (false, false, 0xFF7A2E2E),
    (true, false, 0xFF101010),
    (true, false, 0xFF808080),
    (true, false, 0xFF7A2E2E),
    (false, true, 0xFF808080),
    (true, true, 0xFF101010),
  ]) {
    final look =
        '${dark ? 'by night' : 'by day'}${contrast ? ' with more contrast' : ''}'
        ' over ${page.toRadixString(16)}';
    testWidgets("a menu's red follows the glass, $look", (t) async {
      await ready(t, size: const Size(440, 600));
      await t.pumpWidget(
        stage(
          menu(),
          color: Color(page),
          brightness: dark ? Brightness.dark : Brightness.light,
          contrast: contrast,
          size: const Size(440, 600),
        ),
      );
      await t.tap(find.byKey(const Key('button')), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(find.text('XXXX'), findsOneWidget);
      final s = await see(t),
          box = t.getRect(find.text('XXXX')),
          y = box.center.dy;
      // The letters are solid squares, 17 points each.
      expectRed(
        s.colour(Offset(box.left + 8, y)),
        s.colour(Offset(box.left + 68 + 12, y)),
        dark: dark,
        contrast: contrast,
        what: look,
      );
    });
  }

  for (final (dark, page) in const [
    (false, 0xFFFFFFFF),
    (false, 0xFF7A2E2E),
    (true, 0xFF101010),
    (true, 0xFF7A2E2E),
  ]) {
    final look =
        '${dark ? 'by night' : 'by day'} over ${page.toRadixString(16)}';
    testWidgets("an alert's red follows the glass, $look", (t) async {
      await ready(t, size: const Size(440, 956));
      t.platformDispatcher.platformBrightnessTestValue = dark
          ? Brightness.dark
          : Brightness.light;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => GlassScope(child: child!),
          home: Builder(
            builder: (context) => ColoredBox(
              color: Color(page),
              child: Center(
                child: GestureDetector(
                  key: const Key('source'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showGlassAlert(
                    context,
                    title: 'Delete this photograph?',
                    actions: [
                      GlassAlertAction(
                        label: 'Cancel',
                        cancel: true,
                        onPressed: () {},
                      ),
                      GlassAlertAction(
                        label: 'XXXX',
                        destructive: true,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: const SizedBox.square(dimension: 44),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('source')));
      await t.pumpAndSettle();
      final s = await see(t), box = t.getRect(find.text('XXXX'));
      expectRed(
        s.colour(box.center),
        s.colour(box.centerRight + const Offset(12, 0)),
        dark: dark,
        what: look,
      );
    });
  }

  testWidgets("a context menu's red is laid on the glass the same way", (
    t,
  ) async {
    await ready(t, size: const Size(440, 956));
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => GlassScope(child: child!),
        home: ColoredBox(
          color: const Color(0xFF808080),
          child: Center(
            child: GlassContextMenu(
              items: [
                GlassMenuItem(label: 'Copy', onSelected: () {}),
                GlassMenuItem(
                  label: 'XXXX',
                  destructive: true,
                  onSelected: () {},
                ),
              ],
              child: const ColoredBox(
                key: Key('tile'),
                color: Color(0xFFFF9F0A),
                child: SizedBox(width: 120, height: 80),
              ),
            ),
          ),
        ),
      ),
    );
    final g = await t.startGesture(t.getCenter(find.byKey(const Key('tile'))));
    await t.pump(const Duration(milliseconds: 800));
    await g.up();
    await t.pumpAndSettle();
    final s = await see(t), box = t.getRect(find.text('XXXX'));
    expectRed(
      s.colour(Offset(box.left + 8, box.center.dy)),
      s.colour(Offset(box.left + 68 + 12, box.center.dy)),
      dark: false,
      what: 'context menu',
    );
  });
}
