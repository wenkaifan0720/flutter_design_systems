import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/faint.dart' show Faint, Strength;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;

import 'scene.dart';

const _page = Color(0xFFF2F2F7);

/// [child] across a page of 440 by 480, at its top.
Widget _on(
  Widget child, {
  double text = 1,
  TextDirection way = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  bool contrast = false,
  bool still = false,
}) => stage(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: SizedBox(
        width: 440,
        height: 480,
        child: SingleChildScrollView(child: child),
      ),
    ),
  ),
  color: brightness == Brightness.dark ? const Color(0xFF000000) : _page,
  brightness: brightness,
  text: text,
  way: way,
  contrast: contrast,
);

Widget _trip({bool enabled = true, VoidCallback? go}) => GlassListSection(
  header: const Text('Trip'),
  footer: const Text('Stops show on the map in this order.'),
  children: [
    const GlassListRow(
      title: Text('Name'),
      additionalInfo: Text('Mira Okafor'),
    ),
    GlassListRow(
      title: const Text('Places'),
      accessory: GlassRowAccessory.chevron,
      onTap: go ?? () {},
      enabled: enabled,
    ),
    const GlassListRow(title: Text('Night market'), subtitle: Text('Old town')),
    const GlassListRow(
      title: Text('Kyoto'),
      accessory: GlassRowAccessory.checkmark,
    ),
    GlassListRow(
      title: const Text('Add a stop'),
      role: GlassRowRole.action,
      onTap: () {},
      enabled: enabled,
    ),
  ],
);

// Apple's line for text of s points, and the card's top under a header at the default size: 9.35 + the line + 8.9.
double _line(double s) => 1.12 * s + 3.1;
final _cardTop = 9.35 + _line(17) + 8.9;

// What the row of [title] paints, separator and all.
RenderObject _paintOf(WidgetTester t, String title) => t.renderObject(
  find
      .descendant(
        of: find
            .ancestor(of: find.text(title), matching: find.byType(GlassListRow))
            .first,
        matching: find.byType(CustomPaint),
      )
      .first,
);

Rect _row(WidgetTester t, String title) => t.getRect(
  find
      .ancestor(of: find.text(title), matching: find.byType(GlassListRow))
      .first,
);

// A one-point separator from [left] to [right] at the foot of a row [h] high.
PaintPattern _rule(
  double h,
  Color color, {
  double left = 20,
  double right = 380,
}) => paints
  ..something((method, args) {
    if (method != #drawRect) return false;
    final r = args[0] as Rect;
    return (args[1] as Paint).color.toARGB32() == color.toARGB32() &&
        (r.left - left).abs() < .01 &&
        (r.right - right).abs() < .01 &&
        (r.top - (h - 1)).abs() < .01 &&
        (r.bottom - h).abs() < .01;
  });

void _near(List<int> seen, List<int> want, {int by = 4, String what = ''}) {
  for (var c = 0; c < 3; c++) {
    expect(
      (seen[c] - want[c]).abs(),
      lessThanOrEqualTo(by),
      reason: '$what: $seen, not $want',
    );
  }
}

// The spring of Apple's disclosure: critically damped, a response of 0.3 s.
double _spring(double t) {
  const w = 2 * math.pi / .3;
  return 1 - (1 + w * t) * math.exp(-w * t);
}

const _stays = [
  ('Kyoto', 'Japan', '4', '€820'),
  ('Lisbon', 'Portugal', '3', '€540'),
  ('Hobart', 'Australia', '5', '€910'),
];

// A table of three stays in a box [width] wide; the test view is made wide enough for the iPad's 834.
Widget _table({
  double width = 834,
  int? chosen,
  int? sort = 0,
  bool up = true,
  bool enabled = true,
  GlassTableSort? onSort,
  void Function(String place, bool chosen)? onPick,
  Brightness brightness = Brightness.light,
  bool contrast = false,
  double text = 1,
  TextDirection way = TextDirection.ltr,
}) => stage(
  SizedBox(
    width: width,
    height: 600,
    child: GlassTable(
      enabled: enabled,
      sortColumnIndex: sort,
      sortAscending: up,
      columns: [
        for (final title in ['Place', 'Country', 'Nights', 'Cost'])
          GlassTableColumn(label: Text(title), onSort: onSort ?? (_, _) {}),
      ],
      rows: [
        for (final (i, (place, country, nights, cost)) in _stays.indexed)
          GlassTableRow(
            key: ValueKey(place),
            selected: chosen == i,
            onSelectChanged: (on) => onPick?.call(place, on),
            cells: [Text(place), Text(country), Text(nights), Text(cost)],
          ),
      ],
    ),
  ),
  color: brightness == Brightness.dark
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF),
  brightness: brightness,
  contrast: contrast,
  text: text,
  way: way,
);

