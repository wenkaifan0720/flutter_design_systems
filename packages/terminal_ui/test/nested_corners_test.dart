// A fill nested in a frame the app rounded keeps one centre with it: its
// corners are the frame's less the inset, never below 0, and only a shape on
// the nested part's own `style:` overrides that. Rows in a pane, a side
// bar's rows, a menu's rows, a pane in a pane (a well) and a toggle group's
// chosen end, in both reading directions.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'support/plain_page.dart';

const double _r = 12;
const double _w = 2;
const OutlinedBorder _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(_r)),
);

TermThemeData _theme() {
  final base = TermThemeData.dark();
  final outlined = TermStyle.from(
    shape: _round,
    side: BorderSide(color: base.accent, width: _w),
  );
  return base.copyWith(
    components: TermComponentThemes(
      pane: outlined,
      listTile: outlined,
      toggleGroup: outlined,
      menu: outlined,
      sideBar: outlined,
      button: outlined,
      buttonGroup: outlined,
    ),
  );
}

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: termPages,
      home: TermTheme(
        data: _theme(),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(padding: const EdgeInsets.all(24), child: child),
          ),
        ),
      ),
    );

double _radiusOf(ShapeBorder shape) => switch (shape) {
  RoundedRectangleBorder(:final borderRadius) =>
    borderRadius.resolve(TextDirection.ltr).topLeft.x,
  _ => double.nan,
};

// The radii of the outlines clipping the fills under [part].
List<double> _clips(WidgetTester tester, Finder part) => [
  for (final w in tester.widgetList<ClipPath>(
    find.descendant(of: part, matching: find.byType(ClipPath)),
  ))
    if (w.clipper case ShapeBorderClipper(:final shape)) _radiusOf(shape),
];

// The radii of the grounds painted under [part].
List<double> _grounds(WidgetTester tester, Finder part) => [
  for (final w in tester.widgetList<DecoratedBox>(
    find.descendant(of: part, matching: find.byType(DecoratedBox)),
  ))
    if (w.decoration case ShapeDecoration(:final shape)) _radiusOf(shape),
];

double _cell(WidgetTester tester) =>
    tester.element(find.byType(TermPane).first).termGrid.cellWidth;

double _nested(double inset) => (_r - inset).clamp(0, _r);

TermListTile _tile(String name, {TermStyle? style}) =>
    TermListTile(title: Text(name), selected: true, onTap: () {}, style: style);

