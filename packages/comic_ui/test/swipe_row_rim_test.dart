// A swiped row in a list section slides up to the section's rim and its keys run to the rim: off its rest the row's
// words are cut where the rim begins, not at the words' own inset and never over the rim, as much mid-swipe as open,
// left to right and right to left, for the first, a middle and the last row; the open key's plate meets the rim. At
// rest nothing of the row is cut.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';

const _titles = ['Piranesi', 'Stoner', 'Gilead'];

Widget _list(bool start) => Padding(
  padding: const EdgeInsets.all(16),
  child: ComicListSection(
    children: [
      for (final (i, title) in _titles.indexed)
        ComicSwipeActions(
          startActions: [
            if (start) RawSwipeAction(label: 'Pin', onPressed: () {}),
          ],
          endActions: [
            if (!start)
              RawSwipeAction(
                label: 'Remove',
                data: ComicGlyphs.trash2,
                isDestructiveAction: true,
                onPressed: () {},
              ),
          ],
          child: ComicListTile(
            isFirst: i == 0,
            title: Text(title),
            subtitle: const Text('Susanna Clarke'),
            leading: const Icon(ComicGlyphs.heart),
            trailing: const ComicTag(Text('Done')),
            onTap: () {},
          ),
        ),
    ],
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
  setUpAll(loadComicFonts);

  for (final width in [390.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      final rtl = direction == TextDirection.rtl;
      for (final (index, title) in _titles.indexed) {
        for (final end in [true, false]) {
          if (!end && index != 1) continue;
          if (width > 390 && index != 1) continue;
          testWidgets('${width.toInt()} ${direction.name}, row $index, '
              "${end ? 'end' : 'start'} keys: the slid row and its key meet the rim", (
            tester,
          ) async {
            tester.view.physicalSize = Size(width, 600);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              comicApp(_list(!end), direction: direction, width: width),
            );
            await tester.pumpAndSettle();
            final panel = tester.getRect(find.byType(ComicPanel));
            final rim = ComicTheme.of(tester.element(find.text(title)))
                .borderWidth(3);
            final rimLeft = panel.left + rim, rimRight = panel.right - rim;
            final row = find.ancestor(
              of: find.text(title),
              matching: find.byType(ComicListTile),
            );
            final words = [
              find.text(title),
              find.descendant(of: row, matching: find.text('Susanna Clarke')),
              find.descendant(of: row, matching: find.byType(Icon)),
              find.descendant(of: row, matching: find.byType(ComicTag)),
            ];
            for (final f in words) {
              expect(
                _shown(tester, f),
                tester.getRect(f.first),
                reason: 'at rest',
              );
            }

            // End keys show as the row slides toward its start, so its words meet the start's rim.
            final towardStart = (end ? -1.0 : 1.0) * (rtl ? -1 : 1);
            final meetsLeft = towardStart < 0;
            void check(String when) {
              for (final f in words) {
                final shown = _shown(tester, f);
                if (shown.isEmpty) continue;
                expect(
                  shown.left,
                  greaterThanOrEqualTo(rimLeft - 0.01),
                  reason:
                      '$when: ${f.describeMatch(Plurality.one)} stays off the left rim',
                );
                expect(
                  shown.right,
                  lessThanOrEqualTo(rimRight + 0.01),
                  reason:
                      '$when: ${f.describeMatch(Plurality.one)} stays off the right rim',
                );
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
            // Open, what runs past the rim is cut right at it, not short of it.
            final line = meetsLeft ? rimLeft : rimRight;
            var crossing = 0;
            for (final f in words) {
              final whole = tester.getRect(f.first);
              if (meetsLeft ? whole.left >= line : whole.right <= line) {
                continue;
              }
              crossing++;
              final shown = _shown(tester, f);
              if (shown.isEmpty) continue;
              expect(
                meetsLeft ? shown.left : shown.right,
                moreOrLessEquals(line, epsilon: 0.5),
                reason:
                    'open: ${f.describeMatch(Plurality.one)} shows up to the rim',
              );
            }
            expect(
              crossing,
              greaterThan(0),
              reason: 'the swipe slides words past the rim',
            );
            // The open key's plate runs to the rim on its side, no further.
            final key = find
                .ancestor(
                  of: find.text(end ? 'Remove' : 'Pin'),
                  matching: find.byWidgetPredicate(
                    (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
                  ),
                )
                .first;
            final plate = tester.getRect(key);
            final keyLeft = !meetsLeft;
            expect(
              keyLeft ? plate.left : plate.right,
              moreOrLessEquals(keyLeft ? rimLeft : rimRight, epsilon: 0.5),
              reason: 'the key meets the rim',
            );
            final shownKey = _shown(tester, key);
            expect(shownKey.width, moreOrLessEquals(plate.width, epsilon: 0.5));
            // Up and down it runs the row's height, to the rim above the first row and below the last.
            final slid = tester.getRect(
              find.byType(ComicSwipeActions).at(index),
            );
            expect(
              shownKey.top,
              moreOrLessEquals(
                index == 0 ? panel.top + rim : slid.top,
                epsilon: 0.5,
              ),
              reason: 'the key runs up to the rim above the first row, else to its row',
            );
            expect(
              shownKey.bottom,
              moreOrLessEquals(
                index == _titles.length - 1 ? panel.bottom - rim : slid.bottom,
                epsilon: 0.5,
              ),
              reason: 'the key runs down to the rim below the last row, else to its row',
            );
          });
        }
      }
    }
  }
}
