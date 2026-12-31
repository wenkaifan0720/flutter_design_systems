import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A tab view's sidebar growing out of its strip over the page and going back into it, read on the screen frame by frame: its glass has the
// strip's tone where it leaves the strip and where it comes back to it, and passes to the sidebar's on the way, with no step from one frame to
// the next larger than an iPad's largest (iPadOS 27.2, a SwiftUI TabView with .sidebarAdaptable, 834 points upright: 242 at rest, 253 under
// the finger, then 242, 240, 238, 235, 231 and 216 as it grows; back to 240 and 242). 16 levels or more is a jump.
void main() {
  SceneBinding.instance;
  const size = Size(834, 1194), most = 15.0;
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  for (final (style, styleName) in [
    (GlassStyle.standard, 'standard'),
    (GlassStyle.ice, 'ice'),
    (GlassStyle.soapBubble, 'soap bubble'),
  ]) {
    for (final light in Brightness.values) {
      testWidgets(
        '${light.name}, $styleName: the strip\'s tone takes no step as the sidebar grows out of it and goes back',
        (t) async {
          // The strip lies along the top: the rest of the page isn't drawn.
          await ready(t, size: size, part: const Size(834, 80));
          final page = light == Brightness.dark
              ? const Color(0xFF000000)
              : const Color(0xFFFFFFFF);
          var columns = GlassSplitColumns.detailOnly;
          await t.pumpWidget(
            stage(
              StatefulBuilder(
                builder: (context, setState) => GlassSplitView.tabs(
                  columns: columns,
                  onColumnsChanged: (c) => setState(() => columns = c),
                  sidebar: GlassSidebar<int>.tabs(
                    value: 1,
                    onChanged: (_) {},
                    sections: [
                      GlassSidebarSection(
                        items: [
                          for (final (i, name) in names.indexed)
                            GlassSidebarItem(
                              value: i,
                              icon: const SizedBox.square(dimension: 24),
                              label: Text(name),
                            ),
                        ],
                      ),
                    ],
                  ),
                  detail: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: page)),
                      Positioned(
                        top: 24,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: GlassTabBar.strip(
                            index: 1,
                            onChanged: (_) {},
                            onShowSidebar: () =>
                                setState(() => columns = GlassSplitColumns.all),
                            tabs: [
                              for (final name in names) GlassTab(label: name),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              color: page,
              brightness: light,
              style: style,
              size: size,
            ),
          );
          await t.pumpAndSettle();
          // The strip's own glass: the widest in it.
          final strip = [
            for (final e
                in find
                    .descendant(
                      of: find.byType(GlassTabBar),
                      matching: find.byType(Glass),
                    )
                    .evaluate())
              (e.renderObject! as RenderBox).localToGlobal(Offset.zero) &
                  (e.renderObject! as RenderBox).size,
          ].reduce((a, b) => a.width >= b.width ? a : b);
          final side = find.byType(GlassSidebar<int>);
          Finder sideGlass() =>
              find.descendant(of: side, matching: find.byType(Glass)).first;

          // The glass's tone along the strip, above and below its names: the middle of what it shows there, what lies on it aside.
          double tone(Seen seen) {
            final glass = side.evaluate().isEmpty
                ? strip
                : t.getRect(sideGlass());
            final from = (glass.left + 24).clamp(0.0, size.width - 1),
                to = (glass.right - 24).clamp(0.0, size.width - 1);
            final seenAt = <double>[];
            for (final y in [strip.top + 7, strip.bottom - 7]) {
              for (var x = from; x < to; x += 2) {
                seenAt.add(seen.at(Offset(x, y)));
              }
            }
            seenAt.sort();
            return seenAt[seenAt.length ~/ 2];
          }

          Future<List<double>> run(
            Future<void> Function() start, {
            required int frames,
          }) async {
            final tones = [tone(await see(t))];
            await start();
            for (var i = 0; i < frames; i++) {
              tones.add(tone(await see(t)));
            }
            return tones;
          }

          final opening = await run(
            () => t.tap(find.bySemanticsLabel('Show Sidebar')),
            frames: 45,
          );
          await t.pumpAndSettle();
          final closing = await run(
            () => t.tap(find.bySemanticsLabel('Hide Sidebar')),
            frames: 30,
          );
          await t.pumpAndSettle();
          for (final (way, tones) in [
            ('opening', opening),
            ('closing', closing),
          ]) {
            final shown = tones.map((v) => v.round()).join(' ');
            debugPrint('${light.name} $styleName $way: $shown');
            for (var i = 1; i < tones.length; i++) {
              expect(
                (tones[i] - tones[i - 1]).abs(),
                lessThanOrEqualTo(most),
                reason: '$way, frame $i: $shown',
              );
            }
          }
          // It comes back to the strip as it was.
          expect((closing.last - opening.first).abs(), lessThan(2));
        },
      );
    }
  }
}
