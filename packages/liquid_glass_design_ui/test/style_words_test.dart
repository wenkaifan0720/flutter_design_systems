import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassLayer;
import 'package:liquid_glass_design_ui/src/laws.dart' show GlassLaws;

import 'scene.dart';

// Under words on glass every style frosts the page as Apple's glass does, over the boxes the glass finds them in, so that text behind
// doesn't run into them (our own rule): the glass knows where they lie. The glass keeps its style's own frost elsewhere, and glass that
// words are read on keeps Apple's tone.
void main() {
  const styles = [
    ('default', GlassStyle.standard),
    ('ice', GlassStyle.ice),
    ('soap bubble', GlassStyle.soapBubble),
  ];
  const icon = SizedBox.square(
    dimension: 22,
    child: ColoredBox(color: Color(0xFF606060)),
  );

  for (final (name, style) in styles) {
    testWidgets(
      "$name: glass knows where its words lie, and keeps the style's frost and Apple's tone",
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
            true,
          ),
        ]) {
          Future<List<GlassLaws>> lawsOf(GlassStyle style) async {
            await t.pumpWidget(
              stage(
                KeyedSubtree(key: UniqueKey(), child: part),
                style: style,
              ),
            );
            await t.pump(const Duration(seconds: 1));
            return [
              for (final layer in t.layers.whereType<GlassLayer>()) layer.laws,
            ];
          }

          final apple = await lawsOf(GlassStyle.standard),
              laws = await lawsOf(style);
          expect(laws, isNotEmpty, reason: '$name, $what');
          expect(laws, hasLength(apple.length), reason: '$name, $what');
          for (final l in laws) {
            expect(
              l.optics?.frost ?? 1,
              style.optics.frost,
              reason: '$name, $what',
            );
          }
          if (words && style != GlassStyle.standard) {
            expect(
              laws.any((l) => l.words.isNotEmpty),
              isTrue,
              reason: '$name, $what',
            );
          }
          // Milky glass has a tone of its own wherever it is.
          if (style.optics.milk == 0) {
            for (var i = 0; i < laws.length; i++) {
              if (laws[i].words.isEmpty) continue;
              expect(laws[i].tone, apple[i].tone, reason: '$name, $what');
            }
          }
        }
      },
    );
  }
}
