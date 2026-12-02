// A swiped row's rule stays where the row rests: the rules of a list section stay whole while a row slides under
// them, mid-swipe as open, so the list never looks torn beside the keys the slide shows.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';

Widget _list({bool open = false}) => Padding(
  padding: const EdgeInsets.all(16),
  child: ComicListSection(
    children: [
      const ComicListTile(isFirst: true, title: Text('Piranesi')),
      ComicSwipeActions(
        initiallyOpen: open,
        endActions: [
          RawSwipeAction(
            label: 'Remove',
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        child: ComicListTile(
          title: const Text('Middlemarch'),
          onPressed: () {},
        ),
      ),
      const ComicListTile(title: Text('Gilead')),
    ],
  ),
);

// Where the rule over [title]'s row is drawn on the screen.
Rect _rule(WidgetTester tester, String title) {
  final ruled = find.ancestor(
    of: find.text(title),
    matching: find.byType(ComicRuled),
  );
  final box = tester.renderObject<RenderBox>(ruled.first);
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  final rect =
      canvas.invocations
              .firstWhere((call) => call.invocation.memberName == #drawRect)
              .invocation
              .positionalArguments
              .first
          as Rect;
  return MatrixUtils.transformRect(box.getTransformTo(null), rect);
}

void main() {
  setUpAll(loadComicFonts);

  for (final direction in TextDirection.values) {
    testWidgets(
      '${direction.name}: the rule stays at rest mid-swipe and open',
      (tester) async {
        await tester.pumpWidget(comicApp(_list(), direction: direction));
        await tester.pumpAndSettle();
        final rest = _rule(tester, 'Middlemarch');
        final rowAt = tester.getTopLeft(find.text('Middlemarch')).dx;

        final toStart = direction == TextDirection.ltr ? -1.0 : 1.0;
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Middlemarch')),
        );
        await gesture.moveBy(Offset(toStart * 20, 0));
        await gesture.moveBy(Offset(toStart * 30, 0));
        await tester.pump();
        expect(
          tester.getTopLeft(find.text('Middlemarch')).dx,
          isNot(rowAt),
          reason: 'the row slid',
        );
        expect(_rule(tester, 'Middlemarch'), rest, reason: 'mid-swipe');
        await gesture.up();
        await tester.pumpAndSettle();

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          comicApp(_list(open: true), direction: direction),
        );
        await tester.pumpAndSettle();
        expect(_rule(tester, 'Middlemarch'), rest, reason: 'open');
      },
    );
  }
}
