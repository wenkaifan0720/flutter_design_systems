// ComicPanelSwitcher: a pane that changes in place turns like a page, the new panel wiped in from the reading start
// over the old, which takes no pointer and is not heard while it is covered; a cut under Reduce Motion, and no wipe for
// an update. The example's open book on a desk is one: choosing another book wipes its form in.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/shelf.dart';

Widget _pane(String name) => SizedBox.expand(key: ValueKey(name));

Future<void> _show(
  WidgetTester tester,
  String name, {
  TextDirection direction = TextDirection.ltr,
  bool still = false,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(size: const Size(400, 300), disableAnimations: still),
    child: Directionality(
      textDirection: direction,
      child: Center(
        child: SizedBox(
          width: 400,
          height: 300,
          child: ComicPanelSwitcher(child: _pane(name)),
        ),
      ),
    ),
  ),
);

// The wipe's clip round [of], or null when it stands whole.
Rect? _wipe(WidgetTester tester, Finder of) {
  for (final element
      in find.ancestor(of: of, matching: find.byType(ClipRect)).evaluate()) {
    final clip = (element.widget as ClipRect).clipper;
    if (clip == null) continue;
    return clip.getClip((element.renderObject! as RenderBox).size);
  }
  return null;
}

bool _covered(Finder of) =>
    find
        .ancestor(
          of: of,
          matching: find.byWidgetPredicate(
            (w) => w is IgnorePointer && w.ignoring,
          ),
        )
        .evaluate()
        .isNotEmpty &&
    find
        .ancestor(
          of: of,
          matching: find.byWidgetPredicate(
            (w) => w is ExcludeSemantics && w.excluding,
          ),
        )
        .evaluate()
        .isNotEmpty;

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'another child is wiped in from the reading start (${direction.name}) over the one before',
      (tester) async {
        await _show(tester, 'a', direction: direction);
        expect(_wipe(tester, find.byKey(const ValueKey('a'))), isNull);
        await _show(tester, 'b', direction: direction);
        await tester.pump(const Duration(milliseconds: 60));
        final old = find.byKey(const ValueKey('a'));
        final next = find.byKey(const ValueKey('b'));
        expect(old, findsOneWidget);
        expect(next, findsOneWidget);
        expect(_covered(old), isTrue);
        expect(_covered(next), isFalse);
        expect(_wipe(tester, old), isNull);
        final mid = _wipe(tester, next)!;
        expect(mid.width, inExclusiveRange(0, 400));
        if (direction == TextDirection.ltr) {
          expect(mid.left, 0);
        } else {
          expect(mid.right, 400);
        }
        // The old panel is painted under the new one: it comes first.
        expect(
          tester.getTopLeft(old),
          tester.getTopLeft(next),
          reason: 'both panels fill the pane',
        );
        await tester.pump(const Duration(milliseconds: 120));
        expect(old, findsNothing);
        expect(_wipe(tester, next), isNull);
      },
    );
  }

  testWidgets('the same child updates in place, with no wipe', (tester) async {
    await _show(tester, 'a');
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(size: Size(400, 300)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ComicPanelSwitcher(
            child: SizedBox.expand(
              key: ValueKey('a'),
              child: ColoredBox(color: Color(0xFF000000)),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const ValueKey('a')), findsOneWidget);
    expect(_wipe(tester, find.byKey(const ValueKey('a'))), isNull);
  });

  testWidgets('under Reduce Motion the change is a cut', (tester) async {
    await _show(tester, 'a', still: true);
    await _show(tester, 'b', still: true);
    await tester.pump();
    expect(find.byKey(const ValueKey('a')), findsNothing);
    expect(_wipe(tester, find.byKey(const ValueKey('b'))), isNull);
  });

  testWidgets(
    "the example's open book on a desk: another book's form is wiped in, not snapped",
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ShelfApp());
      await tester.pump(const Duration(seconds: 1));
      Finder form(String title) =>
          find.byWidgetPredicate((w) => w is BookForm && w.book.title == title);
      final first = (tester.widget(find.byType(BookForm)) as BookForm).book;
      expect(first.title, isNot('Piranesi'));
      await tester.tap(
        find.byWidgetPredicate(
          (w) =>
              w is ComicListTile &&
              w.title is Text &&
              (w.title as Text).data == 'Piranesi',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(form(first.title), findsOneWidget);
      expect(form('Piranesi'), findsOneWidget);
      expect(_covered(form(first.title)), isTrue);
      final pane = tester.getSize(form('Piranesi')).width;
      final mid = _wipe(tester, form('Piranesi'))!;
      expect(mid.left, 0);
      expect(mid.width, inExclusiveRange(0, pane));
      await tester.pump(const Duration(milliseconds: 200));
      expect(form(first.title), findsNothing);
      expect(form('Piranesi'), findsOneWidget);
      expect(_wipe(tester, form('Piranesi')), isNull);
    },
  );
}
