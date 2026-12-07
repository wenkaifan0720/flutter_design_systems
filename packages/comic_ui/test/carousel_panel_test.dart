// ComicCarouselView: each slide sits on Comic's own panel, the ground and the
// rim a ComicCard draws (ComicPanel's defaults: the card colour inside a
// three-point night line), and the dots centre under the slides as every
// other look's do, between the steps on a wide window.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _rooms = ['Hall', 'Studio', 'Loft'];

Widget _app(double width) => ComicApp(
  home: Center(
    child: SizedBox(
      width: width,
      child: ComicCarouselView(
        semanticLabel: 'Rooms',
        height: 112,
        children: [for (final room in _rooms) Center(child: Text(room))],
      ),
    ),
  ),
);

Future<void> _pump(WidgetTester tester, Size view, double width) async {
  tester.view
    ..physicalSize = view
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(width));
  await tester.pumpAndSettle();
}

/// The grounds and the rims drawn round [words] inside the carousel.
(Set<Color>, Set<BorderSide>) _round(WidgetTester tester, Finder words) {
  final grounds = <Color>{};
  final rims = <BorderSide>{};
  tester.element(words).visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is ComicCarouselView) return false;
    if (widget is ColoredBox) grounds.add(widget.color);
    if (widget is DecoratedBox) {
      final decoration = widget.decoration;
      if (decoration is ShapeDecoration) {
        if (decoration.color != null) grounds.add(decoration.color!);
        final shape = decoration.shape;
        if (shape is OutlinedBorder) rims.add(shape.side);
      } else if (decoration is BoxDecoration) {
        if (decoration.color != null) grounds.add(decoration.color!);
        final border = decoration.border;
        if (border is Border) rims.add(border.top);
      }
    }
    return true;
  });
  return (grounds, rims);
}

void _expectCentred(WidgetTester tester) {
  final view = tester.getRect(find.byType(ComicCarouselView));
  final dots = tester.getRect(find.byType(ComicPageDots));
  expect(dots.center.dx, moreOrLessEquals(view.center.dx, epsilon: .5));
}

void main() {
  testWidgets("each slide sits on Comic's panel, as a card does", (
    tester,
  ) async {
    await _pump(tester, const Size(390, 844), 360);
    final t = ComicTheme.of(tester.element(find.byType(ComicCarouselView)));
    final rim = BorderSide(color: t.colors.nightLine, width: t.borderWidth(3));
    final (grounds, rims) = _round(tester, find.text('Hall'));
    expect(grounds, contains(t.colors.card));
    expect(rims, contains(rim));
  });

  testWidgets('the dots centre under the slides on a phone', (tester) async {
    await _pump(tester, const Size(390, 844), 360);
    expect(find.byType(ComicIconButton), findsNothing);
    _expectCentred(tester);
  });

  testWidgets(
    'on a wide window the dots centre between the steps at either end',
    (tester) async {
      await _pump(tester, const Size(1440, 900), 720);
      final view = tester.getRect(find.byType(ComicCarouselView));
      final steps = find.byType(ComicIconButton);
      expect(steps, findsNWidgets(2));
      _expectCentred(tester);
      expect(
        tester.getRect(steps.first).left,
        moreOrLessEquals(view.left, epsilon: .5),
      );
      expect(
        tester.getRect(steps.last).right,
        moreOrLessEquals(view.right, epsilon: .5),
      );
    },
  );
}
