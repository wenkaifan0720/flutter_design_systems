// A month that the user types: a date field without its day.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  final sent = <DateTime?>[];
  var frame = <WidgetState>{};
  setUp(sent.clear);

  Widget field({
    DateTime? value,
    DateTime? firstDate,
    DateTime? lastDate,
    Locale locale = const Locale('en'),
  }) => harness(
    Localizations(
      locale: locale,
      delegates: [
        ...RawWidgetsLocalizations.delegates,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Align(
        child: RawDateField(
          key: ValueKey((locale, value)),
          value: value,
          showDay: false,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: DateTime(2026, 11, 16),
          semanticLabel: 'Expires',
          onChanged: sent.add,
          segmentBuilder: (context, segment) => Text(segment.text),
          frameBuilder: (context, states, segments) {
            frame = states;
            return segments;
          },
        ),
      ),
    ),
  );
  String drawn(WidgetTester t) =>
      [for (final text in t.widgetList<Text>(find.byType(Text))) text.data!]
          .join();
  Future<void> type(WidgetTester t, String text) async {
    for (final c in text.split('')) {
      await t.sendKeyEvent(LogicalKeyboardKey(c.codeUnitAt(0)), character: c);
      await t.pump();
    }
  }

  testWidgets('typing sends the first day of the month', (t) async {
    await t.pumpWidget(field());
    expect(drawn(t), 'mm/yyyy');
    await t.tap(find.text('mm'));
    await t.pump();
    await type(t, '022028');
    expect(sent, [DateTime(2028, 2)]);
    expect(drawn(t), '2/2028');
  });

  testWidgets("a card's year of two digits is the one meant", (t) async {
    await t.pumpWidget(field());
    await t.tap(find.text('mm'));
    await t.pump();
    await type(t, '11/29');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump();
    await t.pump();
    expect(sent.last, DateTime(2029, 11));
  });

  testWidgets('any day of the month can be given', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(field(value: DateTime(2026, 1, 31)));
    expect(drawn(t), '1/2026');
    expect(
      t.getSemantics(find.bySemanticsLabel('Expires')).value,
      'January 2026',
    );
    expect(find.bySemanticsLabel('Day'), findsNothing);
    await t.tap(find.text('1'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    expect(sent, [DateTime(2026, 2)]);
    handle.dispose();
  });

  testWidgets('a month is right when one of its days is', (t) async {
    final first = DateTime(2026, 11, 16), last = DateTime(2027, 2, 3);
    for (final (month, isWrong) in [
      (DateTime(2026, 10), true),
      (DateTime(2026, 11), false),
      (DateTime(2027, 2), false),
      (DateTime(2027, 3), true),
    ]) {
      await t.pumpWidget(field(value: month, firstDate: first, lastDate: last));
      expect(frame.contains(WidgetState.error), isWrong, reason: '$month');
    }
  });

  testWidgets('each language has its order and its signs', (t) async {
    final seen = <String, String>{};
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      await t.pumpWidget(field(value: DateTime(2026, 11), locale: locale));
      await t.pump();
      seen['$locale'] = drawn(t);
    }
    expect(seen, hasLength(30));
    expect(seen['de'], '11.2026');
    expect(seen['ja'], '2026/11');
    expect(seen['ko'], '2026. 11.');
    for (final MapEntry(key: language, value: text) in seen.entries) {
      // No sign is left alone at either end, and none stands twice.
      expect(
        text,
        matches(RegExp(r'^\p{Nd}+[^\p{Nd}]{1,2}\p{Nd}+\.?$', unicode: true)),
        reason: language,
      );
    }
  });
}
