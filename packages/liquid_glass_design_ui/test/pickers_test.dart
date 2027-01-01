import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawMotionMode, RawMotionScope, RawValueHandle;

// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;

import 'roboto.dart';
import 'scene.dart';
import 'solid.dart';

const _page = Color(0xFFF2F2F7);

// A colour to choose, by its code.
Finder _byCode(String code) =>
    find.byWidgetPredicate((w) => w is RawButton && w.semanticValue == code);

// The number of a colour's code, '#FF4015'.
int _argb(String code) => int.parse(code.substring(1), radix: 16);

Widget _on(
  Widget child, {
  double text = 1,
  TextDirection way = TextDirection.ltr,
  Brightness brightness = Brightness.light,
  bool still = false,
  String? font,
}) => stage(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: DefaultTextStyle.merge(
        style: TextStyle(fontFamily: font),
        child: child,
      ),
    ),
  ),
  color: brightness == Brightness.dark ? const Color(0xFF000000) : _page,
  brightness: brightness,
  text: text,
  way: way,
);

final _march14 = DateTime(2027, 3, 14, 15, 30);

Widget _calendar({
  ValueChanged<DateTime>? changed,
  bool off = false,
  DateTime? value,
}) => SizedBox(
  width: 408,
  child: GlassCalendar(
    value: value ?? _march14,
    firstDate: DateTime(1900),
    lastDate: DateTime(2100, 12, 31),
    currentDate: DateTime(2000),
    onChanged: off ? null : (changed ?? (_) {}),
  ),
);

Offset _from(WidgetTester t, Finder f) =>
    t.getCenter(f) - t.getTopLeft(find.byType(GlassCalendar));

RenderParagraph _words(WidgetTester t, String s) =>
    t.renderObject<RenderParagraph>(find.text(s).first);

// Fails if a word on any wheel reaches past its wheel's sides. Rows are laid flat here (the wheel's turn is drawn, not laid out), so each is
// grown about the wheel's middle as the middle row is drawn: on the other rows the turn only makes words smaller.
void _noneClipped(WidgetTester t, {double grow = 1.17}) {
  var seen = 0;
  for (final e in find.byType(ListWheelScrollView).evaluate()) {
    final box = e.renderObject! as RenderBox,
        view = MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        );
    final words = <RenderParagraph>[];
    void visit(RenderObject r) {
      if (r is RenderParagraph) words.add(r);
      r.visitChildren(visit);
    }

    box.visitChildren(visit);
    for (final p in words) {
      final r = MatrixUtils.transformRect(
        p.getTransformTo(null),
        Offset.zero & p.size,
      );
      if (r.bottom < view.top || r.top > view.bottom) continue;
      final c = view.center.dx,
          left = c + (r.left - c) * grow,
          right = c + (r.right - c) * grow,
          name = p.text.toPlainText();
      expect(
        left,
        greaterThanOrEqualTo(view.left - .01),
        reason: '"$name" past the start of its wheel',
      );
      expect(
        right,
        lessThanOrEqualTo(view.right + .01),
        reason: '"$name" past the end of its wheel',
      );
      seen++;
    }
  }
  expect(seen, greaterThan(0));
}

