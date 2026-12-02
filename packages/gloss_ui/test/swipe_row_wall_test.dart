// A swiped row never covers its well's wall: off its rest the row's words
// are cut where the wall begins (where the well's engraved lines stop), as
// much mid-swipe as open, left to right and right to left, on both sides
// (the title and glyph meet the start's wall, the value the end's). At rest
// nothing of the row is cut.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

const _titles = ['Jane Eyre', 'Middlemarch', 'Beloved'];

Widget _app(TextDirection direction) => MaterialApp(
  builder: (context, child) => Directionality(
    textDirection: direction,
    child: GlossHost(child: child!),
  ),
  home: GlossScreen(
    body: Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: GlossWell(
        children: [
          for (final title in _titles)
            GlossSwipeRow(
              startActions: [
                GlossSwipeAction(label: const Text('Pin'), onPressed: () {}),
              ],
              endActions: [
                GlossSwipeAction(
                  label: const Text('Delete'),
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              child: GlossListTile(
                leading: const Icon(LucideIcons.book),
                title: Text(title),
                subtitle: const Text('Charlotte Brontë'),
                value: const Text('Today'),
                onTap: () {},
              ),
            ),
        ],
      ),
    ),
  ),
);

// What of [finder]'s box shows on screen: its rect cut by every clip above it.
Rect _shown(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder.first);
  var rect = MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  for (RenderObject? o = box.parent; o != null; o = o.parent) {
    final Rect? cut = switch (o) {
      RenderClipRect(clipBehavior: != Clip.none) =>
        o.clipper?.getClip(o.size) ?? Offset.zero & o.size,
      RenderClipRRect(clipBehavior: != Clip.none) =>
        o.clipper?.getClip(o.size).outerRect ?? Offset.zero & o.size,
      RenderClipPath(clipBehavior: != Clip.none) =>
        o.clipper?.getClip(o.size).getBounds() ?? Offset.zero & o.size,
      _ => null,
    };
    if (cut != null && o is RenderBox) {
      rect = rect.intersect(
        MatrixUtils.transformRect(o.getTransformTo(null), cut),
      );
    }
  }
  return rect;
}

void main() {
  setUpAll(glossLoadFonts);

  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    for (final (index, title) in _titles.indexed) {
      for (final end in [true, false]) {
        if (!end && index != 1) continue;
        testWidgets(
          '${direction.name}, row $index, ${end ? 'end' : 'start'} actions: '
          "the slid row's words stop at the well's wall",
          (tester) async {
            tester.view.physicalSize = const Size(390, 500);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(_app(direction));
            await tester.pumpAndSettle();
            final well = tester.getRect(
              find
                  .ancestor(
                    of: find.text(title),
                    matching: find.byType(GlossSurface),
                  )
                  .first,
            );
            // The wall: where the well's engraved lines stop.
            final wall = tester
                .widget<GlossEngravedLine>(find.byType(GlossEngravedLine).first)
                .endIndent;
            expect(wall, greaterThan(0));
            final row = find.ancestor(
              of: find.text(title),
              matching: find.byType(GlossListTile),
            );
            final words = [
              find.text(title),
              find.descendant(of: row, matching: find.text('Charlotte Brontë')),
              find.descendant(of: row, matching: find.byType(Icon)),
              find.descendant(of: row, matching: find.text('Today')),
            ];
            // At rest nothing of the row is cut.
            for (final f in words) {
              expect(
                _shown(tester, f),
                tester.getRect(f.first),
                reason: 'at rest',
              );
            }

            // Toward the row's start shows its end actions: the words slide
            // toward the start, so the wall they meet is the start's.
            final towardStart = (end ? -1.0 : 1.0) * (rtl ? -1 : 1);
            final meetsLeft = towardStart < 0;
            void check(String when) {
              for (final f in words) {
                final shown = _shown(tester, f);
                if (shown.isEmpty) continue;
                if (meetsLeft) {
                  expect(
                    shown.left,
                    greaterThanOrEqualTo(well.left + wall - 0.01),
                    reason:
                        "$when: ${f.describeMatch(Plurality.one)} stays off the well's left wall",
                  );
                } else {
                  expect(
                    shown.right,
                    lessThanOrEqualTo(well.right - wall + 0.01),
                    reason:
                        "$when: ${f.describeMatch(Plurality.one)} stays off the well's right wall",
                  );
                }
              }
            }

            final gesture = await tester.startGesture(
              tester.getCenter(find.text(title)),
            );
            for (final step in [12.0, 30.0, 50.0, 70.0]) {
              await gesture.moveBy(Offset(step * towardStart, 0));
              await tester.pump();
              check('mid-swipe');
            }
            await gesture.up();
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 40));
              check('settling');
            }
            await tester.pumpAndSettle();
            check('open');
            // Open, what runs past the wall is cut right at it, not short of
            // it; the swipe takes something there.
            final line = meetsLeft ? well.left + wall : well.right - wall;
            var crossing = 0;
            for (final f in words) {
              final whole = tester.getRect(f.first);
              if (meetsLeft ? whole.left >= line : whole.right <= line) {
                continue;
              }
              crossing++;
              final shown = _shown(tester, f);
              expect(
                meetsLeft ? shown.left : shown.right,
                moreOrLessEquals(line, epsilon: 0.5),
                reason:
                    'open: ${f.describeMatch(Plurality.one)} shows up to the wall',
              );
            }
            expect(
              crossing,
              greaterThan(0),
              reason: 'the swipe slides words past the wall',
            );
          },
        );
      }
    }
  }
}
