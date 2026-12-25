// The date dialogs whole on phones 320 to 389 wide, at 100% and 130% text, in both directions: the seven days share the
// width, as Material's calendar's do, and the dialog's sides give way before the numbers do. At 320 the date dialog hid
// Saturday and Sunday, and the range dialog's chosen day lost an edge of its outline under the day beside it; at 360
// with larger text Sunday was hidden.
import 'dart:async';

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

Future<BuildContext> _phone(
  WidgetTester tester,
  double width, {
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = Size(width, 700)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  late BuildContext page;
  await tester.pumpWidget(
    comicApp(
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox.expand();
        },
      ),
      direction: direction,
    ),
  );
  return page;
}

/// The thirty days of November 2026 in [calendar] stand whole inside it, each in its own seventh, and nothing there
/// scrolls sideways; a number is never under its own size.
void _whole(WidgetTester tester, Type calendar) {
  expect(tester.takeException(), isNull);
  final month = find.byType(calendar);
  for (final s in tester.stateList<ScrollableState>(
    find.descendant(of: month, matching: find.byType(Scrollable)),
  )) {
    if (s.position.axis == Axis.horizontal) {
      expect(s.position.maxScrollExtent, 0, reason: 'the month scrolls');
    }
  }
  final box = tester.getRect(month);
  for (var day = 1; day <= 30; day++) {
    final number = find
        .descendant(of: month, matching: find.text('$day'))
        .first;
    // The box its outline is drawn on.
    final cell = tester.getRect(
      find.ancestor(of: number, matching: find.byType(DecoratedBox)).first,
    );
    expect(
      box.left - .01 <= cell.left && cell.right <= box.right + .01,
      isTrue,
      reason: 'day $day at $cell outside $box',
    );
    expect(
      cell.width,
      lessThanOrEqualTo(box.width / 7 + .01),
      reason: 'day $day runs under the day beside it',
    );
    final text = tester.getRect(number);
    expect(
      cell.left + 2.5 <= text.left && text.right <= cell.right - 2.5,
      isTrue,
      reason: 'the number $day at $text on the outline of $cell',
    );
    final p = tester.renderObject<RenderParagraph>(number);
    final size = p.text.style!.fontSize!;
    expect(p.textScaler.scale(size), greaterThanOrEqualTo(size));
  }
}

final _first = DateTime(2026), _last = DateTime(2027, 12, 31);

void main() {
  setUpAll(loadComicFonts);

  for (final width in const [320.0, 360.0, 375.0, 389.0]) {
    for (final scale in const [1.0, 1.3]) {
      for (final direction in TextDirection.values) {
        final at = '$width wide, ${scale}x, ${direction.name}';

        testWidgets('the date dialog shows its seven days: $at', (
          tester,
        ) async {
          final page = await _phone(
            tester,
            width,
            scale: scale,
            direction: direction,
          );
          final picked = showComicDatePicker(
            page,
            value: DateTime(2026, 11, 20),
          );
          await tester.pumpAndSettle();
          _whole(tester, ComicDatePicker);
          // A Sunday, the last column.
          await tester.tap(find.text('29'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('CHOOSE'));
          await tester.pumpAndSettle();
          expect(await picked, DateTime(2026, 11, 29));
        });

        testWidgets('the range dialog shows its seven days: $at', (
          tester,
        ) async {
          final page = await _phone(
            tester,
            width,
            scale: scale,
            direction: direction,
          );
          final picked = showComicDateRangePicker(
            page,
            firstDate: _first,
            lastDate: _last,
            value: RawDateRange(DateTime(2026, 11, 12), DateTime(2026, 11, 18)),
          );
          await tester.pumpAndSettle();
          _whole(tester, ComicCalendar);
          await tester.tap(find.text('23'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('29'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('CHOOSE'));
          await tester.tap(find.text('CHOOSE'));
          await tester.pumpAndSettle();
          expect(
            await picked,
            RawDateRange(DateTime(2026, 11, 23), DateTime(2026, 11, 29)),
          );
        });

        testWidgets('the date and time dialog shows its seven days: $at', (
          tester,
        ) async {
          await _phone(tester, width, scale: scale, direction: direction);
          await tester.pumpWidget(
            comicApp(
              ComicDateTimePicker(
                value: DateTime(2026, 11, 20, 9, 30),
                firstDate: _first,
                lastDate: _last,
                onChanged: (_) {},
              ),
              direction: direction,
            ),
          );
          await tester.tap(find.byType(ComicIconButton));
          await tester.pumpAndSettle();
          _whole(tester, ComicDatePicker);
        });
      }
    }
  }

  testWidgets("a theme's own dialog padding stays on a narrow phone", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext page;
    await tester.pumpWidget(
      ComicApp(
        builder: (context, child) => ComicTheme(
          data: ComicThemeData.offset().copyWith(
            components: const ComicComponentThemes(
              dialogStyle: ComicStyle(
                padding: WidgetStatePropertyAll(EdgeInsets.all(14)),
              ),
            ),
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(showComicDatePicker(page, value: DateTime(2026, 11, 20)));
    await tester.pumpAndSettle();
    // The window's gap, the outline and the padding.
    expect(tester.getRect(find.byType(ComicDatePicker)).left, 16 + 3 + 14);
  });

  testWidgets('the range dialog says what to choose once', (tester) async {
    final page = await _phone(tester, 390);
    unawaited(
      showComicDateRangePicker(page, firstDate: _first, lastDate: _last),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp('choose dates', caseSensitive: false)),
      findsOneWidget,
    );
    expect(
      find.textContaining(RegExp('choose a date', caseSensitive: false)),
      findsNothing,
    );
    expect(
      find.textContaining(
        RegExp('start date – end date', caseSensitive: false),
      ),
      findsOneWidget,
    );
  });
}