void main() {
  setUpAll(loadRoboto);

  group('calendar', () {
    testWidgets(
      'lays out as Apple\'s: 408 by 360 for March 2027, the title, the arrows, the weekdays and the days where iOS draws them',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(_on(_calendar()));
        await t.pumpAndSettle();
        final size = t.getSize(find.byType(GlassCalendar));
        expect(size.width, 408);
        expect(size.height, moreOrLessEquals(360, epsilon: .5));
        // The arrows' middles 343.5 and 389.17 from the start (Apple's chevrons 354.33-364.67 and 400-410.33 on a calendar from 16).
        final buttons = find.byType(RawButton);
        expect(
          _from(t, buttons.at(1)).dx,
          moreOrLessEquals(343.5, epsilon: .3),
        );
        expect(
          _from(t, buttons.at(2)).dx,
          moreOrLessEquals(389.17, epsilon: .3),
        );
        // Five weeks 55.65 apart, the first one's middle 106.7 down; seven days a row, 55.67 apart from 12.67 in.
        Finder cell(String n) => find
            .ancestor(of: find.text(n), matching: find.byType(DecoratedBox))
            .first;
        // The cells stand 0.8 higher than Apple's, so that our numbers' ink stands where theirs does.
        expect(
          _from(t, cell('1')).dy,
          moreOrLessEquals(106.7 - .8, epsilon: .3),
        );
        expect(
          _from(t, cell('28')).dy,
          moreOrLessEquals(106.7 - .8 + 4 * 55.65, epsilon: .3),
        );
        expect(
          _from(t, find.text('14')).dx,
          moreOrLessEquals(12.67 + 55.67 / 2, epsilon: .3),
        );
        expect(
          _from(t, cell('14')).dy,
          moreOrLessEquals(106.7 - .8 + 2 * 55.65, epsilon: .3),
        );
        expect(
          _from(t, find.text('31')).dx,
          moreOrLessEquals(12.67 + 3.5 * 55.67, epsilon: .3),
        );
        // Weekdays in capitals, semibold 13 in the secondary label colour; numbers 20, the chosen one semibold.
        final sun = _words(t, 'SUN');
        expect(sun.text.style!.fontSize, 13);
        expect(sun.text.style!.fontWeight, FontWeight.w600);
        expect(sun.text.style!.color, const Color(0x993C3C43));
        expect(_words(t, '15').text.style!.fontSize, 20);
        expect(_words(t, '14').text.style!.fontWeight, FontWeight.w600);
        expect(_words(t, 'March 2027').text.style!.fontSize, 17);
      },
    );

    testWidgets(
      'the chosen day sits in a disc of the ink 44 across, its number in the paper colour',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(_on(_calendar()));
        await t.pumpAndSettle();
        final disc = t.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text('14'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final shape = disc.decoration as ShapeDecoration;
        expect(shape.color, const Color(0xFF000000));
        expect(shape.shape, const CircleBorder());
        expect(
          t.getSize(
            find
                .ancestor(
                  of: find.text('14'),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          ),
          const Size.square(44),
        );
        expect(_words(t, '14').text.style!.color, const Color(0xFFFFFFFF));
      },
    );

    testWidgets('dark: the disc white, its number black', (t) async {
      await ready(t);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_on(_calendar(), brightness: Brightness.dark));
      await t.pumpAndSettle();
      final disc = t.widget<DecoratedBox>(
        find
            .ancestor(of: find.text('14'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(
        (disc.decoration as ShapeDecoration).color,
        const Color(0xFFFFFFFF),
      );
      expect(_words(t, '14').text.style!.color, const Color(0xFF000000));
      expect(_words(t, 'SUN').text.style!.color, const Color(0x99EBEBF5));
    });

    testWidgets(
      'today: its number in the accent on a faint disc of it, regular; chosen, white on the accent in light and dark',
      (t) async {
        Widget at(DateTime value) => SizedBox(
          width: 408,
          child: GlassCalendar(
            value: value,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            currentDate: DateTime(2027, 3, 13),
            onChanged: (_) {},
          ),
        );
        Color? face(String n) =>
            (t
                        .widget<DecoratedBox>(
                          find
                              .ancestor(
                                of: find.text(n),
                                matching: find.byType(DecoratedBox),
                              )
                              .first,
                        )
                        .decoration
                    as ShapeDecoration)
                .color;
        await ready(t);
        for (final (brightness, accent, ink, paper) in [
          (
            Brightness.light,
            const Color(0xFF0088FF),
            const Color(0xFF000000),
            const Color(0xFFFFFFFF),
          ),
          (
            Brightness.dark,
            const Color(0xFF0091FF),
            const Color(0xFFFFFFFF),
            const Color(0xFF000000),
          ),
        ]) {
          // Another day chosen: it on a disc of the ink, today in the accent on the faint disc, at the other days' weight.
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(_on(at(_march14), brightness: brightness));
          await t.pumpAndSettle();
          expect(face('14'), ink);
          expect(_words(t, '14').text.style!.color, paper);
          expect(_words(t, '14').text.style!.fontWeight, FontWeight.w600);
          expect(
            face('13'),
            Color.alphaBlend(
              accent.withValues(alpha: .15),
              const Color(0x26FFFFFF),
            ),
          );
          expect(_words(t, '13').text.style!.color, accent);
          expect(_words(t, '13').text.style!.fontWeight, FontWeight.w400);
          expect(face('12'), isNull);
          // Today chosen: white on the accent, in the dark too.
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            _on(at(DateTime(2027, 3, 13)), brightness: brightness),
          );
          await t.pumpAndSettle();
          expect(face('13'), accent);
          expect(_words(t, '13').text.style!.color, const Color(0xFFFFFFFF));
          expect(_words(t, '13').text.style!.fontWeight, FontWeight.w600);
        }
      },
    );

    testWidgets('a tap on a day chooses it as the finger lifts', (t) async {
      await ready(t);
      await t.pumpWidget(const SizedBox());
      final chosen = <DateTime>[];
      await t.pumpWidget(_on(_calendar(changed: chosen.add)));
      await t.pumpAndSettle();
      final g = await t.startGesture(t.getCenter(find.text('18')));
      await t.pump();
      expect(chosen, isEmpty);
      await g.up();
      await t.pump();
      expect(chosen.single, DateTime(2027, 3, 18));
    });

    testWidgets(
      'the next month pages in from the end over 0.3 s on Apple\'s curve, the title changing at once; also with Reduce Motion',
      (t) async {
        for (final mode in RawMotionMode.values) {
          final still = mode != RawMotionMode.full;
          await ready(t);
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            RawMotionScope(mode: mode, child: _on(_calendar())),
          );
          await t.pumpAndSettle();
          final x = _from(t, find.text('31')).dx;
          await t.tap(find.byType(RawButton).at(2));
          await t.pump();
          expect(find.text('April 2027'), findsOneWidget);
          if (mode == RawMotionMode.off) {
            // Where nothing may move, April is there at once.
            expect(find.text('31'), findsNothing);
            expect(
              _from(t, find.text('30')).dx,
              moreOrLessEquals(12.67 + 5.5 * 55.67, epsilon: .3),
            );
            continue;
          }
          await t.pump(const Duration(milliseconds: 150));
          // Half way in time, half way on the curve: March has gone 195.5 of its 391 points to the start.
          expect(
            _from(t, find.text('31')).dx,
            moreOrLessEquals(
              x - 391 * const Cubic(.364, 0, .636, 1).transform(.5),
              epsilon: 1,
            ),
            reason: 'still $still',
          );
          await t.pump(const Duration(milliseconds: 160));
          await t.pump();
          expect(find.text('31'), findsNothing, reason: 'still $still');
          expect(
            _from(t, find.text('30')).dx,
            moreOrLessEquals(12.67 + 5.5 * 55.67, epsilon: .3),
          );
        }
      },
    );

    testWidgets(
      'right to left: the arrows mirrored, the next month coming in from the left',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(_on(_calendar(), way: TextDirection.rtl));
        await t.pumpAndSettle();
        final buttons = find.byType(RawButton);
        expect(
          _from(t, buttons.at(2)).dx,
          moreOrLessEquals(408 - 389.17, epsilon: .3),
        );
        expect(
          _from(t, find.text('14')).dx,
          moreOrLessEquals(408 - 12.67 - 55.67 / 2, epsilon: .3),
        );
        final x = _from(t, find.text('31')).dx;
        await t.tap(buttons.at(2));
        await t.pump();
        await t.pump(const Duration(milliseconds: 150));
        expect(
          _from(t, find.text('31')).dx,
          moreOrLessEquals(x + 195.5, epsilon: 1),
        );
      },
    );

    testWidgets(
      'the title turns the days into wheels of months and years in a 0.245 s cross-fade, keeping the calendar\'s size',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        final handle = t.ensureSemantics();
        await t.pumpWidget(_on(_calendar()));
        await t.pumpAndSettle();
        final size = t.getSize(find.byType(GlassCalendar)),
            title = t.getCenter(find.text('March 2027'));
        expect(
          t.getSemantics(find.text('March 2027')),
          isSemantics(
            label: 'March 2027',
            isButton: true,
            hasExpandedState: true,
            isExpanded: false,
            hasTapAction: true,
            isEnabled: true,
            hasEnabledState: true,
            isFocusable: true,
          ),
        );
        await t.tap(find.text('March 2027'));
        await t.pump();
        // The title takes the accent at once.
        expect(
          _words(t, 'March 2027').text.style!.color,
          isNot(const Color(0xFF000000)),
        );
        await t.pump(const Duration(milliseconds: 122));
        final fades = t
            .widgetList<FadeTransition>(find.byType(FadeTransition))
            .map((f) => f.opacity.value)
            .toList();
        expect(
          fades.any((v) => (v - .5).abs() < .03),
          isTrue,
          reason: '$fades',
        );
        await t.pumpAndSettle();
        expect(find.text('2027'), findsWidgets);
        expect(t.getSize(find.byType(GlassCalendar)), size);
        expect(t.getCenter(find.text('March 2027')), title);
        expect(
          t.getSemantics(find.text('March 2027')),
          isSemantics(
            label: 'March 2027',
            isButton: true,
            hasExpandedState: true,
            isExpanded: true,
            hasTapAction: true,
            isEnabled: true,
            hasEnabledState: true,
            isFocusable: true,
          ),
        );
        // The days and arrows take no touch while the wheels show.
        expect(find.text('18').hitTestable(), findsNothing);
        handle.dispose();
      },
    );

    testWidgets(
      'with Reduce Motion the days and the wheels still cross-fade; where nothing may move they change at once',
      (t) async {
        for (final mode in [RawMotionMode.reduced, RawMotionMode.off]) {
          await ready(t);
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            RawMotionScope(mode: mode, child: _on(_calendar())),
          );
          await t.pumpAndSettle();
          await t.tap(find.text('March 2027'));
          await t.pump();
          await t.pump(const Duration(milliseconds: 122));
          final fades = t
              .widgetList<FadeTransition>(find.byType(FadeTransition))
              .map((f) => f.opacity.value)
              .toList();
          if (mode == RawMotionMode.off) {
            expect(
              fades.every((v) => v == 0 || v == 1),
              isTrue,
              reason: '$fades',
            );
            expect(find.text('2027'), findsWidgets);
            expect(find.text('18').hitTestable(), findsNothing);
          } else {
            expect(
              fades.any((v) => (v - .5).abs() < .03),
              isTrue,
              reason: '$fades',
            );
          }
          await t.pumpAndSettle();
          await t.tap(find.text('March 2027'));
          await t.pump();
          if (mode == RawMotionMode.off) {
            expect(
              find.text('18').hitTestable(),
              findsOneWidget,
              reason: 'the days back at once',
            );
          }
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets('a turn of the year wheel shows that year\'s month', (t) async {
      await ready(t);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_on(_calendar()));
      await t.pumpAndSettle();
      await t.tap(find.text('March 2027'));
      await t.pumpAndSettle();
      // The title, the months, the years.
      for (var i = 0; i < 3; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
      }
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
      await t.pumpAndSettle();
      expect(find.text('March 2028'), findsOneWidget);
      await t.tap(find.text('March 2028'));
      await t.pumpAndSettle();
      expect(find.text('29'), findsOneWidget);
    });

    testWidgets(
      'keyboard: Tab reaches the title, the arrows and the days; arrows move between days, Enter chooses',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        final chosen = <DateTime>[];
        await t.pumpWidget(_on(_calendar(changed: chosen.add)));
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        await t.pumpAndSettle();
        expect(find.text('April 2027'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        await t.pumpAndSettle();
        expect(chosen, hasLength(1));
      },
    );

    testWidgets(
      "a day that can't be chosen is faint, before the first, after the last or of the app's own",
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _on(
            SizedBox(
              width: 408,
              child: GlassCalendar(
                value: _march14,
                firstDate: DateTime(2027, 3, 3),
                lastDate: DateTime(2027, 3, 29),
                currentDate: DateTime(2000),
                selectableDayPredicate: (day) => day.day != 18,
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        for (final (day, color) in const [
          ('2', Color(0x4D000000)),
          ('3', Color(0xFF000000)),
          ('17', Color(0xFF000000)),
          ('18', Color(0x4D000000)),
          ('29', Color(0xFF000000)),
          ('30', Color(0x4D000000)),
        ]) {
          expect(_words(t, day).text.style!.color, color, reason: 'day $day');
        }
      },
    );

    testWidgets(
      'month and year wheels right to left: the years go left, the months still read from their left (Apple)',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _on(_calendar(), way: TextDirection.rtl, font: roboto),
        );
        await t.pumpAndSettle();
        await t.tap(find.text('March 2027'));
        await t.pumpAndSettle();
        final x0 = t.getTopLeft(find.byType(GlassCalendar)).dx;
        expect(
          t.getCenter(find.text('2026')).dx - x0,
          moreOrLessEquals(132.3, epsilon: .6),
        );
        expect(
          t.getTopLeft(find.text('February')).dx - x0,
          moreOrLessEquals(171.3, epsilon: 2.5),
        );
        expect(
          t.getTopLeft(find.text('April')).dx,
          moreOrLessEquals(t.getTopLeft(find.text('February')).dx, epsilon: .6),
        );
        expect(
          t.getCenter(find.text('2026')).dx,
          lessThan(t.getTopLeft(find.text('February')).dx),
        );
      },
    );

    testWidgets(
      'disabled: all in the label colour at 30 %, no day or arrow takes a tap',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(_on(_calendar(off: true)));
        await t.pumpAndSettle();
        expect(_words(t, '15').text.style!.color, const Color(0x4D000000));
        expect(_words(t, 'SUN').text.style!.color, const Color(0x4D000000));
        expect(
          _words(t, 'March 2027').text.style!.color,
          const Color(0x4D000000),
        );
        await t.tap(find.byType(RawButton).at(2));
        await t.pumpAndSettle();
        expect(find.text('March 2027'), findsOneWidget);
        await t.tap(find.text('20'), warnIfMissed: false);
        await t.pumpAndSettle();
        final disc = (String day) =>
            (t
                        .widget<DecoratedBox>(
                          find
                              .ancestor(
                                of: find.text(day),
                                matching: find.byType(DecoratedBox),
                              )
                              .first,
                        )
                        .decoration
                    as ShapeDecoration)
                .color;
        expect(
          disc('14'),
          const Color(0x4D000000),
          reason: 'the chosen day stays',
        );
        expect(disc('20'), isNull);
      },
    );

    testWidgets(
      'weekday names never touch nor break, at every text size and width: 4 apart at least, all at one size',
      (t) async {
        for (final width in [408.0, 360.0, 320.0]) {
          for (final text in [1.0, 23 / 17, 28 / 17, 33 / 17, 53 / 17]) {
            await ready(t);
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(
              _on(
                SizedBox(
                  width: width,
                  child: GlassCalendar(
                    value: _march14,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100, 12, 31),
                    onChanged: (_) {},
                  ),
                ),
                text: text,
              ),
            );
            await t.pumpAndSettle();
            final names = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
            final p = [for (final n in names) _words(t, n)];
            final edges = [
              for (final (i, n) in names.indexed)
                (
                  t.getCenter(find.text(n)).dx -
                      p[i].getMaxIntrinsicWidth(double.infinity) / 2,
                  t.getCenter(find.text(n)).dx +
                      p[i].getMaxIntrinsicWidth(double.infinity) / 2,
                ),
            ];
            for (var i = 0; i < 6; i++) {
              expect(
                edges[i + 1].$1 - edges[i].$2,
                greaterThanOrEqualTo(4 - 1e-3),
                reason:
                    '${names[i]}-${names[i + 1]} at width $width, text $text',
              );
            }
            for (final r in p) {
              expect(r.didExceedMaxLines, isFalse);
              expect(r.text.style!.fontSize, p.first.text.style!.fontSize);
            }
          }
        }
      },
    );

    testWidgets(
      'words grow with the text size up to accessibility 1, as Apple\'s; the chosen day then a rounded square',
      (t) async {
        for (final (text, number, square) in [
          (23 / 17, 26.0, false),
          (28 / 17, 31.0, true),
          (53 / 17, 31.0, true),
        ]) {
          await ready(t);
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(_on(_calendar(), text: text));
          await t.pumpAndSettle();
          final n = _words(t, '15');
          expect(
            n.textScaler.scale(n.text.style!.fontSize!),
            moreOrLessEquals(number, epsilon: .01),
            reason: '$text',
          );
          final disc = t.widget<DecoratedBox>(
            find
                .ancestor(
                  of: find.text('14'),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          expect(
            (disc.decoration as ShapeDecoration).shape
                is RoundedSuperellipseBorder,
            square,
            reason: '$text',
          );
        }
      },
    );
  });

  group('wheels', () {
    Widget time({
      ValueChanged<DateTime>? changed,
      bool off = false,
      bool? h24,
    }) => GlassDateWheel(
      mode: GlassDatePickerMode.time,
      value: _march14,
      alwaysUse24HourFormat: h24,
      onChanged: off ? null : (changed ?? (_) {}),
    );

    testWidgets(
      'no word is cut by its wheel: words, date, time, date and time, the calendar\'s months; left to right and right to left; up to 200 %',
      (t) async {
        for (final way in TextDirection.values) {
          for (final text in [1.0, 23 / 17, 2.0]) {
            await ready(t);
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(
              _on(
                SizedBox(
                  width: 408,
                  child: GlassPicker(
                    items: const [
                      'Chefchaouen',
                      'Hobart',
                      'Kyoto',
                      'Lisbon',
                      'Lofoten',
                    ],
                    value: 2,
                    onChanged: (_) {},
                  ),
                ),
                text: text,
                way: way,
              ),
            );
            await t.pumpAndSettle();
            _noneClipped(t);
            for (final value in [
              _march14,
              DateTime(2027, 9, 29, 22, 45),
              DateTime(2027, 12, 31, 10, 5),
            ]) {
              for (final mode in GlassDatePickerMode.values) {
                await ready(t);
                await t.pumpWidget(const SizedBox());
                await t.pumpWidget(
                  _on(
                    GlassDateWheel(
                      mode: mode,
                      value: value,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100, 12, 31),
                      onChanged: (_) {},
                    ),
                    text: text,
                    way: way,
                  ),
                );
                await t.pumpAndSettle();
                _noneClipped(t);
              }
              await t.pumpWidget(const SizedBox());
              await t.pumpWidget(
                _on(
                  _calendar(value: value),
                  text: text,
                  way: way,
                ),
              );
              await t.pumpAndSettle();
              await t.tap(find.byType(RawButton).first);
              await t.pumpAndSettle();
              _noneClipped(t);
            }
          }
        }
      },
    );

    testWidgets(
      'time: hours, minutes and AM or PM, 320 by 216, words 20.06 whatever the text size',
      (t) async {
        for (final text in [1.0, 2.0]) {
          await ready(t);
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(_on(time(), text: text));
          await t.pumpAndSettle();
          expect(t.getSize(find.byType(GlassDateWheel)), const Size(320, 216));
          final p = _words(t, 'PM');
          expect(
            p.textScaler.scale(p.text.style!.fontSize!),
            moreOrLessEquals(20.06, epsilon: .01),
          );
          expect(find.text('3'), findsWidgets);
          expect(find.text('30'), findsWidgets);
        }
      },
    );

    testWidgets('24 hours: no AM or PM', (t) async {
      await ready(t);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_on(time(h24: true)));
      await t.pumpAndSettle();
      expect(find.text('PM'), findsNothing);
      expect(find.text('15'), findsWidgets);
    });

    testWidgets('a slow drag of three rows turns the hour three on', (t) async {
      await ready(t);
      await t.pumpWidget(const SizedBox());
      final values = <DateTime>[];
      await t.pumpWidget(_on(time(changed: values.add), font: roboto));
      await t.pumpAndSettle();
      final hours =
          t.getTopLeft(find.byType(GlassDateWheel)) + const Offset(84.5, 108);
      await t.timedDragFrom(
        hours,
        const Offset(0, -(18 + 3 * 29.06)),
        const Duration(seconds: 2),
      );
      await t.pumpAndSettle();
      expect(values.last, DateTime(2027, 3, 14, 18, 30));
    });

    testWidgets('keyboard: each wheel a tab stop, Down the next row', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(const SizedBox());
      final values = <DateTime>[];
      await t.pumpWidget(_on(time(changed: values.add)));
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      // The ring round the minutes' middle row only.
      final rings = t
          .widgetList<Ring>(find.byType(Ring))
          .map((r) => r.shown)
          .toList();
      expect(rings.where((s) => s), hasLength(1));
      expect(rings.indexOf(true), 1);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
      await t.pumpAndSettle();
      expect(values.last, DateTime(2027, 3, 14, 15, 31));
    });

    testWidgets(
      'disabled: words in the label colour at 40 % (36 % in the dark), no key or drag turns it',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(_on(time(off: true), brightness: Brightness.dark));
        await t.pumpAndSettle();
        expect(_words(t, 'PM').text.style!.color, const Color(0x5CFFFFFF));
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(_on(time(off: true)));
        await t.pumpAndSettle();
        expect(_words(t, 'PM').text.style!.color, const Color(0x66000000));
        await t.timedDragFrom(
          t.getTopLeft(find.byType(GlassDateWheel)) + const Offset(84.5, 108),
          const Offset(0, -80),
          const Duration(seconds: 1),
        );
        await t.pumpAndSettle();
      },
    );

    testWidgets(
      'a picker of words: a screen reader hears the chosen one and steps to the next',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        final handle = t.ensureSemantics();
        final values = <int>[];
        await t.pumpWidget(
          _on(
            SizedBox(
              width: 408,
              child: GlassPicker(
                items: const [
                  'Coast',
                  'Forest',
                  'Glacier',
                  'Harbour',
                  'Meadow',
                ],
                value: 3,
                onChanged: values.add,
                semanticLabel: 'Place',
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final node = find.semantics.byValue('Harbour');
        expect(node, findsOne);
        t.semantics.increase(node);
        await t.pumpAndSettle();
        expect(values.last, 4);
        handle.dispose();
      },
    );

    testWidgets(
      "a picker of words that can't be used looks the same, as Apple's, and takes no drag, key or screen reader's step",
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          _on(
            const SizedBox(
              width: 408,
              child: GlassPicker(
                items: ['Coast', 'Forest', 'Glacier', 'Harbour', 'Meadow'],
                value: 3,
                onChanged: null,
                semanticLabel: 'Place',
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(_words(t, 'Harbour').text.style!.color, const Color(0xFF000000));
        final data = find.semantics
            .byValue('Harbour')
            .evaluate()
            .first
            .getSemanticsData();
        expect(data.hasAction(SemanticsAction.increase), isFalse);
        expect(data.hasAction(SemanticsAction.decrease), isFalse);
        await t.timedDragFrom(
          t.getCenter(find.byType(GlassPicker)),
          const Offset(0, -80),
          const Duration(seconds: 1),
        );
        await t.pumpAndSettle();
        expect(find.semantics.byValue('Harbour'), findsOne);
        handle.dispose();
      },
    );

    testWidgets(
      'the rows far from the middle fade as Apple\'s: whole to 55 points, none at 100',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _on(GlassDateWheel(value: _march14, onChanged: (_) {})),
        );
        await t.pumpAndSettle();
        final mask = t.widget<ShaderMask>(
          find.descendant(
            of: find.byType(GlassDateWheel),
            matching: find.byType(ShaderMask),
          ),
        );
        expect(mask.blendMode, BlendMode.dstIn);
      },
    );

    testWidgets(
      'date: months, days and years; right to left each wheel where iOS puts it',
      (t) async {
        await ready(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _on(
            GlassDateWheel(
              value: _march14,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
              onChanged: (_) {},
            ),
            font: roboto,
          ),
        );
        await t.pumpAndSettle();
        final o = t.getTopLeft(find.byType(GlassDateWheel));
        expect(
          t.getTopLeft(find.text('March').first).dx - o.dx,
          moreOrLessEquals(33.8, epsilon: 2.5),
        );
        await t.pumpWidget(
          _on(
            GlassDateWheel(
              value: _march14,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
              onChanged: (_) {},
            ),
            way: TextDirection.rtl,
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('2027'), findsWidgets);
      },
    );
  });

  group('compact date picker', () {
    Widget picker({
      GlassDatePickerMode mode = GlassDatePickerMode.date,
      ValueChanged<DateTime>? changed,
      bool off = false,
      double top = 100,
    }) => Overlay.wrap(
      child: Padding(
        padding: EdgeInsets.only(top: top, left: 16, right: 16),
        child: Align(
          alignment: AlignmentDirectional.topEnd,
          child: GlassDatePicker(
            mode: mode,
            value: _march14,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            currentDate: DateTime(2000),
            onChanged: off ? null : (changed ?? (_) {}),
            semanticLabel: 'Check-in',
          ),
        ),
      ),
    );
    final calendar = find.ancestor(
      of: find.byType(GlassCalendar),
      matching: find.byType(Glass),
    );
    final wheels = find.ancestor(
      of: find.byType(GlassDateWheel),
      matching: find.byType(Glass),
    );
    Finder capsule(String words) => find
        .ancestor(of: find.text(words), matching: find.byType(DecoratedBox))
        .first;
    const time = '3:30\u202FPM';
    double side(WidgetTester t) => t.getRect(find.byType(Overlay).first).right;

    testWidgets(
      'a tap anywhere on its calendar stays in it, between its days too',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(picker()));
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        expectSolid(t, calendar);
      },
    );

    testWidgets(
      'writes the medium day and the time with a narrow space, on capsules 34.33 high or 36 with a time',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(picker()));
        expect(
          t.getSize(capsule('Mar 14, 2027')).height,
          moreOrLessEquals(34.33, epsilon: .01),
        );
        await t.pumpWidget(_on(picker(mode: GlassDatePickerMode.dateAndTime)));
        expect(t.getSize(capsule('Mar 14, 2027')).height, 36);
        expect(t.getSize(capsule(time)).height, 36);
        // Side by side, 4 apart, the time at the end.
        expect(
          t.getRect(capsule(time)).left -
              t.getRect(capsule('Mar 14, 2027')).right,
          moreOrLessEquals(4, epsilon: .01),
        );
        await t.pumpWidget(
          _on(picker(mode: GlassDatePickerMode.dateAndTime), text: 28 / 17),
        );
        expect(find.text('Mar 14, 2027'), findsOneWidget);
        // Where the two don't fit side by side, the time goes under the day.
        await t.pumpWidget(
          _on(
            SizedBox(
              width: 260,
              child: picker(mode: GlassDatePickerMode.dateAndTime),
            ),
            text: 33 / 17,
          ),
        );
        expect(
          t.getRect(capsule(time)).top,
          greaterThan(t.getRect(capsule('Mar 14, 2027')).bottom),
        );
      },
    );

    testWidgets(
      'on a right-to-left page the capsules read as Apple\'s: 3:30 PM, not PM 3:30, and the day in its own order',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(
            picker(mode: GlassDatePickerMode.dateAndTime),
            way: TextDirection.rtl,
          ),
        );
        double x(String words, int i) => t
            .renderObject<RenderParagraph>(find.text(words))
            .getOffsetForCaret(TextPosition(offset: i), Rect.zero)
            .dx;
        expect(
          t.renderObject<RenderParagraph>(find.text(time)).textDirection,
          TextDirection.ltr,
        );
        // The digits stand before the day period, left to right, and the month before the year.
        expect(x(time, 0), lessThan(x(time, 5)));
        expect(x('Mar 14, 2027', 0), lessThan(x('Mar 14, 2027', 5)));
        // The page still runs right to left: the time capsule stands at the start of the day's (its left).
        expect(
          t.getRect(capsule(time)).right,
          lessThan(t.getRect(capsule('Mar 14, 2027')).left),
        );
        // The calendar's month and the colour picker's values read the same way.
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        expect(
          t
              .renderObject<RenderParagraph>(find.text('March 2027'))
              .textDirection,
          TextDirection.ltr,
        );
      },
    );

    testWidgets(
      'opens the calendar 8.25 under the capsule, 20 from the side, and keeps it open as a day is chosen',
      (t) async {
        await ready(t);
        DateTime? got;
        // High enough for the calendar to fit under it.
        await t.pumpWidget(_on(picker(top: 60, changed: (d) => got = d)));
        final box = t.getRect(find.byType(GlassDatePicker)),
            cap = t.getRect(capsule('Mar 14, 2027'));
        expect(
          t.widget<Text>(find.text('Mar 14, 2027')).style!.color,
          const Color(0xFF000000),
        );
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        final r = t.getRect(calendar);
        // Its end would be 3.75 past the picker's, 16 from the side: it is held 20 from it.
        expect(box.right + 3.75, greaterThan(side(t) - 20));
        expect(r.right, moreOrLessEquals(side(t) - 20, epsilon: .01));
        expect(r.top, moreOrLessEquals(cap.bottom + 8.25, epsilon: .01));
        expect(r.width, moreOrLessEquals(319.7, epsilon: .01));
        // The capsule's words take the accent while its glass is there.
        expect(
          t.widget<Text>(find.text('Mar 14, 2027')).style!.color,
          isNot(const Color(0xFF000000)),
        );
        await t.tap(find.text('18'));
        await t.pumpAndSettle();
        expect(got, DateTime(2027, 3, 18, 15, 30));
        expect(calendar, findsOneWidget);
        // A tap beside it closes it.
        await t.tapAt(const Offset(10, 470));
        await t.pumpAndSettle();
        expect(calendar, findsNothing);
        expect(
          t.widget<Text>(find.text('Mar 14, 2027')).style!.color,
          const Color(0xFF000000),
        );
      },
    );

    testWidgets(
      'the time glass: wheels in 231.7 by 204.3, 20 from the side; a turn keeps the day',
      (t) async {
        await ready(t);
        DateTime? got;
        await t.pumpWidget(
          _on(picker(mode: GlassDatePickerMode.time, changed: (d) => got = d)),
        );
        final box = t.getRect(find.byType(GlassDatePicker));
        await t.tap(find.text(time));
        await t.pumpAndSettle();
        final r = t.getRect(wheels);
        expect(r.size, const Size(231.7, 204.3));
        expect(box.right + .75, greaterThan(side(t) - 20));
        expect(r.right, moreOrLessEquals(side(t) - 20, epsilon: .01));
        await t.drag(
          find.byType(ListWheelScrollView).first,
          const Offset(0, -40),
        );
        await t.pumpAndSettle();
        expect(got, isNotNull);
        expect(
          (got!.year, got!.month, got!.day, got!.minute),
          (2027, 3, 14, 30),
        );
        expect(got!.hour, isNot(15));
        expect(wheels, findsOneWidget);
      },
    );

    testWidgets(
      'over the capsule where there is more room over it, its foot 8.25 above the capsule',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(picker(top: 400)));
        final cap = t.getRect(capsule('Mar 14, 2027'));
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        expect(
          t.getRect(calendar).bottom,
          moreOrLessEquals(cap.top - 8.25, epsilon: .01),
        );
      },
    );

    testWidgets(
      'right to left the glass is mirrored, 20 from the side at least',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(picker(), way: TextDirection.rtl));
        final box = t.getRect(find.byType(GlassDatePicker));
        expect(box.left, 16);
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        // Its start would be 3.75 before the picker's, 12.25 from the side.
        expect(t.getRect(calendar).left, moreOrLessEquals(20, epsilon: .01));
        // Far to the right, it is held 20 from the side.
        await t.pumpWidget(
          _on(
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 300),
              child: picker(),
            ),
            way: TextDirection.rtl,
          ),
        );
        await t.pumpAndSettle();
        if (calendar.evaluate().isEmpty) {
          await t.tap(find.text('Mar 14, 2027'));
          await t.pumpAndSettle();
        }
        expect(
          t.getRect(calendar).right,
          moreOrLessEquals(440 - 20, epsilon: .01),
        );
      },
    );

    testWidgets(
      'in a list\'s row its glass keeps 8.25 off the capsule, its end 3.75 past the capsule\'s for a day, .75 for a time',
      (t) async {
        // Apple's in a Form.
        await ready(t);
        Widget inRow(GlassDatePickerMode mode, double top) => Overlay.wrap(
          child: Padding(
            padding: EdgeInsets.only(top: top),
            child: Align(
              alignment: Alignment.topCenter,
              child: GlassListSection(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: GlassDatePicker(
                      mode: mode,
                      value: _march14,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100, 12, 31),
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await t.pumpWidget(_on(inRow(GlassDatePickerMode.time, 300)));
        var cap = t.getRect(capsule(time));
        await t.tap(find.text(time));
        await t.pumpAndSettle();
        expect(
          t.getRect(wheels).right,
          moreOrLessEquals(cap.right + .75, epsilon: .01),
        );
        expect(
          t.getRect(wheels).bottom,
          moreOrLessEquals(cap.top - 8.25, epsilon: .01),
        );
        await t.pumpWidget(_on(inRow(GlassDatePickerMode.date, 20)));
        await t.pumpAndSettle();
        cap = t.getRect(capsule('Mar 14, 2027'));
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        expect(
          t.getRect(calendar).right,
          moreOrLessEquals(cap.right + 3.75, epsilon: .01),
        );
        expect(
          t.getRect(calendar).top,
          moreOrLessEquals(cap.bottom + 8.25, epsilon: .01),
        );
      },
    );

    testWidgets(
      'a day and a time keep either glass off the capsules, alone and in a row, either way round',
      (t) async {
        // Apple's on a phone 440 wide, alone and in a form, both ways round: the rim 8.5 under the capsules, the end 3.5-3.85 past the
        // picker's for the day and .8-.85 for the time.
        await ready(t);
        Widget at(TextDirection way, {required bool row}) {
          final picker = GlassDatePicker(
            mode: GlassDatePickerMode.dateAndTime,
            value: _march14,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            onChanged: (_) {},
          );
          return _on(
            Overlay.wrap(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(top: 60, end: 40),
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: row
                      ? GlassListSection(
                          margin: EdgeInsets.zero,
                          children: [picker],
                        )
                      : picker,
                ),
              ),
            ),
            way: way,
          );
        }

        for (final way in TextDirection.values) {
          for (final row in [false, true]) {
            final why = '${way.name}, ${row ? 'in a row' : 'alone'}';
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(at(way, row: row));
            final box = t.getRect(find.byType(GlassDatePicker)),
                cap = t.getRect(capsule(time));
            final ltr = way == TextDirection.ltr;
            double end(Rect r) => ltr ? r.right : -r.left;
            final picker = end(box);
            for (final (words, glass, past) in [
              ('Mar 14, 2027', calendar, 3.75),
              (time, wheels, .75),
            ]) {
              await t.tap(find.text(words));
              await t.pumpAndSettle();
              final r = t.getRect(glass);
              expect(
                r.top,
                moreOrLessEquals(cap.bottom + 8.25, epsilon: .01),
                reason: why,
              );
              expect(
                end(r),
                moreOrLessEquals(picker + past, epsilon: .01),
                reason: why,
              );
              await t.tapAt(Offset(ltr ? 10 : side(t) - 10, 470));
              await t.pumpAndSettle();
              expect(glass, findsNothing, reason: why);
            }
          }
        }
      },
    );

    testWidgets(
      'a tap beside it: the glass sets off 47 ms after the lift and is gone by 0.4 s, as Apple\'s',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(picker()));
        await t.tap(find.text('Mar 14, 2027'));
        await t.pumpAndSettle();
        final whole = t.getRect(calendar);
        await t.tapAt(const Offset(10, 470));
        // Frames 16 ms apart, the first of them when it is asked.
        for (var ms = 0; ms < 48; ms += 16) {
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(t.getRect(calendar), whole);
        for (var ms = 48; ms < 96; ms += 16) {
          await t.pump(const Duration(milliseconds: 16));
        }
        // Measured on Apple's: .89 of its width in this picture.
        expect(
          t.getRect(calendar).width,
          moreOrLessEquals(whole.width * .89, epsilon: whole.width * .02),
        );
        await t.pump(const Duration(milliseconds: 300));
        expect(calendar, findsNothing);
      },
    );

    testWidgets(
      'can\'t be used: no fill, the same ink, no glass for a tap, and a screen reader hears it as not enabled',
      (t) async {
        await ready(t);
        final semantics = t.ensureSemantics();
        await t.pumpWidget(_on(picker(off: true)));
        final fill =
            (t.widget<DecoratedBox>(capsule('Mar 14, 2027')).decoration
                    as ShapeDecoration)
                .color;
        expect(fill, const Color(0x00000000));
        expect(
          t.widget<Text>(find.text('Mar 14, 2027')).style!.color,
          const Color(0xFF000000),
        );
        expect(
          t.getSemantics(find.byType(RawButton).first),
          isSemantics(
            label: 'Check-in',
            value: 'Sunday, March 14, 2027',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        await t.tap(find.text('Mar 14, 2027'), warnIfMissed: false);
        await t.pumpAndSettle();
        expect(calendar, findsNothing);
        semantics.dispose();
      },
    );

    testWidgets(
      'the keyboard: Tab reaches the capsule, Enter opens its glass, Escape closes it',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(picker()));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(calendar, findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(calendar, findsNothing);
      },
    );
  });

  group('colour picker', () {
    Future<void> tall(WidgetTester t) => ready(t, size: const Size(440, 900));

    Widget picker({
      Color value = const Color(0xFF339966),
      ValueChanged<Color>? changed,
      bool off = false,
      bool opacity = true,
      GlassColorPickerMode mode = GlassColorPickerMode.grid,
      ValueChanged<GlassColorPickerMode>? moved,
      ValueChanged<List<Color>>? saved,
      VoidCallback? dropper,
    }) => SizedBox(
      width: 424,
      child: GlassColorPicker(
        value: value,
        onChanged: off ? null : (changed ?? (_) {}),
        title: 'Accent',
        onClose: () {},
        onEyedropper: dropper,
        supportsOpacity: opacity,
        mode: mode,
        onModeChanged: moved,
        onSavedChanged: saved,
      ),
    );

    testWidgets(
      'the grid: twelve by ten colours across 393.33 points under the three ways; a tap keeps the opacity',
      (t) async {
        await tall(t);
        Color? got;
        await t.pumpWidget(
          _on(picker(value: const Color(0x80339966), changed: (c) => got = c)),
        );
        expect(find.text('Grid'), findsWidgets);
        expect(find.text('Spectrum'), findsWidgets);
        expect(find.text('Sliders'), findsWidgets);
        final grid = find.byType(GridView);
        expect(t.getSize(grid).width, moreOrLessEquals(393.34, epsilon: .01));
        expect(
          t.getSize(grid).height,
          moreOrLessEquals(393.34 / 12 * 10, epsilon: .01),
        );
        final cell = find.descendant(
          of: grid,
          matching: find.byType(RawButton),
        );
        expect(cell, findsNWidgets(120));
        // Row 5, column 6: Apple's red, FF4015.
        await t.tap(cell.at(4 * 12 + 5 + 12));
        expect(got!.withValues(alpha: 1), const Color(0xFFFF4015));
        expect(got!.r * 255, moreOrLessEquals(255, epsilon: .5));
        expect(got!.a, moreOrLessEquals(.5, epsilon: .01));
        expect(find.text('OPACITY'), findsOneWidget);
        expect(find.text('50%'), findsOneWidget);
      },
    );

    // The colour the keyboard is on.
    String? on() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<RawButton>()
        ?.semanticValue;
    Future<void> press(WidgetTester t, LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pump();
    }

    // Goes on with Tab until it is on a colour of the grid.
    Future<int> tabs(WidgetTester t) async {
      for (var i = 1; i < 12; i++) {
        await press(t, LogicalKeyboardKey.tab);
        if (on()?.startsWith('#') ?? false) return i;
      }
      fail('Tab never comes to the grid');
    }

    for (final way in TextDirection.values) {
      testWidgets(
        'the grid is one stop for Tab, at the colour chosen; the arrows go through it, ${way.name}',
        (t) async {
          await tall(t);
          Color? got;
          await t.pumpWidget(
            _on(
              Directionality(
                textDirection: way,
                child: picker(
                  value: const Color(0x80FF4015),
                  changed: (c) => got = c,
                ),
              ),
            ),
          );
          final cells = [
            for (final button in t.widgetList<RawButton>(
              find.descendant(
                of: find.byType(GridView),
                matching: find.byType(RawButton),
              ),
            ))
              button.semanticValue,
          ];
          await tabs(t);
          final from = cells.indexOf('#FF4015');
          expect(on(), '#FF4015');
          final (ahead, back) = way == TextDirection.ltr
              ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
              : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
          for (final (key, to) in [
            (ahead, from + 1),
            (LogicalKeyboardKey.arrowDown, from + 13),
            (back, from + 12),
            (LogicalKeyboardKey.arrowUp, from),
            (LogicalKeyboardKey.home, from - from % 12),
            // It stays in the grid.
            (back, from - from % 12),
            (LogicalKeyboardKey.end, from - from % 12 + 11),
            (ahead, from - from % 12 + 11),
          ]) {
            await press(t, key);
            expect(on(), cells[to], reason: '${key.keyLabel} to $to');
          }
          for (var i = 0; i < 12; i++) {
            await press(t, LogicalKeyboardKey.arrowDown);
          }
          expect(on(), cells.last);
          expect(got, isNull, reason: 'the arrows choose nothing');
          await press(t, LogicalKeyboardKey.space);
          expect(got!.toARGB32(), 0x80000000 | _argb(cells.last!));
          await press(t, LogicalKeyboardKey.tab);
          expect(cells, isNot(contains(on())), reason: 'the next Tab leaves');
          await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await press(t, LogicalKeyboardKey.tab);
          await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          expect(on(), '#FF4015', reason: 'back at the colour chosen');
        },
      );
    }

    testWidgets(
      'the keyboard comes to the first colour where none of them is chosen, and a screen reader hears each colour',
      (t) async {
        final heard = t.ensureSemantics();
        await tall(t);
        await t.pumpWidget(_on(picker(value: const Color(0xFF123456))));
        await tabs(t);
        await t.pumpAndSettle();
        expect(on(), '#FFFFFF');
        await t.pumpWidget(_on(picker(value: const Color(0xFFFF4015))));
        expect(
          t.getSemantics(_byCode('#FF4015').first),
          isSemantics(
            label: 'Red',
            value: '#FF4015',
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        heard.dispose();
      },
    );

    testWidgets(
      'the sliders: red, green and blue in 0-255 words and fields, the hex code; arrows move a channel a step',
      (t) async {
        await tall(t);
        Color? got;
        GlassColorPickerMode? shown;
        await t.pumpWidget(
          _on(picker(changed: (c) => got = c, moved: (m) => shown = m)),
        );
        await t.tap(find.text('Sliders').hitTestable().first);
        await t.pumpAndSettle();
        expect(shown, GlassColorPickerMode.sliders);
        for (final s in [
          'RED',
          'GREEN',
          'BLUE',
          '51',
          '153',
          '102',
          '339966',
          'sRGB Hex Color #',
        ]) {
          expect(find.text(s), findsOneWidget, reason: s);
        }
        final handles = find.byType(RawValueHandle);
        expect(handles, findsNWidgets(4));
        t.widget<RawValueHandle>(handles.first).onChanged!(52 / 255);
        expect((got!.r * 255).round(), 52);
        expect((got!.g * 255).round(), 153);
      },
    );

    testWidgets(
      'a drag on a channel sets it from the track: the start is 0, the end 255; right to left the other way round',
      (t) async {
        await tall(t);
        for (final way in TextDirection.values) {
          Color? got;
          await t.pumpWidget(
            _on(
              picker(
                changed: (c) => got = c,
                mode: GlassColorPickerMode.sliders,
              ),
              way: way,
            ),
          );
          final row = t.getRect(
            find
                .ancestor(
                  of: find.byType(RawValueHandle).first,
                  matching: find.byType(GestureDetector),
                )
                .first,
          );
          final start = way == TextDirection.ltr ? row.left + 2 : row.right - 2;
          await t.tapAt(Offset(start, row.center.dy));
          expect(got!.r, 0, reason: '$way');
          final end = way == TextDirection.ltr ? row.right - 2 : row.left + 2;
          await t.tapAt(Offset(end, row.center.dy));
          expect(got!.r, 1, reason: '$way');
        }
      },
    );

    testWidgets(
      'the spectrum: a tap picks the hue down its height, white at its start, black at its end',
      (t) async {
        await tall(t);
        Color? got;
        await t.pumpWidget(
          _on(
            picker(
              changed: (c) => got = c,
              mode: GlassColorPickerMode.spectrum,
            ),
          ),
        );
        final area = t.getRect(
          find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                '${w.painter.runtimeType}' == '_SpectrumPainter',
          ),
        );
        await t.tapAt(Offset(area.center.dx, area.top + 1));
        expect(got!.r, moreOrLessEquals(1, epsilon: .02));
        expect(got!.g, lessThan(.1));
        await t.tapAt(Offset(area.left + 1, area.center.dy));
        expect(got!.r + got!.g + got!.b, greaterThan(2.9));
        await t.tapAt(Offset(area.right - 1, area.center.dy));
        expect(got!.r + got!.g + got!.b, lessThan(.1));
      },
    );

    testWidgets(
      'in a page that scrolls, a finger that drags down the grid or the spectrum picks colours, and the page stays where it was',
      (t) async {
        await tall(t);
        for (final mode in [
          GlassColorPickerMode.grid,
          GlassColorPickerMode.spectrum,
        ]) {
          final page = ScrollController();
          addTearDown(page.dispose);
          final got = <Color>[];
          await t.pumpWidget(
            _on(
              ListView(
                controller: page,
                children: [
                  Center(
                    child: picker(changed: got.add, mode: mode),
                  ),
                  const SizedBox(height: 2000),
                ],
              ),
            ),
          );
          await t.pumpAndSettle();
          final area = t.getRect(
            mode == GlassColorPickerMode.grid
                ? find.byType(GridView)
                : find.byWidgetPredicate(
                    (w) =>
                        w is CustomPaint &&
                        '${w.painter.runtimeType}' == '_SpectrumPainter',
                  ),
          );
          final finger = await t.startGesture(
            area.topCenter + Offset(0, area.height / 4),
            kind: PointerDeviceKind.touch,
          );
          await t.pump();
          for (var i = 0; i < 10; i++) {
            await finger.moveBy(Offset(0, area.height / 20));
            await t.pump();
          }
          await finger.up();
          await t.pump();
          expect(page.offset, 0, reason: '$mode');
          expect(got.toSet().length, greaterThan(2), reason: '$mode');
        }
      },
    );

    testWidgets(
      'no opacity when it isn\'t wanted; the plus saves the colour first, a saved one is chosen by a tap',
      (t) async {
        await tall(t);
        Color? got;
        List<Color>? kept;
        await t.pumpWidget(
          _on(
            picker(
              changed: (c) => got = c,
              opacity: false,
              saved: (s) => kept = s,
            ),
          ),
        );
        expect(find.text('OPACITY'), findsNothing);
        expect(find.byType(RawValueHandle), findsNothing);
        await t.tap(find.bySemanticsLabel('Add to saved colours'));
        await t.pump();
        expect(kept!.first, const Color(0xFF339966));
        expect(kept, hasLength(6));
        await t.tap(_byCode('#0161FD'));
        expect(got, const Color(0xFF0161FD));
      },
    );

    testWidgets(
      'can\'t be used: taps change nothing, the sliders leave the keys',
      (t) async {
        await tall(t);
        await t.pumpWidget(
          _on(picker(off: true, mode: GlassColorPickerMode.sliders)),
        );
        expect(
          t.widget<RawValueHandle>(find.byType(RawValueHandle).first).onChanged,
          isNull,
        );
        await t.tap(find.text('Grid').hitTestable().first);
        await t.pumpAndSettle();
        await t.tap(
          find
              .descendant(
                of: find.byType(GridView),
                matching: find.byType(RawButton),
              )
              .first,
          warnIfMissed: false,
        );
      },
    );

    testWidgets(
      'the well: 28 points, the colour in its middle; a tap opens the picker on a sheet, its close button closes it',
      (t) async {
        await tall(t);
        final semantics = t.ensureSemantics();
        var colour = const Color(0xFF339966);
        await t.pumpWidget(
          _on(
            StatefulBuilder(
              builder: (context, set) => Overlay.wrap(
                child: Center(
                  child: GlassColorWell(
                    value: colour,
                    onChanged: (c) => set(() => colour = c),
                    title: 'Accent',
                    semanticLabel: 'Accent',
                  ),
                ),
              ),
            ),
          ),
        );
        final well = find.byType(GlassColorWell);
        expect(t.getSize(well), const Size(28, 28));
        expect(
          t.getSemantics(find.byType(RawButton).first),
          isSemantics(
            label: 'Accent',
            value: 'Green #339966',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        await t.tap(well);
        await t.pumpAndSettle();
        expect(find.byType(GlassColorPicker), findsOneWidget);
        expect(find.text('Accent'), findsOneWidget);
        await t.tap(
          find
              .descendant(
                of: find.byType(GridView),
                matching: find.byType(RawButton),
              )
              .at(12 * 5 + 1),
        );
        await t.pump();
        expect(colour, const Color(0xFF0061FE));
        await t.tap(find.text('Sliders').hitTestable().first);
        await t.pumpAndSettle();
        await t.tap(find.bySemanticsLabel('Close'));
        await t.pumpAndSettle();
        expect(find.byType(GlassColorPicker), findsNothing);
        // It opens where it was left.
        await t.tap(well);
        await t.pumpAndSettle();
        expect(find.text('RED'), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets(
      'the eyedropper button stands at the head\'s end as the close button at its start, and only where it is asked for',
      (t) async {
        await tall(t);
        final semantics = t.ensureSemantics();
        var asked = 0;
        await t.pumpWidget(_on(picker()));
        expect(find.bySemanticsLabel('Eyedropper'), findsNothing);
        for (final way in TextDirection.values) {
          await t.pumpWidget(_on(picker(dropper: () => asked++), way: way));
          final head = t.getRect(find.byType(GlassColorPicker)),
              button = t.getRect(find.bySemanticsLabel('Eyedropper'));
          final close = t.getRect(find.bySemanticsLabel('Close'));
          expect(button.size, close.size);
          expect(
            button.center.dy - head.top,
            moreOrLessEquals(41.5, epsilon: .01),
          );
          expect(
            way == TextDirection.ltr
                ? head.right - button.right
                : button.left - head.left,
            moreOrLessEquals(18.5, epsilon: .01),
          );
          expect(
            button.center.dx - head.center.dx,
            moreOrLessEquals(head.center.dx - close.center.dx, epsilon: .01),
          );
        }
        await t.tap(find.bySemanticsLabel('Eyedropper'));
        expect(asked, 1);
        semantics.dispose();
      },
    );

    // A page red on the left and blue from the middle on, the well over it.
    Widget halves(Color Function() colour, ValueChanged<Color> set) => SizedBox(
      width: 440,
      height: 900,
      child: Overlay.wrap(
        child: Stack(
          children: [
            const Positioned.fill(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: ColoredBox(color: Color(0xFFFF0000))),
                  Expanded(child: ColoredBox(color: Color(0xFF0000FF))),
                ],
              ),
            ),
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: GlassColorWell(
                  value: colour(),
                  onChanged: set,
                  title: 'Accent',
                  semanticLabel: 'Accent',
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Lets the loupe read the colour in its middle off the frame: a few frames, with time for the engine between them.
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 3; i++) {
        await t.pumpAndSettle();
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      await t.pumpAndSettle();
    }

    testWidgets(
      'the eyedropper: the picker goes and a loupe shows the page under it; a drag moves it, lifting picks the pixel in its middle, the opacity kept',
      (t) async {
        await tall(t);
        final semantics = t.ensureSemantics();
        var colour = const Color(0x80339966);
        await t.pumpWidget(
          _on(
            StatefulBuilder(
              builder: (context, set) =>
                  halves(() => colour, (c) => set(() => colour = c)),
            ),
          ),
        );
        await t.tap(find.byType(GlassColorWell));
        await t.pumpAndSettle();
        await t.tap(find.bySemanticsLabel('Eyedropper'));
        await t.pumpAndSettle();
        expect(find.byType(GlassColorPicker), findsNothing);
        expect(
          t.getSemantics(find.bySemanticsLabel('Eyedropper')),
          isSemantics(
            label: 'Eyedropper',
            isButton: true,
            hasTapAction: true,
            hasDismissAction: true,
          ),
        );
        // Over the middle of the page, where the blue begins.
        await settle(t);
        expect(
          t.getSemantics(find.bySemanticsLabel('Eyedropper')),
          isSemantics(label: 'Eyedropper', value: 'Blue #0000FF'),
        );
        await t.dragFrom(const Offset(320, 700), const Offset(-100, 0));
        await settle(t);
        expect(colour, const Color(0x80FF0000));
        expect(find.byType(GlassColorPicker), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets(
      'the eyedropper\'s keys: the arrows move it a pixel, Escape leaves it as it was, Enter picks; a screen reader hears the colour',
      (t) async {
        await tall(t);
        final semantics = t.ensureSemantics();
        var colour = const Color(0xFF339966);
        await t.pumpWidget(
          _on(
            StatefulBuilder(
              builder: (context, set) =>
                  halves(() => colour, (c) => set(() => colour = c)),
            ),
          ),
        );
        Future<void> open() async {
          await t.tap(find.byType(GlassColorWell));
          await t.pumpAndSettle();
          await t.tap(find.bySemanticsLabel('Eyedropper'));
          await settle(t);
        }

        await open();
        expect(
          t.getSemantics(find.bySemanticsLabel('Eyedropper')),
          isSemantics(label: 'Eyedropper', value: 'Blue #0000FF'),
        );
        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          'GlassEyedropper',
        );
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await settle(t);
        expect(
          t.getSemantics(find.bySemanticsLabel('Eyedropper')),
          isSemantics(label: 'Eyedropper', value: 'Red #FF0000'),
        );
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(t);
        expect(colour, const Color(0xFF339966));
        expect(find.byType(GlassColorPicker), findsOneWidget);
        await t.tap(find.bySemanticsLabel('Close'));
        await t.pumpAndSettle();
        await open();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await settle(t);
        expect(colour, const Color(0xFFFF0000));
        semantics.dispose();
      },
    );

    testWidgets(
      'at 200 % it lays out as at the usual size in every way, as Apple\'s does at large text',
      (t) async {
        for (final mode in GlassColorPickerMode.values) {
          final at = <String, List<Rect>>{};
          for (final text in [1.0, 2.0]) {
            await tall(t);
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(_on(picker(mode: mode), text: text));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull, reason: '$mode at $text');
            at['$text'] = [
              t.getRect(find.byType(GlassColorPicker)),
              for (final words in ['Grid', 'Spectrum', 'Sliders', 'OPACITY'])
                t.getRect(find.text(words).last),
            ];
          }
          expect(at['2.0'], at['1.0'], reason: '$mode');
          if (mode == GlassColorPickerMode.grid) {
            expect(
              t.getSize(find.byType(GridView)).width,
              moreOrLessEquals(393.34, epsilon: .01),
            );
          }
        }
      },
    );

    testWidgets(
      "the eyedropper's loupe opens from its middle as it fades in; with Reduce Motion it only fades; where nothing may move it is there",
      (t) async {
        for (final mode in RawMotionMode.values) {
          await tall(t);
          await t.pumpWidget(const SizedBox());
          var colour = const Color(0xFF339966);
          await t.pumpWidget(
            RawMotionScope(
              mode: mode,
              child: _on(
                StatefulBuilder(
                  builder: (context, set) =>
                      halves(() => colour, (c) => set(() => colour = c)),
                ),
              ),
            ),
          );
          await t.tap(find.byType(GlassColorWell));
          await t.pumpAndSettle();
          await t.tap(find.bySemanticsLabel('Eyedropper'));
          final loupe = find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_LoupeView',
          );
          for (var i = 0; i < 120 && loupe.evaluate().isEmpty; i++) {
            await t.pump(const Duration(milliseconds: 8));
          }
          Object? of(String name) => t
              .widget(loupe)
              .toDiagnosticsNode()
              .getProperties()
              .firstWhere((p) => p.name == name)
              .value;
          final first = of('shown')! as double;
          if (mode == RawMotionMode.off) {
            expect(first, 1.0, reason: 'there at once');
          } else {
            expect(first, lessThan(.5), reason: '$mode: fading in');
            expect(of('grows'), mode == RawMotionMode.full, reason: '$mode');
            await t.pump(const Duration(milliseconds: 60));
            final later = of('shown')! as double;
            expect(later, greaterThan(first), reason: '$mode');
            expect(later, lessThan(1.0), reason: '$mode: 0.2 s in all');
          }
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.pumpAndSettle();
        }
      },
    );

    // A browser's window has no safe area at its foot. 667 is an iPhone SE, 722 an iPhone Air with Chrome's bars.
    for (final window in const [
      Size(320, 568),
      Size(360, 568),
      Size(375, 667),
      Size(390, 680),
      Size(420, 722),
      // As a window on a desktop, higher than any phone.
      Size(390, 1400),
    ]) {
      testWidgets(
        'its sheet leaves room under the swatch, at ${window.width.round()} by ${window.height.round()}',
        (t) async {
          await ready(t, size: window);
          await t.pumpWidget(
            _on(
              Overlay.wrap(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: GlassColorWell(
                    value: const Color(0xFF339966),
                    onChanged: (_) {},
                    title: 'Accent',
                  ),
                ),
              ),
            ),
          );
          await t.tap(find.byType(GlassColorWell));
          await t.pumpAndSettle();
          final sheet = find
                  .ancestor(
                    of: find.byType(GlassColorPicker),
                    matching: find.byType(SingleChildScrollView),
                  )
                  .first,
              swatch = find.byWidgetPredicate(
                (w) =>
                    w is CustomPaint &&
                    '${w.painter.runtimeType}' == '_ChosenPainter',
              ),
              position = t
                  .state<ScrollableState>(
                    find
                        .descendant(
                          of: sheet,
                          matching: find.byType(Scrollable),
                        )
                        .first,
                  )
                  .position;
          expect(t.getRect(sheet).top, greaterThanOrEqualTo(0));
          expect(t.getRect(sheet).bottom, lessThanOrEqualTo(window.height));
          // Higher where there is room, and only then does it scroll.
          expect(position.maxScrollExtent > 0, window.height < 600);
          await t.drag(find.text('OPACITY'), const Offset(0, -200));
          await t.pumpAndSettle();
          expect(
            t.getRect(sheet).bottom - t.getRect(swatch).bottom,
            // The sheet is drawn a little smaller than the screen is wide.
            greaterThan(27),
          );
        },
      );
    }

    testWidgets(
      'a well that can\'t be used looks the same, opens nothing and is heard as not enabled',
      (t) async {
        await tall(t);
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          _on(
            Overlay.wrap(
              child: const Center(
                child: GlassColorWell(
                  value: Color(0xFF339966),
                  onChanged: null,
                  semanticLabel: 'Accent',
                ),
              ),
            ),
          ),
        );
        expect(
          t.getSemantics(find.byType(RawButton).first),
          isSemantics(
            label: 'Accent',
            value: 'Green #339966',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        await t.tap(find.byType(GlassColorWell), warnIfMissed: false);
        await t.pumpAndSettle();
        expect(find.byType(GlassColorPicker), findsNothing);
        semantics.dispose();
      },
    );
  });

  group('calendar with a time row', () {
    Widget timed({
      ValueChanged<DateTime>? changed,
      bool off = false,
      bool time = true,
      bool hours24 = false,
    }) => Overlay.wrap(
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 408,
          child: GlassCalendar(
            value: _march14,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            currentDate: DateTime(2000),
            showTime: time,
            alwaysUse24HourFormat: hours24,
            onChanged: off ? null : (changed ?? (_) {}),
          ),
        ),
      ),
    );

    testWidgets(
      'a row 42 high under the weeks: the label at the start, the time in a capsule at the end; a day chosen keeps the time',
      (t) async {
        await ready(t, size: const Size(440, 900));
        await t.pumpWidget(_on(timed(time: false)));
        final without = t.getSize(find.byType(GlassCalendar)).height;
        DateTime? got;
        await t.pumpWidget(_on(timed(changed: (d) => got = d)));
        expect(
          t.getSize(find.byType(GlassCalendar)).height,
          moreOrLessEquals(without + 42, epsilon: .01),
        );
        final box = t.getRect(find.byType(GlassCalendar)),
            cap = t.getRect(find.byType(GlassDatePicker));
        expect(find.text('Time'), findsOneWidget);
        expect(cap.right, moreOrLessEquals(box.right - 12.33, epsilon: .01));
        expect(cap.height, 36);
        expect(box.bottom - cap.bottom, moreOrLessEquals(3.3, epsilon: .01));
        await t.tap(find.text('18'));
        expect(got, DateTime(2027, 3, 18, 15, 30));
      },
    );

    testWidgets('at 200 % the row grows with its words and keeps them whole', (
      t,
    ) async {
      await ready(t, size: const Size(440, 900));
      await t.pumpWidget(_on(timed()));
      final row = t.getRect(find.byType(GlassDatePicker)).height;
      await t.pumpWidget(_on(timed(), text: 2));
      await t.pumpAndSettle();
      expect(t.getRect(find.byType(GlassDatePicker)).height, greaterThan(row));
      expectWordsWhole(t, find.byType(GlassDatePicker));
      // Beside 15:30: the test font has no narrow space for 3:30 PM, and the one it borrows is as wide as the platform has it.
      await t.pumpWidget(_on(timed(hours24: true), text: 2));
      await t.pumpAndSettle();
      expect(find.text('15:30'), findsOneWidget);
      expect(_words(t, 'Time').didExceedMaxLines, isFalse);
    });

    testWidgets(
      'its capsule opens the wheels on glass; a turn changes the time and keeps the day',
      (t) async {
        await ready(t, size: const Size(440, 900));
        DateTime? got;
        await t.pumpWidget(_on(timed(changed: (d) => got = d)));
        await t.tap(find.textContaining('3:30'));
        await t.pumpAndSettle();
        final wheels = find.byType(GlassDateWheel);
        expect(wheels, findsOneWidget);
        await t.drag(
          find.descendant(of: wheels, matching: find.text('3')).first,
          const Offset(0, -64),
        );
        await t.pumpAndSettle();
        expect(got!.day, 14);
        expect(got!.hour, isNot(15));
        expect(got!.minute, 30);
      },
    );

    testWidgets(
      'can\'t be used: the capsule takes no tap and is heard as not enabled',
      (t) async {
        await ready(t, size: const Size(440, 900));
        final semantics = t.ensureSemantics();
        await t.pumpWidget(_on(timed(off: true)));
        final cap = find.descendant(
          of: find.byType(GlassDatePicker),
          matching: find.byType(RawButton),
        );
        expect(
          t.getSemantics(cap),
          isSemantics(
            label: 'Time',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            value: '3:30\u202FPM',
          ),
        );
        await t.tap(find.textContaining('3:30'), warnIfMissed: false);
        await t.pumpAndSettle();
        expect(find.byType(GlassDateWheel), findsNothing);
        semantics.dispose();
      },
    );
  });

  group('wider screens', () {
    Widget wide(Widget child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(size: const Size(834, 900)),
        child: Overlay.wrap(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: child,
            ),
          ),
        ),
      ),
    );

    testWidgets(
      'the well is 35.5 across and opens the picker in a popover 320 wide, without a close button, as on an iPad',
      (t) async {
        await ready(t, size: const Size(834, 900));
        final semantics = t.ensureSemantics();
        var colour = const Color(0xFF339966);
        await t.pumpWidget(
          _on(
            wide(
              StatefulBuilder(
                builder: (context, set) => GlassColorWell(
                  value: colour,
                  onChanged: (c) => set(() => colour = c),
                  title: 'Accent',
                  semanticLabel: 'Accent',
                ),
              ),
            ),
          ),
        );
        expect(t.getSize(find.byType(GlassColorWell)), const Size(35.5, 35.5));
        await t.tap(find.byType(GlassColorWell));
        await t.pumpAndSettle();
        expect(find.byType(GlassSheet), findsNothing);
        expect(t.getSize(find.byType(GlassColorPicker)).width, 320);
        expect(find.bySemanticsLabel('Close'), findsNothing);
        // The eyedropper 10 from the top and the end.
        final picker = t.getRect(find.byType(GlassColorPicker)),
            dropper = t.getRect(find.bySemanticsLabel('Eyedropper'));
        expect(
          picker.right - dropper.right,
          moreOrLessEquals(10, epsilon: .01),
        );
        expect(dropper.top - picker.top, moreOrLessEquals(10, epsilon: .01));
        final cell = find.descendant(
          of: find.byType(GridView),
          matching: find.byType(RawButton),
        );
        expect(t.getSize(cell.first).width, moreOrLessEquals(24, epsilon: .01));
        await t.tap(cell.at(12 * 5 + 1));
        await t.pump();
        expect(colour, const Color(0xFF0061FE));
        semantics.dispose();
      },
    );

    testWidgets('a compact date shows the medium date', (t) async {
      await ready(t, size: const Size(834, 900));
      await t.pumpWidget(
        _on(
          wide(
            GlassDatePicker(
              value: _march14,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100, 12, 31),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Mar 14, 2027'), findsOneWidget);
    });
  });

  testWidgets(
    'the wheels keep their 320 points and stand in the middle of the room they get, wider or narrower, as Apple\'s do',
    (t) async {
      Future<(Rect, Rect)> at(double? width) async {
        final wheel = GlassDateWheel(
          mode: GlassDatePickerMode.dateAndTime,
          value: _march14,
          onChanged: (_) {},
          alwaysUse24HourFormat: false,
        );
        await t.pumpWidget(
          _on(
            Align(
              alignment: Alignment.topLeft,
              child: width == null
                  ? wheel
                  : SizedBox(width: width, child: wheel),
            ),
            font: roboto,
          ),
        );
        await t.pump(const Duration(seconds: 1));
        return (
          t.getRect(find.byType(GlassDateWheel)),
          t.getRect(find.text('PM', skipOffstage: false).first),
        );
      }

      final (own, pm) = await at(null);
      expect(own.width, 320, reason: 'loose room: its own 320');
      for (final width in [400.0, 300.0, 250.0]) {
        final (wheel, words) = await at(width);
        expect(wheel.width, width);
        expect(
          words.left - wheel.left,
          moreOrLessEquals(pm.left + (width - 320) / 2, epsilon: .01),
          reason: 'the 320 points stand in the middle of ${width}',
        );
      }
      final (narrow, words300) = await at(300);
      expect(
        words300.right,
        lessThanOrEqualTo(narrow.right),
        reason: 'PM inside 300',
      );
    },
  );

  group('date range', () {
    final band = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter.runtimeType.toString() == '_Band',
    );
    Finder bandOf(String day) =>
        find.ancestor(of: find.text(day), matching: band);
    Finder disc(String day) => find
        .ancestor(of: find.text(day), matching: find.byType(DecoratedBox))
        .first;
    final half = const Color(0x1F000000)
        .withValues(alpha: const Color(0x1F000000).a / 2);

    Widget range(
      RawDateRange? value, {
      ValueChanged<RawDateRange>? changed,
      bool off = false,
      DateTime? today,
    }) => SizedBox(
      width: 408,
      child: GlassCalendar.range(
        range: value,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100, 12, 31),
        currentDate: today ?? DateTime(2000),
        onRangeChanged: off ? null : (changed ?? (_) {}),
      ),
    );

    Widget live(
      List<RawDateRange> made, {
      TextDirection way = TextDirection.ltr,
    }) {
      RawDateRange? value;
      return _on(
        StatefulBuilder(
          builder: (context, set) => range(
            value,
            today: DateTime(2027, 3, 1),
            changed: (r) => set(() {
              value = r;
              made.add(r);
            }),
          ),
        ),
        way: way,
      );
    }

    testWidgets(
      'the first tap chooses the first day, the next the last; a tap before the first starts again',
      (t) async {
        await ready(t);
        final made = <RawDateRange>[];
        await t.pumpWidget(live(made));
        await t.pumpAndSettle();
        await t.tap(find.text('12'));
        await t.pump();
        await t.tap(find.text('17'));
        await t.pump();
        expect(made, [
          RawDateRange(DateTime(2027, 3, 12)),
          RawDateRange(DateTime(2027, 3, 12), DateTime(2027, 3, 17)),
        ]);
        await t.tap(find.text('9'));
        await t.pump();
        await t.tap(find.text('4'));
        await t.pump();
        expect(
          made.last,
          RawDateRange(DateTime(2027, 3, 4)),
          reason: 'a tap after a whole stretch starts a new one; before its first day, too',
        );
      },
      skip: false,
    );

    testWidgets(
      'the ends in the disc of the ink, the days between on a band of the ink at .12, as tall as the discs, half round at a week\'s end',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(
            range(RawDateRange(DateTime(2027, 3, 12), DateTime(2027, 3, 17))),
          ),
        );
        await t.pumpAndSettle();
        for (final end in ['12', '17']) {
          expect(
            (t.widget<DecoratedBox>(disc(end)).decoration as ShapeDecoration)
                .color,
            const Color(0xFF000000),
          );
          expect(_words(t, end).text.style!.color, const Color(0xFFFFFFFF));
        }
        expect(
          t.widget<DecoratedBox>(disc('15')).decoration,
          isA<ShapeDecoration>().having((s) => s.color, 'color', isNull),
        );
        final cell = t.getSize(bandOf('15')),
            mid = cell.width / 2,
            top = cell.height / 2 - 22;
        expect(
          bandOf('15'),
          paints..rrect(
            rrect: RRect.fromLTRBR(0, top, cell.width, top + 44, Radius.zero),
            color: const Color(0x1F000000),
          ),
        );
        // The first day's from its middle on; Saturday the 13th's ends round, 22 past its middle; Sunday the 14th's starts round.
        expect(
          bandOf('12'),
          paints..rrect(
            rrect: RRect.fromLTRBR(mid, top, cell.width, top + 44, Radius.zero),
          ),
        );
        expect(
          bandOf('13'),
          paints..rrect(
            rrect: RRect.fromLTRBAndCorners(
              0,
              top,
              mid + 22,
              top + 44,
              topRight: const Radius.circular(22),
              bottomRight: const Radius.circular(22),
            ),
          ),
        );
        expect(
          bandOf('14'),
          paints..rrect(
            rrect: RRect.fromLTRBAndCorners(
              mid - 22,
              top,
              cell.width,
              top + 44,
              topLeft: const Radius.circular(22),
              bottomLeft: const Radius.circular(22),
            ),
          ),
        );
        expect(
          bandOf('17'),
          paints
            ..rrect(rrect: RRect.fromLTRBR(0, top, mid, top + 44, Radius.zero)),
        );
        expect(bandOf('11'), findsNothing);
        expect(bandOf('18'), findsNothing);
      },
    );

    testWidgets(
      'right to left the band runs the other way: the 13th rounds on its left',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(
            range(RawDateRange(DateTime(2027, 3, 12), DateTime(2027, 3, 17))),
            way: TextDirection.rtl,
          ),
        );
        await t.pumpAndSettle();
        final cell = t.getSize(bandOf('13')),
            mid = cell.width / 2,
            top = cell.height / 2 - 22;
        expect(
          bandOf('13'),
          paints..rrect(
            rrect: RRect.fromLTRBAndCorners(
              mid - 22,
              top,
              cell.width,
              top + 44,
              topLeft: const Radius.circular(22),
              bottomLeft: const Radius.circular(22),
            ),
          ),
        );
        expect(
          bandOf('12'),
          paints
            ..rrect(rrect: RRect.fromLTRBR(0, top, mid, top + 44, Radius.zero)),
        );
        expect(
          t.getCenter(find.text('13')).dx,
          lessThan(t.getCenter(find.text('12')).dx),
        );
      },
    );

    testWidgets(
      'with only the first day chosen, a pointer resting on a later day previews the stretch at half the ink',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(range(RawDateRange(DateTime(2027, 3, 12)))));
        await t.pumpAndSettle();
        expect(band, findsNothing);
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(t.getCenter(find.text('16')));
        await t.pump();
        expect(bandOf('14'), paints..rrect(color: half));
        expect(
          (t.widget<DecoratedBox>(disc('16')).decoration as ShapeDecoration)
              .color,
          const Color(0xFF000000),
        );
        await mouse.moveTo(t.getCenter(find.text('9')));
        await t.pump();
        expect(band, findsNothing, reason: 'no preview before the first day');
      },
    );

    testWidgets(
      'the keyboard: the arrows walk past the month\'s end and turn the page, Enter chooses the last day',
      (t) async {
        await ready(t);
        final made = <RawDateRange>[];
        await t.pumpWidget(live(made));
        await t.pumpAndSettle();
        await t.tap(find.text('30'));
        await t.pump();
        // The title, the arrows, the days.
        for (var i = 0; i < 4; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
        }
        for (var i = 0; i < 5; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await t.pump();
        }
        await t.pumpAndSettle();
        expect(find.text('April 2027'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(
          made.last,
          RawDateRange(DateTime(2027, 3, 30), DateTime(2027, 4, 4)),
        );
        expect(
          bandOf('1'),
          findsOneWidget,
          reason: 'the band goes on in the next month',
        );
      },
    );

    testWidgets(
      'dark: the band white at .18; Increase Contrast: .20 black; at accessibility sizes its ends round as the square discs do',
      (t) async {
        await ready(t);
        final stretch = RawDateRange(
          DateTime(2027, 3, 12),
          DateTime(2027, 3, 17),
        );
        await t.pumpWidget(_on(range(stretch), brightness: Brightness.dark));
        await t.pumpAndSettle();
        expect(bandOf('15'), paints..rrect(color: const Color(0x2EFFFFFF)));
        await t.pumpWidget(stage(range(stretch), color: _page, contrast: true));
        await t.pumpAndSettle();
        expect(bandOf('15'), paints..rrect(color: const Color(0x33000000)));
        await t.pumpWidget(_on(range(stretch), text: 33 / 17));
        await t.pumpAndSettle();
        final cell = t.getSize(bandOf('13')),
            mid = cell.width / 2,
            top = cell.height / 2 - 22;
        expect(
          bandOf('13'),
          paints..rrect(
            rrect: RRect.fromLTRBAndCorners(
              0,
              top,
              mid + 22,
              top + 44,
              topRight: const Radius.circular(13),
              bottomRight: const Radius.circular(13),
            ),
          ),
        );
      },
    );

    testWidgets(
      'a screen reader hears every day of the stretch as chosen; off, it takes no tap and its band greys',
      (t) async {
        await ready(t);
        final handle = t.ensureSemantics();
        final stretch = RawDateRange(
          DateTime(2027, 3, 12),
          DateTime(2027, 3, 17),
        );
        await t.pumpWidget(_on(range(stretch)));
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.text('15')),
          isSemantics(isSelected: true, hasSelectedState: true),
        );
        expect(t.getSemantics(find.text('18')), isSemantics(isSelected: false));
        var called = false;
        await t.pumpWidget(
          _on(range(stretch, off: true, changed: (_) => called = true)),
        );
        await t.pumpAndSettle();
        await t.tap(find.text('20'), warnIfMissed: false);
        await t.pump();
        expect(called, isFalse);
        expect(
          bandOf('15'),
          paints..rrect(color: const Color(0x4D000000).withValues(alpha: .08)),
        );
        handle.dispose();
      },
    );
  });

  // Apple's, on a phone (iOS 27.2): on a sheet of glass the arrows are black, on a page and on a sheet at its full height blue; the month's
  // own chevron is blue on both.
  testWidgets(
    "a calendar's arrows are in the ink on glass and in the accent on a page",
    (t) async {
      await ready(t);
      t.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      const ink = Color(0xFF000000), blue = Color(0xFF0088FF);
      List<Color> chevrons() => [
        for (final w in t.widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(GlassCalendar),
            matching: find.byType(CustomPaint),
          ),
        ))
          if ('${w.painter.runtimeType}' == '_ChevronPainter')
            (w.painter! as dynamic).color as Color,
      ];
      await t.pumpWidget(_on(_calendar()));
      await t.pumpAndSettle();
      expect(chevrons(), [blue, blue, blue]);
      for (final (heights, arrows) in [
        (const [.6], ink),
        (const [1.0], blue),
      ]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _on(
            Overlay.wrap(
              child: GlassSheet(
                open: true,
                heights: heights,
                content: (context) => _calendar(),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(chevrons(), [blue, arrows, arrows], reason: '$heights');
      }
    },
  );

  // Apple's: on an iPhone 402 points wide the first colour starts 20.3 after the swatch, on one of 440 36.67; six stand on a line on both.
  testWidgets(
    'the saved colours stand on one line in the middle of their room on every phone',
    (t) async {
      await ready(t);
      addTearDown(t.view.reset);
      for (final (phone, start) in [(402.0, 20.3), (440.0, 36.67)]) {
        t.view
          ..physicalSize = Size(phone, 874)
          ..devicePixelRatio = 1;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          _on(
            SizedBox(
              width: phone - 16,
              child: GlassColorPicker(
                value: const Color(0xFF339966),
                onChanged: (_) {},
                onClose: () {},
                saved: const [
                  Color(0xFF000000),
                  Color(0xFF0088FF),
                  Color(0xFF34C759),
                  Color(0xFFFFCC00),
                  Color(0xFFFF383C),
                ],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final row = [
          for (final e
              in find
                  .descendant(
                    of: find.byType(Wrap),
                    matching: find.byType(RawButton),
                  )
                  .evaluate())
            t.getRect(find.byElementPredicate((x) => x == e)),
        ];
        expect(row, hasLength(6));
        expect({for (final r in row) r.top}, hasLength(1), reason: '$phone');
        final picker = t.getRect(find.byType(GlassColorPicker));
        expect(
          row.first.left - picker.left - 15.33 - 75.33,
          moreOrLessEquals(start, epsilon: 3),
          reason: '$phone',
        );
      }
    },
  );
}