void main() {
  testWidgets("a row in a pane: the pane's corners less the inset", (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: TermPane(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_tile('#1482 main')],
            ),
          ),
        ),
      ),
    );
    final cw = _cell(tester);
    // From the pane's line (half a cell in) to the row's edge.
    final inset =
        tester.getTopLeft(find.byType(TermListTile)).dx -
        tester.getTopLeft(find.byType(TermPane)).dx -
        cw / 2;
    expect(inset, greaterThan(0));
    expect(inset, lessThan(_r));
    expect(_clips(tester, find.byType(TermListTile)), [_nested(inset)]);
  });

  testWidgets('a row inset past the radius: square, never below 0', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: TermPane(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_tile('#1482 main')],
            ),
          ),
        ),
      ),
    );
    expect(_clips(tester, find.byType(TermListTile)), [0]);
  });

  testWidgets("a row's own style: shape wins; outside a frame, the theme's", (
    tester,
  ) async {
    const own = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(5)),
    );
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TermPane(
                padding: EdgeInsets.zero,
                child: _tile('own', style: TermStyle.from(shape: own)),
              ),
              _tile('alone'),
            ],
          ),
        ),
      ),
    );
    expect(_clips(tester, find.byType(TermListTile).first), [5]);
    expect(_clips(tester, find.byType(TermListTile).last), [_r]);
  });

  testWidgets("a side bar's rows: the bar's corners less the inset", (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 240,
          height: 240,
          child: TermSideBar(
            destinations: const [
              TermNavigationDestination(label: Text('runs')),
              TermNavigationDestination(label: Text('logs')),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );
    final cw = _cell(tester);
    final inset =
        tester.getTopLeft(find.byType(TermListTile).first).dx -
        tester.getTopLeft(find.byType(TermPane)).dx -
        cw / 2;
    for (final row in [
      find.byType(TermListTile).first,
      find.byType(TermListTile).last,
    ]) {
      expect(_clips(tester, row), [_nested(inset)]);
    }
  });

  testWidgets("a pane in a pane (a well): the frame's corners less the inset", (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 300,
          child: TermPane(
            padding: EdgeInsets.zero,
            child: TermPane(child: Text('well')),
          ),
        ),
      ),
    );
    // Both outlines stand half a cell inside their panes.
    final inset =
        tester.getTopLeft(find.byType(TermPane).last).dx -
        tester.getTopLeft(find.byType(TermPane).first).dx;
    expect(_clips(tester, find.byType(TermPane).last), [_nested(inset)]);
  });

  testWidgets("a menu's rows: the menu's corners less the inset, no line", (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        TermMenu(
          anchorBuilder: (context, anchor) =>
              TermButton(label: const Text('more'), onPressed: anchor.toggle),
          items: [
            TermMenuItem(label: const Text('rerun'), onPressed: () {}),
            TermMenuItem(label: const Text('cancel'), onPressed: () {}),
          ],
        ),
      ),
    );
    await tester.tap(find.text('more'));
    await tester.pumpAndSettle();
    final pane = find.byType(TermPane).last;
    final cw = _cell(tester);
    final row = find.ancestor(
      of: find.text('rerun'),
      matching: find.byType(DecoratedBox),
    );
    final inset =
        tester.getTopLeft(row.first).dx - tester.getTopLeft(pane).dx - cw / 2;
    final grounds = _grounds(tester, pane);
    expect(grounds, isNotEmpty);
    expect(grounds.toSet(), {_nested(inset)});
    for (final w in tester.widgetList<DecoratedBox>(
      find.descendant(of: pane, matching: find.byType(DecoratedBox)),
    )) {
      if (w.decoration case ShapeDecoration(:final OutlinedBorder shape)) {
        expect(shape.side, BorderSide.none);
      }
    }
    // Close the menu, so its overlay is gone before the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets("a framed group's buttons: its corners less the room", (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TermButtonGroup(
              children: [
                TermButton(label: const Text('rerun'), onPressed: () {}),
                TermButton(label: const Text('cancel'), onPressed: () {}),
              ],
            ),
            TermPane(
              child: TermButton(label: const Text('alone'), onPressed: () {}),
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    // The group's ground and its line: the theme's outline.
    expect(_grounds(tester, find.byType(TermButtonGroup)).first, _r);
    final room =
        tester.getTopLeft(find.byType(TermButton).first).dx -
        tester.getTopLeft(find.byType(TermButtonGroup)).dx;
    expect(room, greaterThan(0));
    for (final i in [0, 1]) {
      final face = tester.widget<CustomPaint>(
        find
            .descendant(
              of: find.byType(TermButton).at(i),
              matching: find.byWidgetPredicate(
                (w) => w is CustomPaint && w.painter != null,
              ),
            )
            .first,
      );
      expect(
        _radiusOf((face.painter! as dynamic).outline as ShapeBorder),
        _nested(room),
      );
    }
    // A button in a pane is not nested: it keeps the theme's shape.
    final alone = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(TermButton).last,
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter != null,
            ),
          )
          .first,
    );
    expect(_radiusOf((alone.painter! as dynamic).outline as ShapeBorder), _r);
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      "a toggle group's chosen end fills to the line, its corner concentric "
      '(${direction.name})',
      (tester) async {
        await tester.pumpWidget(
          _host(
            TermToggleGroup<String>(
              options: const ['day', 'week', 'month'],
              selected: const {'day'},
              onSelectionChanged: (_) {},
              labelOf: (v) => v,
            ),
            direction: direction,
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        final group = tester.getRect(find.byType(TermToggleGroup<String>));
        final chosen = [
          for (final w in tester.widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(TermToggleGroup<String>),
              matching: find.byType(ColoredBox),
            ),
          ))
            if (w.color.a > 0) tester.getRect(find.byWidget(w)),
        ];
        expect(chosen, hasLength(1));
        // The line is centred on the band's edge: its inner edge half a
        // line in, and the chosen end's fill starts there.
        if (direction == TextDirection.ltr) {
          expect(chosen.single.left, closeTo(group.left + _w / 2, 0.01));
        } else {
          expect(chosen.single.right, closeTo(group.right - _w / 2, 0.01));
        }
        expect(_clips(tester, find.byType(TermToggleGroup<String>)), [
          _r - _w / 2,
        ]);
      },
    );
  }
}
