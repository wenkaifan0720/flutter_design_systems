import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/change.dart';
import 'package:liquid_glass_design_ui/src/needs.dart';

import 'scene.dart';

// Glass for people who ask their system for less transparency or more contrast.
void main() {
  SceneBinding.instance;
  tearDown(() => SystemNeeds.instance.value = const Needs());

  Widget page(
    Widget child, {
    Color color = const Color(0xFF808080),
    bool? dense,
    bool contrast = false,
    bool none = false,
  }) => MediaQuery(
    data: MediaQueryData(
      size: const Size(440, 480),
      highContrast: contrast,
      disableAnimations: none,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        reduceTransparency: dense,
        child: ColoredBox(
          color: color,
          child: Overlay.wrap(child: child),
        ),
      ),
    ),
  );

  const looks = [
    (GlassKind.regular, Brightness.light),
    (GlassKind.regular, Brightness.dark),
    (GlassKind.clear, Brightness.light),
    (GlassKind.clear, Brightness.dark),
  ];

  // How bright Apple's glass of 50 points is over black, middle grey and white, for each of [looks].
  for (final (what, dense, contrast, tones) in const [
    (
      'as it is',
      false,
      false,
      [
        [133, 195, 253],
        [32, 134, 185],
        [32, 154, 255],
        [32, 154, 255],
      ],
    ),
    (
      'with less transparency',
      true,
      false,
      [
        [250, 253, 255],
        [20, 20, 20],
        [88, 76, 64],
        [24, 12, 0],
      ],
    ),
    (
      'with more contrast',
      false,
      true,
      [
        [185, 221, 255],
        [28, 40, 46],
        [17, 58, 99],
        [17, 58, 99],
      ],
    ),
    (
      'with both',
      true,
      true,
      [
        [229, 243, 255],
        [28, 40, 46],
        [17, 58, 99],
        [17, 58, 99],
      ],
    ),
  ]) {
    testWidgets("glass $what has the tones of Apple's", (t) async {
      await ready(t);
      for (final (i, color) in const [
        Color(0xFF000000),
        Color(0xFF808080),
        Color(0xFFFFFFFF),
      ].indexed) {
        await t.pumpWidget(
          page(
            color: color,
            dense: dense,
            contrast: contrast,
            none: true,
            Stack(
              children: [
                for (final (j, (kind, brightness)) in looks.indexed)
                  Positioned(
                    left: 30 + 100.0 * j,
                    top: 100,
                    child: Glass(
                      kind: kind,
                      brightness: brightness,
                      child: const SizedBox.square(dimension: 50),
                    ),
                  ),
              ],
            ),
          ),
        );
        final seen = await see(t);
        for (final (j, look) in looks.indexed) {
          expect(
            seen.at(Offset(55 + 100.0 * j, 125)),
            closeTo(tones[j][i], 2),
            reason: '$look on $color',
          );
        }
      }
    });
  }

  testWidgets(
    'a page says it for its glass, else the page around it, else the system',
    (t) async {
      late bool dense, contrast;
      Widget at(bool? outer, bool? inner) => page(
        dense: outer,
        GlassScope(
          reduceTransparency: inner,
          child: Builder(
            builder: (context) {
              dense = GlassScope.reduceTransparencyOf(context);
              contrast = GlassScope.highContrastOf(context);
              return const SizedBox();
            },
          ),
        ),
      );
      for (final system in [false, true]) {
        SystemNeeds.instance.value = Needs(dense: system, contrast: system);
        for (final (outer, inner, says) in [
          (null, null, system),
          (true, null, true),
          (false, null, false),
          (true, false, false),
          (false, true, true),
          (null, !system, !system),
        ]) {
          await t.pumpWidget(at(outer, inner));
          expect(
            dense,
            says,
            reason: 'system $system, outer $outer, inner $inner',
          );
          expect(contrast, system);
        }
      }
      // And follows while it is on the screen.
      await t.pumpWidget(at(null, null));
      SystemNeeds.instance.value = const Needs();
      await t.pump();
      expect((dense, contrast), (false, false));
    },
  );

  const button = SizedBox(width: 48, height: 48);
  Widget content(BuildContext context) =>
      const SizedBox(width: 250, height: 146);
  for (final (what, part, at) in <(String, Widget, Offset)>[
    (
      'a pane',
      const Glass(child: SizedBox(width: 250, height: 146)),
      const Offset(125, 73),
    ),
    (
      'joined panes',
      const GlassGroup(
        spacing: 30,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Glass(child: button),
            Glass(child: button),
          ],
        ),
      ),
      const Offset(24, 24),
    ),
    (
      'a menu',
      GlassUnfold(open: true, content: content, child: button),
      const Offset(125, 73),
    ),
    (
      'a popover',
      GlassPopover(open: true, content: content, child: button),
      const Offset(100, 130),
    ),
    (
      'a sheet',
      GlassSheet(
        open: true,
        content: (context) => const SizedBox(height: 220),
        child: button,
      ),
      const Offset(200, 380),
    ),
  ]) {
    testWidgets('$what follows the system while it is on the screen', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(
        page(
          Align(alignment: Alignment.topLeft, child: part),
          color: const Color(0xFF000000),
        ),
      );
      await t.pumpAndSettle();
      final before = (await see(t)).at(at);
      expect(before, lessThan(160));
      SystemNeeds.instance.value = const Needs(dense: true);
      final way = [for (final seen in await film(t, 40)) seen.at(at)];
      expect(way.last, closeTo(250, 2));
      // Evenly, and in the time in which light turns into dark.
      for (var i = 1; i < way.length; i++) {
        expect(
          way[i] - way[i - 1],
          inInclusiveRange(-1.01, 12),
          reason: 'frame $i of $way',
        );
      }
      expect(
        way[(GlassChange.duration * 30).round()],
        closeTo((before + way.last) / 2, 12),
      );
      expect(t.binding.hasScheduledFrame, isFalse);
    });
  }

  testWidgets('without animations joined panes follow at once', (t) async {
    await ready(t);
    await t.pumpWidget(
      page(
        none: true,
        color: const Color(0xFF000000),
        const Align(
          alignment: Alignment.topLeft,
          child: GlassGroup(
            spacing: 30,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Glass(child: button),
                Glass(child: button),
              ],
            ),
          ),
        ),
      ),
    );
    for (final (dense, tone) in [(false, 133), (true, 250), (false, 133)]) {
      SystemNeeds.instance.value = Needs(dense: dense);
      expect((await see(t)).at(const Offset(24, 24)), closeTo(tone, 2));
      expect(t.binding.hasScheduledFrame, isFalse);
    }
  });

  testWidgets(
    'a switch and a slider have stronger colours with more contrast',
    (t) async {
      await ready(t);
      Widget parts(bool contrast, {bool none = true}) => page(
        contrast: contrast,
        none: none,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final brightness in Brightness.values.reversed) ...[
              GlassSwitch(
                value: false,
                onChanged: (_) {},
                brightness: brightness,
              ),
              GlassSwitch(
                value: true,
                onChanged: (_) {},
                brightness: brightness,
              ),
              SizedBox(
                width: 300,
                child: GlassSlider(
                  value: .5,
                  onChanged: (_) {},
                  brightness: brightness,
                ),
              ),
            ],
          ],
        ),
      );
      double bright(int red, int green, int blue) =>
          .2126 * red + .7152 * green + .0722 * blue;
      // Off at its right, on at its left, the slider where it is done.
      List<double> read(Seen seen) => [
        for (var i = 0; i < 2; i++) ...[
          seen.at(
            t.getCenter(find.byType(GlassSwitch).at(2 * i)) +
                const Offset(20.5, 0),
          ),
          seen.at(
            t.getCenter(find.byType(GlassSwitch).at(2 * i + 1)) -
                const Offset(21.5, 0),
          ),
          seen.at(
            t.getRect(find.byType(GlassSlider).at(i)).centerLeft +
                const Offset(20, 0),
          ),
        ],
      ];
      await t.pumpWidget(parts(false));
      final before = read(await see(t));
      await t.pumpWidget(parts(true));
      final after = read(await see(t));
      for (final (i, tone) in [
        bright(80, 80, 85),
        bright(0, 137, 50),
        bright(30, 110, 244),
        bright(187, 187, 192),
        bright(74, 217, 104),
        bright(92, 184, 255),
      ].indexed) {
        expect(after[i], closeTo(tone, 2), reason: 'part $i');
        expect(
          (before[i] - after[i]).abs(),
          greaterThan(12),
          reason: 'part $i',
        );
      }
      // It fades into them.
      await t.pumpWidget(parts(true, none: false));
      await t.pumpWidget(parts(false, none: false));
      await t.pump();
      final half = read(
        await see(
          t,
          Duration(microseconds: (GlassChange.duration * 5e5).round()),
        ),
      );
      for (final (i, tone) in half.indexed) {
        expect(tone, closeTo((before[i] + after[i]) / 2, 3), reason: 'part $i');
      }
    },
  );
}
