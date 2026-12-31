import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart';

const _white = 0xFFFFFFFF, _grey = 0xFFD1D1D6;

void main() {
  Widget app(
    Widget list, {
    Size size = const Size(402, 874),
    TextDirection way = TextDirection.ltr,
  }) => Localizations(
    locale: const Locale('en'),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(
      textDirection: way,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: GlassScope(
          child: Overlay(
            initialEntries: [OverlayEntry(builder: (context) => list)],
          ),
        ),
      ),
    ),
  );

  void screen(WidgetTester tester, [Size size = const Size(402, 874)]) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<int Function(double x, double y)> picture(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final view = tester.binding.renderViews.first,
            image = await (view.debugLayer! as OffsetLayer).toImage(
              view.paintBounds,
            ),
            bytes = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
        return (double x, double y) {
          final at = (y.floor() * image.width + x.floor()) * 4;
          return 0xFF000000 |
              bytes.getUint8(at) << 16 |
              bytes.getUint8(at + 1) << 8 |
              bytes.getUint8(at + 2);
        };
      }))!;

  // From where to where a separator runs at [y].
  (double, double)? line(int Function(double, double) at, double y, double w) {
    final on = [
      for (var x = 0.0; x < w; x++)
        if (at(x, y) != _white) x,
    ];
    return on.isEmpty ? null : (on.first, on.last + 1);
  }

  Widget sections({bool lazy = false}) {
    const names = ['One', 'Two'];
    Widget row(String name) =>
        GlassListRow(key: ValueKey(name), title: Text(name), onTap: () {});
    return lazy
        ? ColoredBox(
            color: const Color(_white),
            child: CustomScrollView(
              slivers: [
                GlassSliverListSection<String>(
                  style: GlassListStyle.plain,
                  items: names,
                  itemBuilder: (context, name) => row(name),
                ),
              ],
            ),
          )
        : GlassList(
            style: GlassListStyle.plain,
            children: [
              GlassListSection(children: [for (final name in names) row(name)]),
            ],
          );
  }

  for (final (size, side) in const [
    (Size(402, 874), 16.0),
    (Size(820, 1180), 20.0),
  ]) {
    for (final lazy in [false, true]) {
      testWidgets(
        'rows reach from side to side of ${size.width}, their words and lines '
        'stand $side in${lazy ? ', built as they show' : ''}',
        (tester) async {
          screen(tester, size);
          for (final way in TextDirection.values) {
            await tester.pumpWidget(
              app(
                sections(lazy: lazy),
                size: size,
                way: way,
              ),
            );
            final one = tester.getRect(find.byKey(const ValueKey('One'))),
                two = tester.getRect(find.byKey(const ValueKey('Two')));
            expect(one, Rect.fromLTWH(0, 1, size.width, 52));
            expect(two.top, one.bottom);
            final words = tester.getRect(find.text('One'));
            expect(
              way == TextDirection.ltr ? words.left : size.width - words.right,
              side,
            );
            final at = await picture(tester), whole = (side, size.width - side);
            // Over the first row, where no header is, between the two and under the last.
            expect(line(at, 0, size.width), whole);
            expect(line(at, one.bottom - 1, size.width), whole);
            expect(line(at, two.bottom - 1, size.width), whole);
          }
        },
      );
    }
  }

  testWidgets('a held row is grey from side to side', (tester) async {
    screen(tester);
    await tester.pumpWidget(app(sections()));
    final hold = await tester.startGesture(const Offset(200, 80));
    await tester.pump(const Duration(milliseconds: 400));
    final at = await picture(tester);
    expect([at(0, 80), at(401, 80), at(0, 30)], [_grey, _grey, _white]);
    await hold.up();
    await tester.pumpAndSettle();
  });

  testWidgets('chosen rows are grey on a phone, with the line between them, '
      'and in the accent on an iPad', (tester) async {
    for (final (size, phone) in const [
      (Size(402, 874), true),
      (Size(820, 1180), false),
    ]) {
      screen(tester, size);
      await tester.pumpWidget(
        app(
          size: size,
          const GlassList(
            style: GlassListStyle.plain,
            children: [
              GlassListSection(
                children: [
                  GlassListRow(title: Text('One'), selected: true),
                  GlassListRow(title: Text('Two'), selected: true),
                ],
              ),
            ],
          ),
        ),
      );
      final at = await picture(tester), fill = at(0, 20);
      expect(at(size.width - 1, 20), fill);
      expect(at(0, 80), fill);
      expect(fill == _grey, phone);
      expect(at(200, 52) != fill, phone);
    }
  });

  testWidgets(
    'while the list is edited a chosen row is in the accent only in an '
    "iPad's plain list",
    (tester) async {
      for (final (size, style, lit) in const [
        (Size(402, 874), GlassListStyle.plain, false),
        (Size(402, 874), GlassListStyle.grouped, false),
        (Size(820, 1180), GlassListStyle.plain, true),
        (Size(820, 1180), GlassListStyle.grouped, false),
      ]) {
        screen(tester, size);
        // Its overlay keeps the first page it was given.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          app(
            size: size,
            RawListSelection<int>(
              values: const [0, 1, 2],
              selected: const {0, 1},
              multiple: true,
              editing: true,
              onChanged: (_) {},
              child: GlassList(
                style: style,
                children: [
                  GlassListSection(
                    children: [
                      for (var i = 0; i < 3; i++)
                        RawListSelectionItem<int>(
                          value: i,
                          builder: (context, row) =>
                              GlassListRow(title: Text('Row $i')),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final at = await picture(tester),
            why = '$size $style',
            plain = style == GlassListStyle.plain,
            row = tester.getRect(find.byType(GlassListRow).first),
            one = at(row.right - 2, row.center.dy),
            words = tester.getRect(find.text('Row 0'));
        expect(one != _grey, lit, reason: why);
        expect(
          words.left - row.left,
          (size.width == 402 && plain ? 16 : 20) + 40,
          reason: why,
        );
        // The line between two chosen rows, in the middle of the page.
        expect(
          at(size.width / 2, row.bottom - 1) != one,
          plain && !lit,
          reason: why,
        );
        // The circle's disc beside its checkmark.
        final disc = at(words.left - 40 + 1 + 4, row.center.dy - 4);
        expect(disc == _white, lit, reason: why);
      }
    },
  );

  testWidgets(
    'chosen rows meet without a seam between two pixels, and the line '
    'over them stays',
    (tester) async {
      screen(tester);
      for (final style in GlassListStyle.values) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          app(
            RawListSelection<int>(
              values: const [0, 1, 2, 3, 4],
              selected: const {0, 1, 3, 4},
              multiple: true,
              editing: true,
              onChanged: (_) {},
              child: GlassList(
                style: style,
                // A card has half a point over it already.
                padding: EdgeInsets.only(
                  top: style == GlassListStyle.plain ? 20.5 : 20,
                ),
                children: [
                  GlassListSection(
                    children: [
                      for (var i = 0; i < 5; i++)
                        RawListSelectionItem<int>(
                          value: i,
                          builder: (context, row) =>
                              GlassListRow(title: Text('Row $i')),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final at = await picture(tester);
        Rect row(int i) => tester.getRect(find.byType(GlassListRow).at(i));
        for (final i in [0, 3]) {
          final foot = row(i).bottom, x = row(i).left + 8;
          expect(foot % 1, .5, reason: '$style');
          for (var y = foot - 4; y < foot + 4; y++) {
            expect(at(x, y), _grey, reason: '$style $i at $y');
          }
        }
        final foot = row(2).bottom, x = row(2).center.dx;
        expect(
          [for (var y = foot - 3; y < foot; y++) at(x, y)],
          contains(isNot(anyOf(_white, _grey))),
          reason: '$style',
        );
      }
    },
  );

  testWidgets('a header stands over its rows, 22 under the section before', (
    tester,
  ) async {
    screen(tester);
    await tester.pumpWidget(
      app(
        const GlassList(
          style: GlassListStyle.plain,
          children: [
            GlassListSection(
              header: Text('A'),
              children: [GlassListRow(title: Text('One'))],
            ),
            GlassListSection(
              header: Text('B'),
              children: [GlassListRow(title: Text('Two'))],
            ),
          ],
        ),
      ),
    );
    Rect row(String name) => tester.getRect(
      find.ancestor(of: find.text(name), matching: find.byType(GlassListRow)),
    );
    final high = row('One').top;
    expect(high, closeTo(40.3, .5));
    expect(row('Two').top - row('One').bottom, 22 + high);
    expect(tester.getTopLeft(find.text('A')).dx, 16);
  });

  testWidgets('a row put in order goes as wide as the page', (tester) async {
    screen(tester);
    var order = ['One', 'Two', 'Three'];
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => GlassList(
            style: GlassListStyle.plain,
            children: [
              GlassReorderableSection<String>(
                items: order,
                labelOf: (name) => name,
                onReorder: (from, to) => setState(() {
                  final names = [...order];
                  names.insert(to, names.removeAt(from));
                  order = names;
                }),
                itemBuilder: (context, name, grabber) =>
                    GlassListRow(title: Text(name), trailing: grabber),
              ),
            ],
          ),
        ),
      ),
    );
    final drag = await tester.startGesture(tester.getCenter(find.text('One')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(const Offset(0, 11));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    final lifted = tester.getRect(
      find.ancestor(
        of: find.text('One').last,
        matching: find.byType(GlassListRow),
      ),
    );
    expect((lifted.left, lifted.width), (0, 402));
    await drag.up();
    await tester.pumpAndSettle();
    expect(order, ['Two', 'One', 'Three']);
  });

  testWidgets('rows that come and go leave the lines whole', (tester) async {
    screen(tester);
    for (final names in const [
      ['One', 'Two', 'Three'],
      ['One', 'Three'],
      ['One', 'Two', 'Three'],
      ['Two'],
    ]) {
      await tester.pumpWidget(
        app(
          GlassList(
            style: GlassListStyle.plain,
            children: [
              GlassListSection(
                children: [
                  for (final name in names)
                    GlassListRow(key: ValueKey(name), title: Text(name)),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      final at = await picture(tester);
      for (var i = 1; i <= names.length; i++) {
        expect(line(at, 52.0 * i, 402), (16, 386), reason: '$names $i');
      }
    }
  });
}
