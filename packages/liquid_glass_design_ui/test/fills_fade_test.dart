import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Parts with a fill of their own on glass that comes and goes in a group never flash dark or light: at every frame a fill is a step from
// the glass beside it, no farther than at rest and never the other way, or else it lies between the page and itself at rest, as a plain
// fill does while it comes with what lies on the glass a little before the glass's own light. A filled field's fill is a step from the glass
// itself (darker by day, lighter at night); faded apart from the glass it showed as near black, 150 levels off its step and 82 below the page.
//
// Where words would lie on a fill this small, blurred as they come, their light would reach it: the segments and the chip have none.
const _blank = SizedBox(width: 48, height: 16);

const _margin = 6.0;

void main() {
  SceneBinding.instance;

  final parts = <(String, Type, Widget, double)>[
    (
      'filled text field',
      GlassTextField,
      const GlassTextField(hintText: 'Name'),
      .5,
    ),
    (
      'search field',
      GlassSearchField,
      const GlassSearchField(hintText: 'Search'),
      .5,
    ),
    (
      'segmented control',
      GlassSegmentedControl<int>,
      GlassSegmentedControl<int>(
        value: 0,
        onChanged: (_) {},
        children: const {0: _blank, 1: _blank},
      ),
      .75,
    ),
    ('slider', GlassSlider, GlassSlider(value: .2, onChanged: (_) {}), .8),
    (
      'chip',
      GlassChip,
      GlassChip(label: _blank, selected: false, onSelected: (_) {}),
      .5,
    ),
  ];

  Widget page(bool on, Widget part, Brightness brightness) => MediaQuery(
    data: MediaQueryData(platformBrightness: brightness),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: ColoredBox(
          color: const Color(0xFF6A7F94),
          child: GlassGroup(
            child: Stack(
              children: [
                const SizedBox.expand(),
                Positioned(
                  left: 60,
                  top: 120,
                  child: Glass(
                    shown: on,
                    shape: const GlassShape.rounded(24),
                    child: SizedBox(
                      width: 320,
                      height: 200,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: SizedBox(width: 220, child: part),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  for (final (name, type, part, across) in parts) {
    for (final brightness in Brightness.values) {
      final dark = brightness == Brightness.dark;
      testWidgets(
        'a $name on glass that comes and goes keeps its fill a step from the glass, ${dark ? 'dark' : 'light'}',
        (t) async {
          await ready(t);
          // At rest: glass that was there from the start.
          await t.pumpWidget(
            KeyedSubtree(
              key: const ValueKey(0),
              child: page(true, part, brightness),
            ),
          );
          final still = (await film(t, 30)).last;
          final whole = t.getRect(find.byType(type).first),
              filled = find.descendant(
                of: find.byType(type).first,
                matching: find.byType(DecoratedBox),
              ),
              box = filled.evaluate().isEmpty ? whole : t.getRect(filled.first);
          // Inside the fill, under its words; and the glass just under the part.
          final fill = type == GlassSlider
                  ? Offset(box.left + box.width * across, box.center.dy)
                  : Offset(box.left + box.width * across, box.bottom - 3),
              glass = Offset(fill.dx, whole.bottom + 8);
          double step(Seen s) => s.at(fill) - s.at(glass);
          final rest = step(still);
          Widget at(bool on) => KeyedSubtree(
            key: const ValueKey(1),
            child: page(on, part, brightness),
          );
          await t.pumpWidget(at(false));
          final bare = (await film(t, 30)).last;
          await t.pumpWidget(at(true));
          final coming = await film(t, 60);
          await t.pumpWidget(at(false));
          final going = await film(t, 40);
          final ground = bare.at(fill), there = still.at(fill);
          for (final (i, s) in [...coming, ...going].indexed) {
            final d = step(s), v = s.at(fill);
            // A step from the glass beside it, at most as far as at rest and never the other way; or else between the page and itself at
            // rest, as a plain fill is while it comes with what lies on the glass, before or after the glass's own light.
            final stepped =
                    d.abs() <= rest.abs() + _margin &&
                    d * rest.sign >= -_margin,
                between =
                    v >= math.min(ground, there) - _margin &&
                    v <= math.max(ground, there) + _margin;
            expect(
              stepped || between,
              isTrue,
              reason:
                  'frame $i: ${d.toStringAsFixed(1)} from the glass (${rest.toStringAsFixed(1)} at rest), ${v.toStringAsFixed(1)} '
                  'where the page is ${ground.toStringAsFixed(1)} and the fill at rest ${there.toStringAsFixed(1)}',
            );
          }
        },
      );
    }
  }
}