Future<void> _wide(WidgetTester t) async {
  t.view.physicalSize = const Size(1000, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Offset _origin(WidgetTester t) => t.getTopLeft(find.byType(GlassTable));

final _rowPaint = find.byWidgetPredicate(
  (w) =>
      w is CustomPaint &&
      w.painter.runtimeType.toString() == '_TableRowPainter',
);
final _sortPaint = find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter.runtimeType.toString() == '_SortPainter',
);

RenderObject _tpaint(WidgetTester t, String cell) => t.renderObject(
  find.ancestor(of: find.text(cell), matching: _rowPaint).first,
);

Rect _trow(WidgetTester t, String cell) =>
    t.getRect(find.ancestor(of: find.text(cell), matching: _rowPaint).first);

int _ink(WidgetTester t, String words) => t
    .renderObject<RenderParagraph>(find.text(words))
    .text
    .style!
    .color!
    .toARGB32();

// The chosen row's fill: a path in [color] from [left] to [right].
PaintPattern _fill(Color color, double left, double right) =>
    paints..something((method, args) {
      if (method != #drawPath) return false;
      final b = (args[0] as Path).getBounds();
      return (args[1] as Paint).color.toARGB32() == color.toARGB32() &&
          (b.left - left).abs() < .01 &&
          (b.right - right).abs() < .01;
    });

void _none(int _) {}

void main() {
  SceneBinding.instance;

  group('section', () {
    testWidgets(
      'every text keeps its own direction and stands at the page start',
      (t) async {
        const stop = 'Stops in this order.'; // one line in the test font
        await t.pumpWidget(
          _on(
            const GlassListSection(
              header: Text('Trip'),
              footer: Text(stop),
              children: [
                GlassListRow(
                  title: Text('Night market'),
                  subtitle: Text('Old town, open late.'),
                  additionalInfo: Text('Open.'),
                ),
                GlassListRow(title: Text('15:00')),
              ],
            ),
            way: TextDirection.rtl,
          ),
        );
        for (final words in [
          'Trip',
          stop,
          'Night market',
          'Old town, open late.',
          'Open.',
        ]) {
          final p = t.renderObject<RenderParagraph>(find.text(words));
          expect(p.textDirection, TextDirection.ltr, reason: words);
          expect(p.textAlign, TextAlign.right, reason: words);
        }
        // The full stop at the end of the line, on the right; the line's end at the page's start (the card's inset, 400).
        final foot = t.renderObject<RenderParagraph>(find.text(stop));
        double left(int i) => foot
            .getBoxesForSelection(
              TextSelection(baseOffset: i, extentOffset: i + 1),
            )
            .first
            .left;
        expect(left(stop.length - 1), greaterThan(left(0)));
        final end = foot
            .localToGlobal(
              Offset(
                foot
                    .getBoxesForSelection(
                      const TextSelection(
                        baseOffset: 0,
                        extentOffset: stop.length,
                      ),
                    )
                    .last
                    .right,
                0,
              ),
            )
            .dx;
        expect(
          end - t.getTopLeft(find.byType(GlassListSection)).dx,
          moreOrLessEquals(400, epsilon: .5),
        );
        // Words without a letter keep the page's direction.
        expect(
          t.renderObject<RenderParagraph>(find.text('15:00')).textDirection,
          TextDirection.rtl,
        );

        // Hebrew on a left-to-right page: right to left, still at the left.
        await t.pumpWidget(
          _on(
            const GlassListSection(
              children: [GlassListRow(title: Text('שלום עולם'))],
            ),
          ),
        );
        final he = t.renderObject<RenderParagraph>(find.text('שלום עולם'));
        expect(he.textDirection, TextDirection.rtl);
        expect(he.textAlign, TextAlign.left);
        expect(
          t.getTopLeft(find.text('שלום עולם')).dx -
              t.getTopLeft(find.byType(GlassListSection)).dx,
          moreOrLessEquals(40, epsilon: .5),
        );
      },
    );

    testWidgets(
      'a white card 20 points in from each side under its header, rows 52 points apart, 70.8 with a subtitle',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(_trip()));
        await t.pumpAndSettle();
        final name = _row(t, 'Name');
        expect(name.left, 20);
        expect(name.width, 400);
        // The test font's lines come whole points high.
        expect(name.top, moreOrLessEquals(_cardTop, epsilon: .3));
        expect(name.height, 52);
        expect(_row(t, 'Places').height, 52);
        expect(
          _row(t, 'Night market').height,
          moreOrLessEquals(14.5 + _line(17) + _line(15) + 14.3, epsilon: .3),
        );
        final seen = await see(t);
        _near(seen.colour(Offset(200, name.top + 4)), [
          255,
          255,
          255,
        ], what: 'card');
        _near(seen.colour(Offset(10, name.top + 4)), [
          242,
          242,
          247,
        ], what: 'page beside it');
        // The corner eases in: the page shows at its very corner, the card 26 points along its edge.
        _near(seen.colour(Offset(21, name.top + 1)), [
          242,
          242,
          247,
        ], what: 'corner');
        _near(seen.colour(Offset(50, name.top + 1)), [
          255,
          255,
          255,
        ], what: 'edge past the corner');
      },
    );

    testWidgets(
      'a one-point separator under each row but the last, from where its words start to 20 points from the end',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(_trip()));
        await t.pumpAndSettle();
        const rule = Color(0x1E3C3C3C);
        for (final title in ['Name', 'Places', 'Night market', 'Kyoto']) {
          final h = _row(t, title).height;
          expect(_paintOf(t, title), _rule(h, rule), reason: title);
        }
        expect(_paintOf(t, 'Add a stop'), isNot(paints..rect(color: rule)));
      },
    );

    testWidgets(
      'the header is a heading in the secondary grey, 17 points semibold; the footer 13 points',
      (t) async {
        await ready(t);
        final handle = t.ensureSemantics();
        await t.pumpWidget(_on(_trip()));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text('Trip')),
          isSemantics(label: 'Trip', isHeader: true),
        );
        final header = t
            .renderObject<RenderParagraph>(find.text('Trip'))
            .text
            .style!;
        expect(header.fontWeight, FontWeight.w600);
        expect(header.color, const Color(0x993C3C43));
        expect(
          t
              .renderObject<RenderParagraph>(
                find.text('Stops show on the map in this order.'),
              )
              .text
              .style!
              .fontSize,
          13,
        );
        handle.dispose();
      },
    );

    testWidgets(
      'at 200 % the header and the footer grow with the text, the rows with them, and no word is cut',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(_trip(), text: 2));
        await t.pumpAndSettle();
        double size(String words) {
          final p = t.renderObject<RenderParagraph>(find.text(words));
          return p.textScaler.scale(p.text.style!.fontSize!);
        }

        expect(size('Trip'), 34);
        expect(size('Stops show on the map in this order.'), 26);
        expect(
          t
              .getSize(
                find.ancestor(
                  of: find.text('Kyoto'),
                  matching: find.byType(GlassListRow),
                ),
              )
              .height,
          greaterThan(52 * 1.3),
        );
        // The card under the header's line of 34 points, 10.7 under the page's top and 9.2 over the card.
        expect(
          _row(t, 'Name').top,
          moreOrLessEquals(
            9.35 + .08 * 17 + _line(34) + 8.9 + .015 * 17,
            epsilon: 1,
          ),
        );
        expectWordsWhole(t, find.byType(GlassListSection));
      },
    );

    testWidgets(
      'the card and the separators go dark and stronger with the page',
      (t) async {
        await ready(t);
        for (final (brightness, contrast, card, rule) in [
          (Brightness.dark, false, [28, 28, 30], const Color(0x80545458)),
          (Brightness.dark, true, [36, 36, 38], const Color(0x80545458)),
          (Brightness.light, true, [255, 255, 255], const Color(0x1E3C3C3C)),
        ]) {
          await t.pumpWidget(
            _on(_trip(), brightness: brightness, contrast: contrast),
          );
          await t.pumpAndSettle();
          final seen = await see(t);
          _near(
            seen.colour(Offset(200, _row(t, 'Name').top + 4)),
            card,
            what: '$brightness $contrast',
          );
          final h = _row(t, 'Name').height;
          expect(_paintOf(t, 'Name'), _rule(h, rule));
        }
      },
    );

    testWidgets(
      'a list paints the grouped page under its sections, unless asked not to',
      (t) async {
        await ready(t);
        for (final (contrast, background, want) in [
          (false, true, [242, 242, 247]),
          (true, true, [235, 235, 240]),
          (false, false, [10, 20, 30]),
        ]) {
          await t.pumpWidget(
            stage(
              SizedBox(
                width: 440,
                height: 480,
                child: GlassList(background: background, children: [_trip()]),
              ),
              color: const Color(0xFF0A141E),
              contrast: contrast,
            ),
          );
          await t.pumpAndSettle();
          _near(
            (await see(t)).colour(const Offset(10, 470)),
            want,
            what: 'contrast $contrast, background $background',
          );
        }
      },
    );
  });

  group('row', () {
    testWidgets(
      'a value at the end in grey on the title line; under the title from accessibility size 1',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(_trip()));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.text('Mira Okafor')).right,
          moreOrLessEquals(400, epsilon: .01),
        );
        expect(
          t.getRect(find.text('Mira Okafor')).top,
          moreOrLessEquals(t.getRect(find.text('Name')).top, epsilon: .01),
        );
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Mira Okafor'))
              .text
              .style!
              .color,
          const Color(0x993C3C43),
        );
        await t.pumpWidget(_on(_trip(), text: 28 / 17));
        await t.pumpAndSettle();
        final title = t.getRect(find.text('Name')),
            value = t.getRect(find.text('Mira Okafor'));
        expect(value.left, title.left);
        // Apple's: the value's line 3.2 points under the title's.
        expect(value.top - title.bottom, moreOrLessEquals(3.16, epsilon: .01));
      },
    );

    testWidgets(
      "a long value wraps at the end in what the title leaves, and the title keeps its width, as UIKit's value1",
      (t) async {
        Widget row(
          double width,
          Widget title,
          Widget value, {
          TextDirection way = TextDirection.ltr,
        }) => _on(
          Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: width,
              child: GlassListSection(
                margin: EdgeInsets.zero,
                children: [GlassListRow(title: title, additionalInfo: value)],
              ),
            ),
          ),
          way: way,
        );
        for (final width in [330.0, 370.0, 400.0]) {
          await t.pumpWidget(
            row(
              width,
              const Text('Surface'),
              const Text('Earth and boardwalk'),
            ),
          );
          expect(t.takeException(), isNull, reason: 'at $width');
          final title = t.getRect(find.text('Surface')),
              value = t.getRect(find.text('Earth and boardwalk'));
          expect(
            title.width,
            7 * 17,
            reason: 'the title keeps its width at $width',
          );
          expect(title.height, lessThan(30), reason: 'on one line at $width');
          expect(value.left, greaterThanOrEqualTo(title.right + 8));
          expect(
            value.right,
            lessThanOrEqualTo(
              t.getRect(find.byType(GlassListSection)).right - 20 + .01,
            ),
          );
          // 19 letters of 17 don't fit in what is left: the value wraps, its lines ending at the end.
          expect(value.height, greaterThan(40), reason: 'wrapped at $width');
        }
        // A long title and a short value: the value keeps its word, and the title wraps in the rest.
        await t.pumpWidget(
          row(330, const Text('Allow notifications'), const Text('On')),
        );
        expect(t.takeException(), isNull);
        expect(t.getRect(find.text('On')).width, 2 * 17);
        expect(
          t.getRect(find.text('Allow notifications')).height,
          greaterThan(40),
        );
        // Right to left, the title on the right and the value wrapping on the left.
        await t.pumpWidget(
          row(
            330,
            const Text('Surface'),
            const Text('Earth and boardwalk'),
            way: TextDirection.rtl,
          ),
        );
        expect(t.takeException(), isNull);
        final card = t.getRect(find.byType(GlassListSection));
        expect(t.getRect(find.text('Surface')).right, card.right - 20);
        expect(
          t.getRect(find.text('Earth and boardwalk')).left,
          greaterThanOrEqualTo(card.left + 20 - .01),
        );
        expect(
          t.getRect(find.text('Earth and boardwalk')).right,
          lessThanOrEqualTo(t.getRect(find.text('Surface')).left - 8),
        );
      },
    );

    testWidgets(
      'rows grow with the text as Apple\'s do; a subtitle grows faster past accessibility size 3',
      (t) async {
        await ready(t);
        for (final (s, pitch) in [
          (23.0, 59.0),
          (28.0, 63.67),
          (33.0, 69.67),
          (40.0, 78.0),
          (53.0, 93.33),
        ]) {
          await t.pumpWidget(_on(_trip(), text: s / 17));
          await t.pumpAndSettle();
          expect(
            _row(t, 'Places').height,
            moreOrLessEquals(pitch, epsilon: 1.1),
            reason: '$s points',
          );
        }
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Old town'))
              .textScaler
              .scale(15),
          moreOrLessEquals(49, epsilon: .01),
        );
      },
    );

    testWidgets(
      'held, a row turns grey over its separators, and fades back on a spring of 0.28 s; at once where nothing may move',
      (t) async {
        await ready(t);
        for (final still in [false, true]) {
          await t.pumpWidget(_on(_trip(), still: still));
          await t.pumpAndSettle();
          final places = _row(t, 'Places'), at = Offset(300, places.center.dy);
          final hand = await t.startGesture(at);
          // A finger has to rest first.
          var seen = await see(t, const Duration(milliseconds: 160));
          _near(seen.colour(at), [209, 209, 214], what: 'held');
          _near(
            seen.colour(Offset(300, places.top - .5)),
            [209, 209, 214],
            by: 8,
            what: 'the separator above',
          );
          // Held past the core's shortest press (0.1 s), so the fade starts as the finger lifts.
          await t.pump(const Duration(milliseconds: 200));
          await hand.up();
          await t.pump();
          seen = await see(t, const Duration(milliseconds: 90));
          if (still) {
            _near(seen.colour(at), [255, 255, 255], what: 'let go, still');
          } else {
            expect(
              seen.colour(at)[0],
              inExclusiveRange(212, 252),
              reason: 'half way back',
            );
          }
          seen = await see(t, const Duration(milliseconds: 300));
          _near(seen.colour(at), [255, 255, 255], what: 'back');
        }
      },
    );

    testWidgets(
      'a link is a button with a chevron at the end; a checkmark row is the chosen one',
      (t) async {
        await ready(t);
        final handle = t.ensureSemantics();
        var went = 0;
        await t.pumpWidget(_on(_trip(go: () => went++)));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text('Places')),
          isSemantics(
            label: 'Places',
            isButton: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Kyoto')),
          isSemantics(label: 'Kyoto', isSelected: true),
        );
        expect(
          t.getSemantics(find.text('Name')),
          isSemantics(label: 'Name\nMira Okafor'),
        );
        await t.tap(find.text('Places'));
        await t.pumpAndSettle();
        expect(went, 1);
        handle.dispose();
      },
    );

    testWidgets(
      'the keyboard reaches a row with a ring along its edge; Enter and Space press it',
      (t) async {
        await ready(t);
        var went = 0;
        await t.pumpWidget(_on(_trip(go: () => went++)));
        await t.pumpAndSettle();
        final ring = find.byWidgetPredicate((w) => w is Ring && w.shown);
        expect(ring, findsNothing);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(ring, findsOneWidget);
        expect(t.getRect(ring), _row(t, 'Places'));
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pumpAndSettle();
        expect(went, 2);
      },
    );

    testWidgets(
      'disabled, a link is at half its strength; an action\'s words a faint grey',
      (t) async {
        await ready(t);
        final handle = t.ensureSemantics();
        var went = 0;
        await t.pumpWidget(_on(_trip(enabled: false, go: () => went++)));
        await t.pumpAndSettle();
        expect(
          t
              .widget<Faint>(
                find
                    .ancestor(
                      of: find.text('Places'),
                      matching: find.byType(Faint),
                    )
                    .first,
              )
              .off,
          isTrue,
        );
        expect(
          t
              .widget<Faint>(
                find
                    .ancestor(
                      of: find.text('Add a stop'),
                      matching: find.byType(Faint),
                    )
                    .first,
              )
              .off,
          isFalse,
        );
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Add a stop'))
              .text
              .style!
              .color,
          const Color(0xFF000000).withValues(alpha: .25),
        );
        expect(
          t.getSemantics(find.text('Places')),
          isSemantics(
            label: 'Places',
            isButton: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        await t.tap(find.text('Places'), warnIfMissed: false);
        expect(went, 0);
        handle.dispose();
      },
    );

    testWidgets(
      'right to left, the words start on the right and the chevron points left on the left',
      (t) async {
        await ready(t);
        for (final way in TextDirection.values) {
          await t.pumpWidget(_on(_trip(), way: way));
          await t.pumpAndSettle();
          final chevron = t.getRect(
            find
                .descendant(
                  of: find.ancestor(
                    of: find.text('Places'),
                    matching: find.byType(GlassListRow),
                  ),
                  matching: find.byType(CustomPaint),
                )
                .last,
          );
          // Apple's chevron: 7 by 12 at 17 points, 2.33 points before the words' end.
          expect(chevron.width, moreOrLessEquals(.41 * 17, epsilon: .01));
          expect(chevron.height, moreOrLessEquals(.706 * 17, epsilon: .01));
          if (way == TextDirection.ltr) {
            expect(chevron.right, moreOrLessEquals(400 - 2.33, epsilon: .01));
            expect(t.getRect(find.text('Places')).left, 40);
          } else {
            expect(chevron.left, moreOrLessEquals(40 + 2.33, epsilon: .01));
            expect(t.getRect(find.text('Places')).right, 400);
          }
        }
      },
    );

    testWidgets(
      'a switch at the end reaches 2 points past the words\' end, as Apple\'s',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(
            GlassListSection(
              children: [
                GlassListRow(
                  title: const Text('Reminders'),
                  trailing: GlassSwitch(value: true, onChanged: (_) {}),
                ),
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.getRect(find.byType(GlassSwitch)).right, 402);
      },
    );
  });

  group('disclosure', () {
    Widget more({
      bool? open,
      ValueChanged<bool>? changed,
      bool initiallyExpanded = false,
    }) => GlassListSection(
      children: [
        GlassDisclosure(
          title: const Text('Details'),
          initiallyExpanded: initiallyExpanded,
          onExpansionChanged: changed,
          children: const [GlassListRow(title: Text('Check-in 15:00'))],
        ),
        const GlassListRow(title: Text('Archive')),
      ],
    );

    testWidgets(
      'the arrow towards the end opens it, the one towards the start shuts it',
      (t) async {
        for (final way in TextDirection.values) {
          final into = way == TextDirection.ltr
                  ? LogicalKeyboardKey.arrowRight
                  : LogicalKeyboardKey.arrowLeft,
              out = way == TextDirection.ltr
                  ? LogicalKeyboardKey.arrowLeft
                  : LogicalKeyboardKey.arrowRight;
          await ready(t);
          final changes = <bool>[];
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            _on(
              Directionality(
                textDirection: way,
                child: more(changed: changes.add),
              ),
            ),
          );
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          for (final key in [out, into, into, out]) {
            await t.sendKeyEvent(key);
            await t.pumpAndSettle();
          }
          expect(changes, [true, false], reason: way.name);
        }
      },
    );

    testWidgets(
      'opens on Apple\'s spring, the rows under it moving down as its rows come in place, faded in',
      (t) async {
        await ready(t);
        final changes = <bool>[];
        await t.pumpWidget(_on(more(changed: changes.add)));
        await t.pumpAndSettle();
        final top = _row(t, 'Archive').top;
        expect(find.text('Check-in 15:00'), findsNothing);
        await t.tap(find.text('Details'));
        await t.pump();
        expect(changes, [true]);
        for (final ms in [50, 100, 200]) {
          await t.pump(
            Duration(
              milliseconds:
                  ms -
                  (ms == 50
                      ? 0
                      : ms == 100
                      ? 50
                      : 100),
            ),
          );
          final x = _spring(ms / 1000);
          expect(
            _row(t, 'Archive').top,
            moreOrLessEquals(top + 52 * x, epsilon: .6),
            reason: '${ms}ms',
          );
          // The new row stays where it will be, uncovered from the top.
          expect(
            _row(t, 'Check-in 15:00').top,
            moreOrLessEquals(top, epsilon: .01),
          );
        }
        await t.pumpAndSettle();
        expect(
          _row(t, 'Archive').top,
          moreOrLessEquals(top + 52, epsilon: .01),
        );
        // Its words are set in 20 more, and so is the separator under its header.
        expect(t.getRect(find.text('Check-in 15:00')).left, 60);
      },
    );

    testWidgets(
      "with Reduce Motion it opens and shuts as ever, as an iPhone's does, and without animations at once",
      (t) async {
        addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
        await ready(t);
        // Where the row under it lies, picture by picture, as it opens and as it shuts.
        // [none]: by the device's own setting, as Android's "Remove animations".
        Future<List<double>> way({
          bool calm = false,
          bool still = false,
          bool none = false,
        }) async {
          t.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(reduceMotion: calm);
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            RawMotionScope(
              mode: still ? RawMotionMode.off : RawMotionMode.full,
              child: _on(
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(disableAnimations: calm || none),
                    child: more(),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final tops = <double>[];
          for (var i = 0; i < 2; i++) {
            await t.tap(find.text('Details'));
            for (var frame = 0; frame < 12; frame++) {
              await t.pump(const Duration(milliseconds: 16));
              tops.add(_row(t, 'Archive').top);
            }
            await t.pumpAndSettle();
          }
          return tops;
        }

        final moving = await way(), still = await way(still: true);
        expect(moving.toSet().length, greaterThan(12));
        expect(still.toSet(), hasLength(2));
        expect(await way(none: true), still);
        expect(await way(calm: true), moving);
      },
    );

    testWidgets(
      'the chevron points along the line shut and down open, in the ink',
      (t) async {
        await ready(t);
        final handle = t.ensureSemantics();
        await t.pumpWidget(_on(more()));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text('Details')),
          isSemantics(
            label: 'Details',
            isButton: true,
            hasExpandedState: true,
            isExpanded: false,
          ),
        );
        await t.tap(find.text('Details'));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text('Details')),
          isSemantics(
            label: 'Details',
            isButton: true,
            hasExpandedState: true,
            isExpanded: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'at 200 % its row grows as a plain row does and its chevron with the text',
      (t) async {
        await ready(t);
        final chevron = find.descendant(
          of: find.byType(GlassDisclosure),
          matching: find.byType(CustomPaint),
        );
        Size? small;
        for (final text in [1.0, 2.0]) {
          await t.pumpWidget(_on(more(), text: text));
          await t.pumpAndSettle();
          final row = t.getSize(find.byType(GlassDisclosure)).height,
              plain = t
                  .getSize(
                    find.ancestor(
                      of: find.text('Archive'),
                      matching: find.byType(GlassListRow),
                    ),
                  )
                  .height;
          expect(
            row,
            moreOrLessEquals(plain, epsilon: .01),
            reason: 'at $text',
          );
          final mark = t.getSize(
            chevron
                .evaluate()
                .map((e) => find.byWidget(e.widget))
                .firstWhere((f) => t.getSize(f).width < 40),
          );
          if (small == null) {
            small = mark;
            expect(mark.width, moreOrLessEquals(12, epsilon: .01));
            expect(mark.height, moreOrLessEquals(12, epsilon: .01));
          } else {
            expect(
              mark.width,
              moreOrLessEquals(small.width * 2, epsilon: .01),
              reason: 'the chevron grows with the text',
            );
            expect(row, greaterThan(52 * 1.3));
          }
        }
        expectWordsWhole(t, find.byType(GlassListSection));
      },
    );

    testWidgets(
      'Enter and Space open and shut it from the keyboard; at once where nothing may move',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(more(), still: true));
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        await t.pump();
        expect(_row(t, 'Check-in 15:00').height, 52);
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pump();
        await t.pump();
        expect(find.text('Check-in 15:00'), findsNothing);
      },
    );
  });

  group('table', () {
    testWidgets(
      'wide: titles over columns of equal width, rows of 52 with a separator under each, as iPadOS draws it',
      (t) async {
        await _wide(t);
        await t.pumpWidget(_table());
        final o = _origin(t);
        // The titles 4 points into cells a quarter of 20 to 814 wide; the cells 8 points apart from 28.
        for (final (i, title) in [
          'Place',
          'Country',
          'Nights',
          'Cost',
        ].indexed) {
          expect(
            t.getTopLeft(find.text(title)).dx - o.dx,
            moreOrLessEquals(24 + 198.5 * i, epsilon: .01),
            reason: title,
          );
        }
        for (final (i, cell) in ['Kyoto', 'Japan', '4', '€820'].indexed) {
          expect(
            t.getTopLeft(find.text(cell)).dx - o.dx,
            moreOrLessEquals(28 + 196.5 * i, epsilon: .01),
            reason: cell,
          );
        }
        // Under a header of 30, rows of 52, a separator at the foot of each from 28 to 806, the last too.
        expect(_trow(t, 'Kyoto').top - o.dy, moreOrLessEquals(30, epsilon: .3));
        for (final place in ['Kyoto', 'Lisbon', 'Hobart']) {
          expect(_trow(t, place).height, moreOrLessEquals(52, epsilon: .01));
          expect(
            _tpaint(t, place),
            _rule(52, const Color(0xFFE8E8E8), left: 28, right: 806),
          );
        }
        // Titles 15 points semibold in the accent colour; the first column in the ink, the others at half.
        final title = t.renderObject<RenderParagraph>(find.text('Place'));
        expect(title.text.style!.fontWeight, FontWeight.w600);
        expect(
          title.textScaler.scale(title.text.style!.fontSize!),
          moreOrLessEquals(15, epsilon: .01),
        );
        expect(_ink(t, 'Place'), 0xFF0088FF);
        expect(_ink(t, 'Kyoto'), 0xFF000000);
        expect(_ink(t, 'Japan'), 0x80000000);
      },
    );

    testWidgets(
      'a tap on a title sorts by it, again the other way; a chevron after the sorted title',
      (t) async {
        await _wide(t);
        final calls = <(int, bool)>[];
        await t.pumpWidget(_table(onSort: (i, up) => calls.add((i, up))));
        expect(_sortPaint, findsOneWidget);
        expect(
          t.getTopLeft(_sortPaint).dx,
          greaterThan(t.getTopRight(find.text('Place')).dx),
        );
        expect(
          t.getTopRight(_sortPaint).dx,
          lessThan(t.getTopLeft(find.text('Country')).dx),
        );
        await t.tap(find.text('Country'));
        await t.tap(find.text('Place'));
        await t.pumpWidget(
          _table(up: false, onSort: (i, up) => calls.add((i, up))),
        );
        await t.tap(find.text('Place'));
        expect(calls, [(1, true), (0, false), (0, true)]);
        await t.pumpWidget(_table(sort: null));
        expect(_sortPaint, findsNothing);
      },
    );

    testWidgets(
      'the chosen row lies on an accent capsule, its words white, the rest half white, no separator next to it',
      (t) async {
        await _wide(t);
        final picked = <(String, bool)>[];
        await t.pumpWidget(
          _table(chosen: 1, onPick: (p, on) => picked.add((p, on))),
        );
        expect(_tpaint(t, 'Lisbon'), _fill(const Color(0xFF0088FF), 20, 814));
        expect(
          _tpaint(t, 'Kyoto'),
          isNot(_rule(52, const Color(0xFFE8E8E8), left: 28, right: 806)),
        );
        expect(
          _tpaint(t, 'Lisbon'),
          isNot(_rule(52, const Color(0xFFE8E8E8), left: 28, right: 806)),
        );
        expect(
          _tpaint(t, 'Hobart'),
          _rule(52, const Color(0xFFE8E8E8), left: 28, right: 806),
        );
        expect(_ink(t, 'Lisbon'), 0xFFFFFFFF);
        expect(_ink(t, 'Portugal'), 0x99EBEBF5);
        await t.tap(find.text('Hobart'));
        await t.tap(find.text('Lisbon'));
        expect(picked, [('Hobart', true), ('Lisbon', false)]);
      },
    );

    testWidgets(
      'narrow: the first column alone, as a plain list, without titles; the chosen row grey',
      (t) async {
        await t.pumpWidget(_table(width: 440, chosen: 2));
        final o = _origin(t);
        expect(find.text('Place'), findsNothing);
        expect(find.text('Japan'), findsNothing);
        expect(
          t.getTopLeft(find.text('Kyoto')).dx - o.dx,
          moreOrLessEquals(20, epsilon: .01),
        );
        expect(_trow(t, 'Kyoto').top - o.dy, moreOrLessEquals(0, epsilon: .01));
        expect(_trow(t, 'Kyoto').height, moreOrLessEquals(52, epsilon: .3));
        expect(
          _tpaint(t, 'Kyoto'),
          _rule(
            _trow(t, 'Kyoto').height,
            const Color(0xFFE8E8E8),
            left: 20,
            right: 420,
          ),
        );
        expect(_tpaint(t, 'Hobart'), _fill(const Color(0xFFD1D1D6), 0, 440));
        expect(_ink(t, 'Hobart'), 0xFF000000);
      },
    );

    testWidgets(
      'rows grow with the text as Apple\'s; the titles take Apple\'s subheadline',
      (t) async {
        await _wide(t);
        for (final (body, row, title) in [
          (28.0, 55.5, 25.0),
          (40.0, 69.9, 36.0),
          (53.0, 85.5, 49.0),
        ]) {
          await t.pumpWidget(_table(text: body / 17));
          expect(
            _trow(t, 'Kyoto').height,
            moreOrLessEquals(row, epsilon: .3),
            reason: '$body',
          );
          final p = t.renderObject<RenderParagraph>(find.text('Place'));
          expect(
            p.textScaler.scale(p.text.style!.fontSize!),
            moreOrLessEquals(title, epsilon: .01),
            reason: '$body',
          );
        }
      },
    );

    testWidgets(
      'where it can\'t be used its titles turn a faint grey and nothing takes a tap; the rows look as they do',
      (t) async {
        await _wide(t);
        var taps = 0;
        await t.pumpWidget(
          _table(
            enabled: false,
            chosen: 0,
            onSort: (_, _) => taps++,
            onPick: (_, _) => taps++,
          ),
        );
        expect(_ink(t, 'Place'), 0x263C3C43);
        expect(_ink(t, 'Lisbon'), 0xFF000000);
        expect(_tpaint(t, 'Kyoto'), _fill(const Color(0xFF0088FF), 20, 814));
        await t.tap(find.text('Country'));
        await t.tap(find.text('Lisbon'));
        expect(taps, 0);
      },
    );

    testWidgets('dark and with more contrast: Apple\'s separators and accent', (
      t,
    ) async {
      await _wide(t);
      await t.pumpWidget(_table(chosen: 0, brightness: Brightness.dark));
      expect(
        _tpaint(t, 'Hobart'),
        _rule(52, const Color(0xFF2A2A2C), left: 28, right: 806),
      );
      expect(_tpaint(t, 'Kyoto'), _fill(const Color(0xFF0091FF), 20, 814));
      await t.pumpWidget(_table(chosen: 0, contrast: true));
      await t.pump(
        const Duration(seconds: 1),
      ); // the tones change over a moment
      expect(_tpaint(t, 'Kyoto'), _fill(const Color(0xFF1E6EF4), 20, 814));
      expect(_ink(t, 'Place'), 0xFF1E6EF4);
    });

    testWidgets(
      'right to left: the first column on the right, the chevron before its title',
      (t) async {
        await _wide(t);
        await t.pumpWidget(_table(way: TextDirection.rtl));
        final o = _origin(t);
        expect(
          o.dx + 834 - t.getTopRight(find.text('Place')).dx,
          moreOrLessEquals(24, epsilon: .01),
        );
        expect(
          o.dx + 834 - t.getTopRight(find.text('Kyoto')).dx,
          moreOrLessEquals(28, epsilon: .01),
        );
        expect(
          t.getTopRight(_sortPaint).dx,
          lessThan(t.getTopLeft(find.text('Place')).dx),
        );
      },
    );

    testWidgets(
      'a screen reader hears the titles as headings with their order, a row as one, chosen or not',
      (t) async {
        await _wide(t);
        final h = t.ensureSemantics();
        await t.pumpWidget(_table(chosen: 1, up: false));
        expect(
          t.getSemantics(find.text('Place')),
          isSemantics(
            isHeader: true,
            isButton: true,
            value: 'sorted descending',
            hasTapAction: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Country')),
          isSemantics(isHeader: true, isButton: true),
        );
        expect(
          t.getSemantics(find.text('Lisbon')),
          isSemantics(
            label: 'Lisbon\nPortugal\n3\n€540',
            isSelected: true,
            hasTapAction: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Kyoto')),
          isSemantics(isSelected: false),
        );
        h.dispose();
      },
    );

    testWidgets(
      'a title held goes to a fifth of its ink at once, and back on Apple\'s spring of 0.44 s',
      (t) async {
        await _wide(t);
        await t.pumpWidget(_table());
        double ink() => t
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.text('Country'),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value;
        expect(ink(), 1);
        final finger = await t.startGesture(t.getCenter(find.text('Country')));
        await t.pump();
        expect(ink(), moreOrLessEquals(.216, epsilon: .001));
        await finger.up();
        // Frame by frame from when it starts back (ui_core's button may hold its pressed state a moment after a quick tap).
        final seen = <double>[];
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(microseconds: 16667));
          if (ink() > .2161 || seen.isNotEmpty) seen.add(ink());
        }
        const w = 2 * math.pi / .44;
        for (final (i, v) in seen.indexed.take(30)) {
          final s = (i + 1) / 60;
          expect(
            v,
            moreOrLessEquals(
              .216 + .784 * (1 - (1 + w * s) * math.exp(-w * s)),
              epsilon: .03,
            ),
            reason: 'frame $i',
          );
        }
        await t.pumpAndSettle();
        expect(ink(), moreOrLessEquals(1, epsilon: .002));
      },
    );

    testWidgets('without animations a title let go is whole at once', (
      t,
    ) async {
      await _wide(t);
      await t.pumpWidget(
        RawMotionScope(mode: RawMotionMode.off, child: _table()),
      );
      double ink() => t
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text('Country'),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      final finger = await t.startGesture(t.getCenter(find.text('Country')));
      await t.pump();
      expect(ink(), moreOrLessEquals(.216, epsilon: .001));
      await finger.up();
      final seen = <double>{};
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        seen.add(double.parse(ink().toStringAsFixed(3)));
      }
      expect(seen.difference({.216, 1.0}), isEmpty);
      expect(ink(), 1);
    });

    testWidgets(
      'the keyboard reaches the titles, then the rows; Enter sorts, Space chooses',
      (t) async {
        await _wide(t);
        final calls = <Object>[];
        await t.pumpWidget(
          _table(
            onSort: (i, up) => calls.add((i, up)),
            onPick: (p, on) => calls.add((p, on)),
          ),
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        for (var i = 0; i < 4; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pump();
        expect(calls, [(0, false), ('Kyoto', true)]);
      },
    );
  });

  group('badges', () {
    Rect pill(WidgetTester t) => t.getRect(
      find.descendant(
        of: find.byType(GlassBadge),
        matching: find.byType(DecoratedBox),
      ),
    );
    Color pillColor(WidgetTester t) =>
        ((t
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(GlassBadge),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as ShapeDecoration)
            .color!);

    Widget onButton({int? count = 3, String? label}) => Padding(
      padding: const EdgeInsets.all(60),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: GlassBadge(
          count: count,
          label: label,
          child: const SizedBox.square(key: Key('button'), dimension: 44),
        ),
      ),
    );

    testWidgets(
      "a toolbar button's: a red capsule 18.33 high, ending 2.6 past the button, its middle 6.5 under the top; mirrored right to left",
      (t) async {
        await t.pumpWidget(_on(onButton()));
        final button = t.getRect(find.byKey(const Key('button'))), p = pill(t);
        expect(p.height, moreOrLessEquals(18.33, epsilon: .01));
        final digit = t.getRect(find.text('3')).width;
        expect(
          p.width,
          moreOrLessEquals(math.max(18.33, digit + 10), epsilon: .01),
          reason: 'one digit: as wide as high, unless wider',
        );
        expect(p.right, moreOrLessEquals(button.right + 2.6, epsilon: .01));
        expect(p.center.dy, moreOrLessEquals(button.top + 6.5, epsilon: .01));
        expect(pillColor(t), const Color(0xFFFF383C));
        await t.pumpWidget(_on(onButton(), way: TextDirection.rtl));
        final mirrored = t.getRect(find.byKey(const Key('button')));
        expect(
          pill(t).left,
          moreOrLessEquals(mirrored.left - 2.6, epsilon: .01),
        );
      },
    );

    testWidgets(
      'its red is a little lighter in the dark and deeper with more contrast; it keeps its size at any text size',
      (t) async {
        await t.pumpWidget(_on(onButton(), brightness: Brightness.dark));
        await t.pumpAndSettle();
        expect(pillColor(t), const Color(0xFFFF4245));
        await t.pumpWidget(_on(onButton(), contrast: true));
        await t.pumpAndSettle();
        expect(pillColor(t), const Color(0xFFE9152D));
        await t.pumpWidget(_on(onButton(), text: 33 / 17));
        expect(pill(t).height, moreOrLessEquals(18.33, epsilon: .01));
      },
    );

    testWidgets(
      'a word or a longer count: the words 5 in from each end; none at all for 0, as Apple shows none',
      (t) async {
        await t.pumpWidget(_on(onButton(label: 'New')));
        final words = t.getRect(find.text('New'));
        expect(pill(t).width, moreOrLessEquals(words.width + 10, epsilon: .01));
        await t.pumpWidget(_on(onButton(count: 0)));
        expect(
          find.descendant(
            of: find.byType(GlassBadge),
            matching: find.byType(DecoratedBox),
          ),
          findsNothing,
        );
        expect(find.byKey(const Key('button')), findsOneWidget);
      },
    );

    testWidgets(
      "a tab's: starting 2.66 before its icon box's end, 7.17 over it; growing with the text up to accessibility size 2",
      (t) async {
        Widget tab() => const Padding(
          padding: EdgeInsets.all(60),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: GlassBadge(
              count: 3,
              place: GlassBadgePlace.icon,
              child: SizedBox.square(key: Key('icon'), dimension: 24),
            ),
          ),
        );
        await t.pumpWidget(_on(tab()));
        final icon = t.getRect(find.byKey(const Key('icon')));
        expect(pill(t).left, moreOrLessEquals(icon.right - 2.66, epsilon: .01));
        expect(pill(t).top, moreOrLessEquals(icon.top - 7.17, epsilon: .01));
        expect(pill(t).height, moreOrLessEquals(18.33, epsilon: .01));
        await t.pumpWidget(_on(tab(), text: 33 / 17));
        expect(pill(t).height, moreOrLessEquals(23.33, epsilon: .01));
        expect(
          pill(t).top,
          moreOrLessEquals(icon.top - 7.17, epsilon: .01),
          reason: 'it grows down and toward the end',
        );
        await t.pumpWidget(_on(tab(), text: 53 / 17));
        expect(pill(t).height, moreOrLessEquals(23.33, epsilon: .01));
        await t.pumpWidget(_on(tab(), way: TextDirection.rtl));
        expect(
          pill(t).right,
          moreOrLessEquals(
            t.getRect(find.byKey(const Key('icon'))).left + 2.66,
            epsilon: .01,
          ),
        );
      },
    );

    testWidgets(
      "in a tab bar a tab's badge still grows with the page's text, which the bar's own words do not",
      (t) async {
        Widget bar(double text) => _on(
          const SizedBox(
            width: 400,
            height: 62,
            child: GlassTabBar(
              index: 0,
              onChanged: _none,
              tabs: [
                GlassTab(
                  label: 'Today',
                  icon: GlassBadge(
                    count: 3,
                    place: GlassBadgePlace.icon,
                    child: SizedBox.square(dimension: 24),
                  ),
                ),
                GlassTab(label: 'Saved', icon: SizedBox.square(dimension: 24)),
              ],
            ),
          ),
          text: text,
        );
        // The bar draws its tabs twice (under its lens and through it); either badge will do.
        Rect first() => t.getRect(
          find
              .descendant(
                of: find.byType(GlassBadge),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        await t.pumpWidget(bar(1));
        expect(first().height, moreOrLessEquals(18.33, epsilon: .01));
        await t.pumpWidget(bar(33 / 17));
        expect(first().height, moreOrLessEquals(23.33, epsilon: .01));
      },
    );

    testWidgets(
      'a screen reader hears the count as the value of what it marks',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(_on(onButton(count: 24)));
        expect(find.bySemanticsLabel(RegExp('')).evaluate(), isNotEmpty);
        expect(
          t.getSemantics(find.byType(GlassBadge)),
          matchesSemantics(value: '24'),
        );
        handle.dispose();
      },
    );

    testWidgets(
      "a list row's badge stays on the title's line at accessibility size 2, where a value goes under the title",
      (t) async {
        await t.pumpWidget(
          _on(
            const GlassListSection(
              children: [
                GlassListRow(title: Text('Unread'), badge: Text('5')),
                GlassListRow(title: Text('Name'), additionalInfo: Text('Mira')),
              ],
            ),
            text: 33 / 17,
          ),
        );
        final unread = t.getRect(find.text('Unread')),
            five = t.getRect(find.text('5'));
        expect(five.center.dy, moreOrLessEquals(unread.center.dy, epsilon: .5));
        expect(five.right, greaterThan(400), reason: "at the row's end");
        expect(
          t.getRect(find.text('Mira')).top,
          greaterThan(t.getRect(find.text('Name')).bottom),
          reason: 'the value goes under',
        );
      },
    );
  });

  group('empty state', () {
    testWidgets("Apple's search words, and its own words for other languages", (
      t,
    ) async {
      await t.pumpWidget(
        _on(
          SizedBox(height: 480, child: GlassEmptyState.search(text: 'Kyoto')),
        ),
      );
      expect(find.text('No Results for “Kyoto”'), findsOneWidget);
      expect(
        find.text('Check the spelling or try a new search.'),
        findsOneWidget,
      );
      await t.pumpWidget(
        _on(SizedBox(height: 480, child: GlassEmptyState.search())),
      );
      expect(find.text('No Results'), findsOneWidget);
      await t.pumpWidget(
        _on(
          SizedBox(
            height: 480,
            child: GlassEmptyState.search(
              text: 'Kyoto',
              words: GlassEmptyStateWords(
                noResultsFor: (text) => 'Nichts zu $text',
                checkSpelling: 'Andere Worte?',
              ),
            ),
          ),
        ),
      );
      expect(find.text('Nichts zu Kyoto'), findsOneWidget);
      expect(find.text('Andere Worte?'), findsOneWidget);
    });

    testWidgets(
      'the picture, the title, the description and the action one under another in the middle, the title bold and the rest grey',
      (t) async {
        await t.pumpWidget(
          _on(
            SizedBox(
              height: 480,
              child: GlassEmptyState(
                icon: const SizedBox.square(key: Key('icon'), dimension: 10),
                title: const Text('No Trips'),
                description: const Text('Trips you plan will show here.'),
                actions: [
                  GlassEmptyStateAction(label: 'Plan a Trip', onPressed: () {}),
                ],
              ),
            ),
          ),
        );
        final room = t.getRect(find.byType(GlassEmptyState));
        final icon = t.getRect(find.byKey(const Key('icon'))),
            title = t.getRect(find.text('No Trips'));
        final words = t.getRect(find.text('Trips you plan will show here.')),
            action = t.getRect(find.text('Plan a Trip'));
        expect(icon.bottom, lessThan(title.top));
        expect(title.bottom, lessThanOrEqualTo(words.top + .01));
        expect(words.bottom, lessThan(action.top));
        for (final (what, r) in [
          ('icon', icon),
          ('title', title),
          ('words', words),
          ('action', action),
        ]) {
          expect(
            r.center.dx,
            moreOrLessEquals(room.center.dx, epsilon: .5),
            reason: what,
          );
        }
        expect(
          (icon.top + action.bottom) / 2,
          moreOrLessEquals(room.center.dy, epsilon: 8),
          reason: 'in the middle of the room',
        );
        final style = t
            .widget<RichText>(
              find.descendant(
                of: find.text('No Trips'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!;
        expect(style.fontWeight, FontWeight.w700);
        expect(style.fontSize, 20);
        final grey = t
            .widget<RichText>(
              find.descendant(
                of: find.text('Trips you plan will show here.'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!;
        expect(grey.color, const Color(0x993C3C43));
      },
    );

    testWidgets(
      "at 200 % the title grows as Apple's title 3 does, the description and the action with the text, all whole and in the middle",
      (t) async {
        await t.pumpWidget(
          _on(
            SizedBox(
              height: 480,
              child: GlassEmptyState(
                icon: const SizedBox.square(key: Key('icon'), dimension: 10),
                title: const Text('No Trips'),
                description: const Text('Trips you plan will show here.'),
                actions: [
                  GlassEmptyStateAction(label: 'Plan a Trip', onPressed: () {}),
                ],
              ),
            ),
            text: 2,
          ),
        );
        double size(String words) {
          final p = t.renderObject<RenderParagraph>(find.text(words));
          return p.textScaler.scale(p.text.style!.fontSize!);
        }

        // Title 3 at a body of 34 points.
        expect(size('No Trips'), moreOrLessEquals(35.875, epsilon: .01));
        expect(size('Plan a Trip'), 30);
        final room = t.getRect(find.byType(GlassEmptyState));
        for (final words in [
          'No Trips',
          'Trips you plan will show here.',
          'Plan a Trip',
        ]) {
          expect(
            t.getRect(find.text(words)).center.dx,
            moreOrLessEquals(room.center.dx, epsilon: .5),
            reason: words,
          );
        }
        expectWordsWhole(t, find.byType(GlassEmptyState));
      },
    );

    testWidgets(
      "a long description keeps two words or more on its last line, as iOS's line breaking does",
      (t) async {
        for (final words in [
          'Trips you plan go here.',
          'Trips you plan for the summer will show here.',
        ]) {
          await t.pumpWidget(
            _on(
              SizedBox(
                height: 480,
                child: GlassEmptyState(
                  title: const Text('No Trips'),
                  description: Text(words),
                ),
              ),
            ),
          );
          final paragraph = t.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(words),
              matching: find.byType(RichText),
            ),
          );
          double top(String word) {
            final at = words.lastIndexOf(word);
            return paragraph
                .getBoxesForSelection(
                  TextSelection(baseOffset: at, extentOffset: at + word.length),
                )
                .first
                .top;
          }

          final last = words.split(' ');
          expect(top(last[last.length - 2]), top(last.last), reason: words);
        }
      },
    );

    testWidgets(
      "an action: a tap runs it, fainter while held, Enter runs it from the keyboard; off, it is grey and can't be used",
      (t) async {
        var runs = 0;
        await t.pumpWidget(
          _on(
            SizedBox(
              height: 480,
              child: GlassEmptyState(
                title: const Text('No Trips'),
                actions: [
                  GlassEmptyStateAction(
                    label: 'Plan a Trip',
                    onPressed: () => runs++,
                  ),
                ],
              ),
            ),
          ),
        );
        await t.tap(find.text('Plan a Trip'));
        expect(runs, 1);
        final held = await t.startGesture(
          t.getCenter(find.text('Plan a Trip')),
        );
        await t.pump(const Duration(milliseconds: 50));
        expect(
          t
              .widget<Strength>(
                find.ancestor(
                  of: find.text('Plan a Trip'),
                  matching: find.byType(Strength),
                ),
              )
              .strength,
          .3,
        );
        await held.up();
        await t.pump();
        expect(runs, 2);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        expect(runs, 3);
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          _on(
            const SizedBox(
              height: 480,
              child: GlassEmptyState(
                title: Text('No Trips'),
                actions: [
                  GlassEmptyStateAction(label: 'Plan a Trip', onPressed: null),
                ],
              ),
            ),
          ),
        );
        await t.pump();
        await t.tap(find.text('Plan a Trip'), warnIfMissed: false);
        expect(runs, 3);
        expect(
          t.getSemantics(find.text('Plan a Trip')),
          matchesSemantics(
            label: 'Plan a Trip',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      },
    );
  });
}
