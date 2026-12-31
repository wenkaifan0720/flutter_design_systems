import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/check_mark.dart';
import 'package:liquid_glass_design_ui/src/float.dart' show MenuChevron;

// Where the words, icons, checks and chevrons of a touch menu stand, measured on Apple's: points from the glass's edges.
typedef _Places = ({
  double words,
  double icon,
  double beside,
  double chevron,
  double check,
  double checked,
  double row,
});

void main() {
  const phone = Size(402, 874), tablet = Size(834, 1210);
  // At iOS's usual size of text and at its xxxLarge; at accessibility sizes a menu has no icons.
  final places = <(Size, double), _Places>{
    (phone, 1.0): (
      words: 28,
      icon: 40.2,
      beside: 64,
      chevron: 29.9,
      check: 27.7,
      checked: 43.3,
      row: 42,
    ),
    (phone, 23 / 17): (
      words: 28,
      icon: 47.1,
      beside: 77.7,
      chevron: 34,
      check: 32.5,
      checked: 48.2,
      row: 56.7,
    ),
    (phone, 28 / 17): (
      words: 28,
      icon: double.nan,
      beside: 28,
      chevron: 36.2,
      check: 35.9,
      checked: 52,
      row: 67.3,
    ),
    (tablet, 1.0): (
      words: 20,
      icon: 33.1,
      beside: 55,
      chevron: 23.5,
      check: 22.2,
      checked: 32,
      row: 38,
    ),
    (tablet, 23 / 17): (
      words: 20,
      icon: 39,
      beside: 66.4,
      chevron: 25.8,
      check: 26.2,
      checked: 36,
      row: 50.5,
    ),
    (tablet, 28 / 17): (
      words: 20,
      icon: double.nan,
      beside: 20,
      chevron: 28,
      check: 29.8,
      checked: 39.5,
      row: 61,
    ),
  };
  const sign = Key('icon'), opener = Key('opener');
  List<GlassMenuItem> rows({required bool checks}) => [
    GlassMenuItem(
      label: 'Copy',
      icon: checks ? null : const SizedBox.square(key: sign, dimension: 18),
      checked: checks ? true : null,
      onPressed: () {},
    ),
    GlassMenuItem(label: 'Rename', onPressed: () {}),
    GlassMenuItem.submenu(
      label: 'Sort By',
      items: [GlassMenuItem(label: 'Date', onPressed: () {})],
    ),
  ];

  Future<void> open(
    WidgetTester t,
    Size size,
    TextDirection way, {
    required bool held,
    required bool checks,
    List<GlassMenuItem>? items,
    double text = 1,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    const box = SizedBox.square(
      key: opener,
      dimension: 48,
      child: ColoredBox(color: Color(0xFF606060)),
    );
    items ??= rows(checks: checks);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(
          textDirection: way,
          child: Center(
            child: held
                ? GlassContextMenu(items: items, child: box)
                : GlassMenu(items: items, semanticLabel: 'More', child: box),
          ),
        ),
      ),
    );
    if (held) {
      final finger = await t.startGesture(t.getCenter(find.byKey(opener)));
      await t.pump(const Duration(milliseconds: 800));
      await finger.up();
    } else {
      await t.tap(find.byKey(opener));
    }
    await t.pumpAndSettle();
  }

  for (final MapEntry(key: (size, text), value: at) in places.entries) {
    for (final way in TextDirection.values) {
      for (final held in [false, true]) {
        group(
          '${size.width.round()} wide, ${way.name}, ${text.toStringAsFixed(2)}x text, '
          '${held ? 'a context menu' : 'a menu'}:',
          () {
            Rect row(WidgetTester t, String label) => t.getRect(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(GlassRow),
              ),
            );
            // The rows lie 10 points in from the glass on a phone and 8 on an iPad.
            Rect glass(WidgetTester t) =>
                row(t, 'Rename').inflate(size == phone ? 10 : 8);
            // From the side reading begins at, and from the other.
            double start(WidgetTester t, Rect r) => way == TextDirection.ltr
                ? r.left - glass(t).left
                : glass(t).right - r.right;
            double middle(WidgetTester t, Rect r) => start(t, r) + r.width / 2;
            Rect words(WidgetTester t, String label) =>
                t.getRect(find.text(label));

            testWidgets('words, icons and chevrons', (t) async {
              await open(t, size, way, held: held, checks: false, text: text);
              expect(start(t, words(t, 'Rename')), closeTo(at.words, .5));
              expect(start(t, words(t, 'Copy')), closeTo(at.beside, .6));
              if (at.icon.isNaN) {
                expect(find.byKey(sign), findsNothing);
              } else {
                expect(
                  middle(t, t.getRect(find.byKey(sign))),
                  closeTo(at.icon, .6),
                );
              }
              expect(
                glass(t).width -
                    middle(t, t.getRect(find.byType(MenuChevron).first)),
                closeTo(at.chevron, .7),
              );
              // Its ink is 10.3 high in lines of 1.7, both growing with the words; these have all the room up to its own.
              final chevron = t.widget<MenuChevron>(
                find.byType(MenuChevron).first,
              );
              expect(chevron.height + chevron.weight, closeTo(10.4 * text, .1));
              expect(chevron.weight, closeTo(1.7 * text, .1));
              final box = t.renderObject<RenderBox>(find.text('Sort By'));
              expect(
                start(t, words(t, 'Sort By')) + box.constraints.maxWidth,
                closeTo(
                  glass(t).width - 2 * at.chevron + (size == phone ? 10 : 8),
                  1.5,
                ),
              );
              expect(row(t, 'Copy').height, closeTo(at.row, 1));
            });

            testWidgets('checks', (t) async {
              await open(t, size, way, held: held, checks: true, text: text);
              for (final label in ['Copy', 'Rename', 'Sort By']) {
                expect(start(t, words(t, label)), closeTo(at.checked, .5));
              }
              final check = find.byWidgetPredicate(
                (w) => w is CustomPaint && w.painter is CheckMarkPainter,
              );
              expect(middle(t, t.getRect(check)), closeTo(at.check, .5));
              // Bolder than one in a list: 1.77 on a phone and 1.58 on an iPad.
              final painter =
                  t.widget<CustomPaint>(check).painter! as CheckMarkPainter;
              expect(
                painter.weight * painter.size,
                closeTo((size == phone ? 1.77 : 1.58) * text, .1),
              );
            });
          },
        );
      }
    }
  }

  // Apple's stays 250 wide, however long a label is. At accessibility text a menu is 16 from the screen's sides, a context menu 20.
  const long = 'Keep the original photographs and their captions';
  for (final held in [false, true]) {
    for (final (text, width) in [
      (1.0, 250.0),
      (23 / 17, 250.0),
      // 16 from the screen's sides, a context menu 20.
      (28 / 17, held ? 362.0 : 370.0),
    ]) {
      testWidgets(
        'a label too long for ${held ? 'a context menu' : 'a menu'} wraps on a phone, at ${text.toStringAsFixed(2)}x text',
        (t) async {
          await open(
            t,
            phone,
            TextDirection.ltr,
            held: held,
            checks: false,
            text: text,
            items: [
              GlassMenuItem(label: long, onPressed: () {}),
              const GlassMenuItem.submenu(
                label: 'Sort by the day they were taken',
                items: [],
              ),
              GlassMenuItem(label: 'Rename', subtitle: long, onPressed: () {}),
              GlassMenuItem(label: 'Copy', subtitle: 'One', onPressed: () {}),
            ],
          );
          Rect row(String label) => t.getRect(
            find
                .ancestor(of: find.text(label), matching: find.byType(GlassRow))
                .first,
          );
          // The rows end 10 points from the glass on either side.
          for (final r in [row(long), row('Rename'), row('Copy')]) {
            expect(r.width, closeTo(width - 20, .01));
          }
          final words = t.getRect(find.text(long).first);
          expect(words.height, greaterThan(2 * 17 * text));
          expect(row(long).height - words.height, closeTo(21.2 * text, .1));
          expect(words.right, lessThan(row(long).right - 13));
          final taken = t.getRect(find.text('Sort by the day they were taken'));
          expect(
            t.getRect(find.byType(MenuChevron)).left,
            greaterThan(taken.right),
          );
          // The lines of a subtitle stand 18 points apart. The last ends with its letters.
          final under = t.getSize(find.text(long).last).height,
              one = t.getSize(find.text('One')).height,
              more = ((under - one) / (18 * text)).round();
          expect(one, closeTo(16 * text, 1));
          expect(more, greaterThan(0));
          expect((under - one) / more, closeTo(18 * text, .7));
          expect(
            row('Rename').height,
            closeTo(
              t.getSize(find.text('Rename')).height +
                  under +
                  (21.2 + .87 + .58) * text,
              .1,
            ),
          );
        },
      );
    }
  }
}
