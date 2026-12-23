import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassLayer;

import 'scene.dart';

// Under a bar that words lie on, every style blurs what is behind at least as Apple's glass does, so that text there doesn't run into
// the words; other glass keeps its style's own frost.
void main() {
  const styles = [
    ('default', GlassStyle.standard),
    ('ice', GlassStyle.ice),
    ('soap bubble', GlassStyle.soapBubble),
    ('crystal', GlassStyle.crystal),
  ];
  const icon = SizedBox.square(
    dimension: 22,
    child: ColoredBox(color: Color(0xFF606060)),
  );

  for (final (name, style) in styles) {
    testWidgets(
      "$name: bars with words are frosted at least as Apple's glass is, other glass as the style is",
      (t) async {
        await ready(t);
        for (final (what, part, words) in <(String, Widget, bool)>[
          (
            'a tab bar',
            SizedBox(
              width: 400,
              child: GlassTabBar(
                index: 0,
                onChanged: (_) {},
                tabs: const [
                  GlassTab(label: 'Today', icon: icon),
                  GlassTab(label: 'Tasks', icon: icon),
                  GlassTab(label: 'Time', icon: icon),
                ],
              ),
            ),
            true,
          ),
          (
            'a rail',
            GlassTabBar.rail(
              index: 0,
              onChanged: (_) {},
              tabs: const [
                GlassTab(label: 'Today', icon: icon),
                GlassTab(label: 'Tasks', icon: icon),
              ],
            ),
            true,
          ),
          (
            'a strip of tabs',
            GlassTabBar.strip(
              index: 0,
              onChanged: (_) {},
              tabs: const [
                GlassTab(label: 'Today'),
                GlassTab(label: 'Tasks'),
              ],
            ),
            true,
          ),
          (
            'a group with a word',
            GlassButtonGroup(
              items: [
                GlassBarItem(icon: icon, onPressed: () {}),
                GlassBarItem(label: const Text('Edit'), onPressed: () {}),
              ],
            ),
            true,
          ),
          (
            'a status',
            const GlassBarStatus(child: Text('Updated just now')),
            true,
          ),
          (
            'a group of symbols',
            GlassButtonGroup(
              items: [GlassBarItem(icon: icon, onPressed: () {})],
            ),
            false,
          ),
          (
            'a button',
            GlassButton(onPressed: () {}, child: const Text('Share')),
            false,
          ),
        ]) {
          await t.pumpWidget(
            stage(
              KeyedSubtree(key: UniqueKey(), child: part),
              style: style,
            ),
          );
          await t.pump(const Duration(seconds: 1));
          final frosts = [
            for (final layer in t.layers.whereType<GlassLayer>())
              layer.laws.optics?.frost ?? 1,
          ];
          expect(frosts, isNotEmpty, reason: '$name, $what');
          expect(
            frosts.reduce(math.min),
            words ? math.max(style.optics.frost, 1) : style.optics.frost,
            reason: '$name, $what',
          );
        }
      },
    );
  }
}
