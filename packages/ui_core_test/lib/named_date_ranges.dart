/// Tests for the named ranges of a design system's date range picker, such as "Last 7 days" and "This month".
///
/// ```dart
/// testNamedDateRanges(
///   app: (child, direction) => PlannerApp(
///     home: child,
///     builder: (context, app) =>
///         Directionality(textDirection: direction, child: app!),
///   ),
///   calendar: (tested) => PlannerRangeCalendar(
///     firstDate: tested.firstDate,
///     lastDate: tested.lastDate,
///     currentDate: tested.currentDate,
///     value: tested.value,
///     onChanged: tested.onChanged,
///     namedRanges: tested.namedRanges,
///   ),
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// What the tested date range picker gets.
typedef NamedDateRangesCase = ({
  DateTime firstDate,
  DateTime lastDate,
  DateTime currentDate,
  RawDateRange? value,
  ValueChanged<RawDateRange> onChanged,
  List<RawNamedDateRange> namedRanges,
  int months,
});

/// Tests the named ranges of a date range picker in wide windows and on phones, with the keyboard and with larger text,
/// and partly also from right to left.
///
/// [app] puts a page in the design system's app. Give a [calendar], a [field] that opens one, or both. A tap on the
/// field or on [opener] opens it, and the button with the label [confirm] accepts the range.
///
/// [shown] returns how the design system writes a name, such as in capitals. Set [oneBand] to false if the days of a
/// range aren't one band, or if the background isn't plain. [offMiddle] is how far the days can be from the middle of a
/// phone's page. Set [besideTitle] to false if the names beside the days begin elsewhere than on the line of the month's
/// title, as in a list with an edge of its own.
void testNamedDateRanges({
  required Widget Function(Widget child, TextDirection direction) app,
  Widget Function(NamedDateRangesCase tested)? calendar,
  Widget Function(NamedDateRangesCase tested)? field,
  Finder? opener,
  String? confirm,
  String Function(String name)? shown,
  bool oneBand = true,
  double offMiddle = 0,
  bool besideTitle = true,
}) {
  assert(calendar != null || field != null, 'Nothing to test.');
  final opens = calendar == null;
  String text(String name) => shown?.call(name) ?? name;
  // Lettered in capitals or not, a sign in one text with it or none.
  Finder named(String name) => find
      .textContaining(
        RegExp('^\\W*${RegExp.escape(text(name))}\\W*\$', caseSensitive: false),
      )
      .last;
  final phones = const TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  Future<List<RawDateRange>> pump(
    WidgetTester tester,
    Widget Function(NamedDateRangesCase tested) picker,
    Size window, {
    RawDateRange? value,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
    int months = 1,
  }) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final told = <RawDateRange>[];
    var chosen = value;
    await tester.pumpWidget(
      RepaintBoundary(
        key: _page,
        child: app(
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatefulBuilder(
                builder: (context, setState) => KeyedSubtree(
                  key: _picker,
                  child: picker((
                    firstDate: DateTime(2025),
                    lastDate: _today,
                    currentDate: _today,
                    value: chosen,
                    onChanged: (range) {
                      told.add(range);
                      setState(() => chosen = range);
                    },
                    namedRanges: _named,
                    months: months,
                  )),
                ),
              ),
            ),
          ),
          direction,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return told;
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(opener ?? find.byKey(_picker));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  // The calendar, on its page or opened from its field.
  Future<List<RawDateRange>> show(
    WidgetTester tester,
    Size window, {
    RawDateRange? value,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    final told = await pump(
      tester,
      calendar ?? field!,
      window,
      value: value,
      textScale: textScale,
      direction: direction,
    );
    if (opens) await open(tester);
    return told;
  }

  // Takes what is chosen where that needs a press of its own.
  Future<void> take(WidgetTester tester) async {
    if (!opens || confirm == null) return;
    await tester.tap(find.text(confirm).last);
    await tester.pumpAndSettle();
  }

  // Where the names stand, and the 15th of the first month.
  ({List<Rect> names, Rect day}) places(WidgetTester tester) => (
    names: [for (final range in _named) tester.getRect(named(range.label))],
    day: tester.getRect(find.text('15').first),
  );

  // Where the first line of a text stands.
  double lineOf(WidgetTester tester, Finder text) {
    final RenderParagraph words = tester.renderObject(
      find.descendant(of: text, matching: find.byType(RichText)).first,
    );
    return tester.getTopLeft(text).dy +
        words.getDryBaseline(words.constraints, TextBaseline.alphabetic)!;
  }

  // How many controls a screen reader hears as [name], by a label or a tooltip.
  int heardAs(String name) => find.semantics
      .byPredicate((node) {
        if (node.isMergedIntoParent) return false;
        final data = node.getSemanticsData();
        return '${data.label} ${data.tooltip}'.toLowerCase().contains(name);
      })
      .evaluate()
      .length;

  // The row runs out to an edge of something round it, which is told.
  ({double left, double right}) expectRunsOut(WidgetTester tester) {
    final RenderBox row = tester.renderObject(find.byType(RawNamedDateRanges));
    Rect placeOf(RenderObject box, Rect rect) =>
        MatrixUtils.transformRect(box.getTransformTo(null), rect);
    final own = placeOf(row, Offset.zero & row.size);
    var seen = Rect.largest;
    var inRow = true;
    final lefts = <double>[], rights = <double>[];
    RenderObject inner = tester.renderObject(named('Last month'));
    for (var box = inner.parent; box != null; inner = box, box = box.parent) {
      // A button cuts what it shows; the row begins with its own scroll view.
      if (box is RenderAbstractViewport) inRow = false;
      if (inRow) continue;
      if (box.describeApproximatePaintClip(inner) case final cut?) {
        seen = seen.intersect(placeOf(box, cut));
      }
      if (box is! RenderBox) continue;
      final place = placeOf(box, Offset.zero & box.size);
      if (place.left < own.left) lefts.add(place.left);
      if (place.right > own.right) rights.add(place.right);
    }
    // A frame's lines there stay whole: at most a character's cell wide.
    double inside(double cut, double edge) =>
        edge < own.center.dx ? cut - edge : edge - cut;
    for (final (cut, edges) in [(seen.left, lefts), (seen.right, rights)]) {
      expect(
        [for (final edge in edges) inside(cut, edge)],
        contains(inInclusiveRange(-0.5, 10)),
        reason: 'the row at $own is cut at $cut, at no edge: $edges',
      );
    }
    return (left: seen.left, right: seen.right);
  }

  // Whether a press on [name] meets the row: a name may let it through to the
  // button it stands on.
  bool isInSight(WidgetTester tester, String name) {
    final row = tester.renderObject(find.byType(RawNamedDateRanges));
    for (final entry
        in tester.hitTestOnBinding(tester.getCenter(named(name))).path) {
      RenderObject? at = switch (entry.target) {
        final RenderObject target => target,
        _ => null,
      };
      while (at != null && at != row) {
        at = at.parent;
      }
      if (at != null) return true;
    }
    return false;
  }

  bool isChosen(WidgetTester tester, String name) {
    final flags = tester
        .getSemantics(named(name))
        .getSemanticsData()
        .flagsCollection;
    return flags.isSelected == Tristate.isTrue ||
        flags.isChecked == CheckedState.isTrue ||
        flags.isToggled == Tristate.isTrue;
  }

  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;
    final reads = rtl ? 'right to left' : 'left to right';

    testWidgets('named ranges stand beside the days, $reads', (tester) async {
      final semantics = tester.ensureSemantics();
      final told = await show(
        tester,
        const Size(1200, 900),
        value: _lastWeek,
        direction: direction,
      );
      final (:names, :day) = places(tester);
      for (final (i, name) in names.indexed) {
        if (i > 0) expect(name.top, greaterThanOrEqualTo(names[i - 1].bottom));
        expect(
          rtl ? name.left - day.right : day.left - name.right,
          greaterThan(-1),
        );
      }
      if (besideTitle) {
        final month = RegExp(r'(oct|nov)[a-z]*\.? 2026', caseSensitive: false);
        final line = lineOf(tester, named('Today'));
        expect(
          [
            for (final found in find.textContaining(month).evaluate())
              (lineOf(tester, find.byWidget(found.widget)) - line).abs(),
          ],
          contains(lessThanOrEqualTo(1)),
          reason: "the first name is not on the line of a month's",
        );
      }
      expect(isChosen(tester, 'Last 7 days'), isTrue);
      expect(isChosen(tester, 'Last month'), isFalse);
      await tester.tap(named('Last month'));
      await tester.pumpAndSettle();
      if (!opens || confirm != null) {
        expect(isChosen(tester, 'Last 7 days'), isFalse);
        expect(isChosen(tester, 'Last month'), isTrue);
      }
      await take(tester);
      expect(told, [_october]);
      semantics.dispose();
    });

    testWidgets(
      'named ranges stand in a row over the days on a phone, $reads',
      (tester) async {
        final told = await show(
          tester,
          const Size(360, 740),
          value: _october,
          direction: direction,
        );
        final (:names, :day) = places(tester);
        for (final name in names) {
          // A chosen chip may stand pressed in, a little lower.
          expect(
            name.center.dy,
            moreOrLessEquals(names[0].center.dy, epsilon: 2),
          );
          expect(name.bottom, lessThan(day.top));
        }
        expect(isInSight(tester, 'Last month'), isTrue);
        expectRunsOut(tester);
        await tester.drag(named('Last month'), Offset(rtl ? -900 : 900, 0));
        await tester.pumpAndSettle();
        expect(told, isEmpty);
        await tester.tap(named('Yesterday'));
        await tester.pumpAndSettle();
        await take(tester);
        expect(told, [_yesterday]);
      },
      variant: phones,
    );
  }

  testWidgets('named ranges answer the keyboard', (tester) async {
    final told = await show(tester, const Size(1200, 900), value: _lastWeek);
    Rect focused() => FocusManager.instance.primaryFocus!.rect;
    for (var tabs = 0; tabs < 9; tabs++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      if (focused().contains(tester.getCenter(named('Last 7 days'))) &&
          focused().height < 80) {
        break;
      }
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(focused().contains(tester.getCenter(named('Last 30 days'))), isTrue);
    expect(told, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await take(tester);
    expect(told, [RawDateRange(DateTime(2026, 10, 20), _today)]);
  });

  if (!opens) {
    testWidgets('the days are as wide as a phone or in its middle', (
      tester,
    ) async {
      for (final width in const [360.0, 402.0, 440.0]) {
        await show(tester, Size(width, 840), value: _lastWeek);
        final days = [
          for (var day = 15; day <= 21; day++)
            tester.getCenter(find.text('$day').first).dx,
        ];
        expect(
          days.reduce(math.min),
          moreOrLessEquals(
            width - days.reduce(math.max),
            epsilon: 2 + 2 * offMiddle,
          ),
          reason: 'the days leave room on one side of a page of $width',
        );
      }
    }, variant: phones);
  }

  if (calendar != null) {
    testWidgets('three months stand level, with one pair of arrows', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        calendar,
        const Size(1600, 900),
        value: _lastWeek,
        // A test's font is wide: no name in two lines.
        textScale: 0.5,
        months: 3,
      );
      // September, October and November 2026 have it in their third week.
      final days = [
        for (final day in find.text('15').evaluate())
          tester.getCenter(find.byElementPredicate((e) => e == day)).dy,
      ];
      expect(
        days,
        everyElement(moreOrLessEquals(days.first, epsilon: 0.5)),
        reason: 'the weeks of the months do not stand level',
      );
      for (final arrow in const ['previous month', 'next month']) {
        expect(
          heardAs(arrow),
          1,
          reason:
              'months side by side share one pair of arrows, and one that '
              'leads nowhere stays',
        );
      }
      semantics.dispose();
    });
  }

  if (oneBand) {
    testWidgets('the band of a range has no seam between its days', (
      tester,
    ) async {
      final seams = <String>[];
      for (final density in const [2.0, 2.6, 3.0]) {
        for (final width in const [360.0, 375.0, 390.0, 412.0]) {
          await show(tester, Size(width, 840), value: _lastWeek);
          final page = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(_page),
          );
          final pixels = (await tester.runAsync(() async {
            final image = await page.toImage(pixelRatio: density);
            final bytes = await image.toByteData();
            final across = image.width;
            image.dispose();
            return (bytes: bytes!, across: across);
          }))!;
          Offset placeOf(int day) => tester.getCenter(find.text('$day').first);
          // Over and under the figures, which are wide in a test's font.
          for (final (name, place) in [
            // Where one day ends and the next begins, away from the ends of
            // the range, which cast a shadow.
            for (final day in const [13, 15, 16])
              ('after the $day.', (placeOf(day) + placeOf(day + 1)) / 2),
            // The middle of a day.
            for (final day in const [13, 16, 17])
              ('over the $day.', placeOf(day)),
          ]) {
            final x = (place.dx * density).round();
            for (final above in const [
              -20,
              -18,
              -16,
              -14,
              -12,
              12,
              14,
              16,
              18,
              20,
            ]) {
              final y = ((place.dy + above) * density).round();
              // How far a pixel is from the mean of the two beside it.
              double off(int x, int channel) {
                int at(int x) => pixels.bytes.getUint8(
                  (y * pixels.across + x) * 4 + channel,
                );
                return (at(x) - (at(x - 1) + at(x + 1)) / 2).abs();
              }

              for (var channel = 0; channel < 3; channel++) {
                for (var i = x - 4; i <= x + 4; i++) {
                  if (off(i, channel) > 2) {
                    seams.add(
                      '$name on a phone $width wide at $density, $above from '
                      'the middle: off by ${off(i, channel)}',
                    );
                  }
                }
              }
            }
          }
        }
      }
      expect(seams, isEmpty);
    });
  }

  testWidgets('named ranges fit a small phone', (tester) async {
    for (final textScale in const [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        await show(
          tester,
          const Size(320, 568),
          value: _lastWeek,
          textScale: textScale,
          direction: direction,
        );
        expect(
          tester.getSize(find.byKey(_picker)).width,
          lessThanOrEqualTo(288),
        );
      }
    }
  }, variant: phones);

  if (field == null) return;
  for (final (window, platform) in const [
    (Size(1200, 900), TargetPlatform.macOS),
    (Size(880, 640), TargetPlatform.macOS),
    (Size(402, 874), TargetPlatform.iOS),
    (Size(360, 740), TargetPlatform.android),
    (Size(320, 568), TargetPlatform.iOS),
    (Size(740, 360), TargetPlatform.android),
  ]) {
    testWidgets('named ranges in what a field opens, '
        '${window.width.toInt()} x ${window.height.toInt()}', (tester) async {
      final told = await pump(tester, field, window, value: _lastWeek);
      await open(tester);
      final row = find.descendant(
        of: find.byType(RawNamedDateRanges),
        matching: find.byType(Scrollable),
      );
      if (row.evaluate().isNotEmpty) {
        final edges = expectRunsOut(tester);
        // A panel under the field ends where the field does, once a month has
        // room there. A sheet or a dialog is a route of its own.
        final route = ModalRoute.of(
          tester.element(find.byType(RawNamedDateRanges)),
        );
        if (window.width == 402 && route!.isFirst) {
          final field = tester.getRect(find.byKey(_picker));
          expect(edges.left, greaterThanOrEqualTo(field.left - 0.5));
          expect(edges.right, lessThanOrEqualTo(field.right + 0.5));
        }
      }
      // Where two months and the names don't fit, one month gives way.
      if (window.width == 880) {
        expect(
          tester.getRect(named('Yesterday')).top,
          greaterThanOrEqualTo(tester.getRect(named('Today')).bottom),
          reason: 'in a window this wide they stand beside the days',
        );
      }
      final semantics = tester.ensureSemantics();
      expect(
        heardAs('previous month'),
        lessThanOrEqualTo(1),
        reason: 'months side by side share one pair of arrows',
      );
      semantics.dispose();
      await tester.ensureVisible(named('Last month'));
      await tester.pumpAndSettle();
      await tester.tap(named('Last month'));
      await tester.pumpAndSettle();
      // A sheet may have such a button where a panel has none.
      if (confirm != null && find.text(confirm).evaluate().isNotEmpty) {
        expect(told, isEmpty);
        await tester.tap(find.text(confirm).last);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      expect(told, [_october]);
    }, variant: TargetPlatformVariant.only(platform));
  }
}

const _picker = ValueKey('the tested date range picker');
const _page = ValueKey('the page round it');

// A Wednesday.
final _today = DateTime(2026, 11, 18);
final _lastWeek = RawDateRange(DateTime(2026, 11, 12), _today);
final _october = RawDateRange(DateTime(2026, 10), DateTime(2026, 10, 31));
final _yesterday = RawDateRange(DateTime(2026, 11, 17), DateTime(2026, 11, 17));

final _named = [
  const RawNamedDateRange.today('Today'),
  const RawNamedDateRange.yesterday('Yesterday'),
  RawNamedDateRange.lastDays(7, 'Last 7 days'),
  RawNamedDateRange.lastDays(30, 'Last 30 days'),
  const RawNamedDateRange.thisMonth('This month'),
  const RawNamedDateRange.lastMonth('Last month'),
];
