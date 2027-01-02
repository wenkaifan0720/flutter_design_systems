import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/painted.dart';

// The state audit's re-run: in the inline calendar every day was a Tab stop
// and the arrow keys moved nothing. The month now stands on ui_core's
// calendar, as the range picker's months and the other design systems'
// calendars do: its days are one stop, the arrows move the keyboard's day,
// which wears the double rule under its round, and Enter or Space picks it.

const _frame = ValueKey('frame');

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => RepaintBoundary(
  key: _frame,
  child: LedgerApp(
    currency: 'USD',
    brightness: brightness,
    debugShowCheckedModeBanner: false,
    home: Builder(
      builder: (context) => ColoredBox(
        color: LedgerTheme.of(context).background,
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: SizedBox(width: 360, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _shot(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// How many pixels of [box] moved more than 8 levels between two shots of the
/// screen, and the most any moved.
({int moved, int most}) _moved(Uint8List rest, Uint8List now, Rect box) {
  var moved = 0;
  var most = 0;
  for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
    if (y < 0 || y >= 600) continue;
    for (var x = box.left.floor(); x < box.right.ceil(); x++) {
      if (x < 0 || x >= 800) continue;
      final i = 4 * (y * 800 + x);
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - now[i + k]).abs();
        if (d > move) move = d;
      }
      if (move > 8) moved++;
      if (move > most) most = move;
    }
  }
  return (moved: moved, most: most);
}

/// A calendar on Thursday, November 12, 2026, which tells [picked] each day
/// it is given and keeps it.
class _Month extends StatefulWidget {
  const _Month({this.picked, this.held = false, this.keeps = true});

  final List<DateTime>? picked;
  final bool held;
  final bool keeps;

  @override
  State<_Month> createState() => _MonthState();
}

class _MonthState extends State<_Month> {
  DateTime day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => LedgerDatePicker(
    presentation: LedgerDatePickerPresentation.inline,
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    value: day,
    onChanged: widget.held
        ? null
        : (next) {
            widget.picked?.add(next);
            if (widget.keeps) setState(() => day = next);
          },
  );
}

bool get _onDays =>
    FocusManager.instance.primaryFocus?.debugLabel == 'RawCalendarDatePicker';

Future<void> _tabToDays(WidgetTester tester) async {
  for (var tab = 0; tab < 4 && !_onDays; tab++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
}

SemanticsData _said(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

void main() {
  testWidgets('the month\'s days are one Tab stop', (tester) async {
    await tester.pumpWidget(_app(const _Month()));
    await tester.pumpAndSettle();
    final stops = <FocusNode>{};
    for (var tab = 0; tab < 10; tab++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      stops.add(FocusManager.instance.primaryFocus!);
    }
    // The days, the month's name, and the arrow to the next month (November is
    // the first).
    expect(stops, hasLength(3), reason: '${stops.map((n) => n.debugLabel)}');
  });

  testWidgets('the arrows move the keyboard\'s day, Home and End to the '
      'week\'s ends and the pages by a month; Enter and Space pick it', (
    tester,
  ) async {
    final picked = <DateTime>[];
    await tester.pumpWidget(_app(_Month(picked: picked)));
    await tester.pumpAndSettle();
    await _tabToDays(tester);
    expect(_onDays, isTrue, reason: 'Tab reaches the days as one stop');

    Future<void> keys(List<LogicalKeyboardKey> all) async {
      for (final key in all) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }
    }

    // The keys start on the chosen day, a Thursday.
    await keys([LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.enter]);
    expect(picked.last, DateTime(2026, 11, 13));
    await keys([LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.space]);
    expect(picked.last, DateTime(2026, 11, 20));
    // In American English a week begins on Sunday.
    await keys([LogicalKeyboardKey.end, LogicalKeyboardKey.enter]);
    expect(picked.last, DateTime(2026, 11, 21));
    await keys([LogicalKeyboardKey.home, LogicalKeyboardKey.enter]);
    expect(picked.last, DateTime(2026, 11, 15));
    await keys([LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowUp]);
    await keys([LogicalKeyboardKey.enter]);
    expect(picked.last, DateTime(2026, 11, 7));
    // A page on turns the month with the keys.
    await keys([LogicalKeyboardKey.pageDown]);
    expect(find.text('December 2026'), findsOneWidget);
    await keys([LogicalKeyboardKey.enter]);
    expect(picked.last, DateTime(2026, 12, 7));
    // The keys stop at the last day the picker offers.
    await keys([LogicalKeyboardKey.pageDown, LogicalKeyboardKey.enter]);
    expect(picked.last, DateTime(2026, 12, 31));
  });

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('the keyboard\'s day shows under its round, and moves with '
          'the arrows (${brightness.name}, ${direction.name})', (tester) async {
        tester.view
          ..physicalSize = const Size(800, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(const _Month(), brightness: brightness, direction: direction),
        );
        await tester.pumpAndSettle();
        final rest = await _shot(tester);
        final chosen = tester.getRect(find.text('12')).inflate(16);
        final next = tester.getRect(find.text('13')).inflate(16);
        expect(
          direction == TextDirection.ltr
              ? next.left > chosen.left
              : next.left < chosen.left,
          isTrue,
          reason: 'the days read in the page\'s direction',
        );

        await _tabToDays(tester);
        final onChosen = _moved(rest, await _shot(tester), chosen);
        expect(onChosen.moved, greaterThan(20), reason: '$onChosen');
        expect(onChosen.most, greaterThan(60), reason: '$onChosen');

        // An arrow moves the keys a day on: the rule goes with them.
        await tester.sendKeyEvent(
          direction == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        );
        await tester.pumpAndSettle();
        final after = await _shot(tester);
        expect(_moved(rest, after, chosen).moved, 0);
        final onNext = _moved(rest, after, next);
        expect(onNext.moved, greaterThan(20), reason: '$onNext');
        expect(onNext.most, greaterThan(60), reason: '$onNext');

        // On the header's arrow the day's rule goes out: one part reads
        // focused.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_onDays, isFalse);
        expect(_moved(rest, await _shot(tester), next).moved, 0);
      });
    }
  }

  testWidgets('a day says its date and that it presses, and no focus of its '
      'own', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const _Month()));
    await tester.pumpAndSettle();
    final days = find.bySemanticsLabel(RegExp(r'November \d+, 2026'));
    expect(days, findsNWidgets(30));
    for (final element in days.evaluate()) {
      final day = tester
          .getSemantics(find.byElementPredicate((e) => e == element))
          .getSemanticsData();
      expect(day.hasAction(SemanticsAction.tap), isTrue, reason: day.label);
      expect(day.flagsCollection.isButton, isTrue, reason: day.label);
      expect(day.flagsCollection.isFocused, Tristate.none, reason: day.label);
      expect(day.hasAction(SemanticsAction.focus), isFalse, reason: day.label);
    }
    expect(
      _said(tester, 'Thursday, November 12, 2026').flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      _said(tester, 'Friday, November 13, 2026').flagsCollection.isSelected,
      Tristate.isFalse,
    );
    handle.dispose();
  });

  testWidgets('a held picker\'s days take no press and say so', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const _Month(held: true)));
    await tester.pumpAndSettle();
    final day = _said(tester, 'Friday, November 13, 2026');
    expect(day.flagsCollection.isEnabled, Tristate.isFalse);
    expect(day.hasAction(SemanticsAction.tap), isFalse);
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    expect(
      _said(tester, 'Thursday, November 12, 2026').flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      _said(tester, 'Friday, November 13, 2026').flagsCollection.isSelected,
      Tristate.isFalse,
    );
    handle.dispose();
  });

  testWidgets('a press picks a day; one its owner does not keep is not '
      'struck', (tester) async {
    final handle = tester.ensureSemantics();
    final picked = <DateTime>[];
    await tester.pumpWidget(_app(_Month(picked: picked, keeps: false)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();
    expect(picked, [DateTime(2026, 11, 14)]);
    expect(
      _said(tester, 'Thursday, November 12, 2026').flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      _said(tester, 'Saturday, November 14, 2026').flagsCollection.isSelected,
      Tristate.isFalse,
    );
    handle.dispose();
  });
}
