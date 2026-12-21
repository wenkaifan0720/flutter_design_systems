// A range field writes its span as the date field writes a day, the first
// day's year left off when the two share it: "Sep 7 – Dec 18, 2026" stands on
// one line in a phone's field, where the months in full wrapped to two.
import 'dart:convert';

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// The look's own face, so a line is measured as it reads.
Future<void> _loadSpaceGrotesk() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  final loader = FontLoader(brutalRegisteredFamily(brutalFontFamily));
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    if (!(entry['family'] as String).endsWith(brutalFontFamily)) continue;
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
  }
  await loader.load();
}

Future<void> _pump(WidgetTester tester, BrutalDateRange span) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BrutalApp(
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BrutalDateRangePicker(
            labelText: 'Dates',
            value: span,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadSpaceGrotesk);

  testWidgets('a span in one year writes its first day without the year', (
    tester,
  ) async {
    await _pump(
      tester,
      BrutalDateRange(start: DateTime(2026, 9, 7), end: DateTime(2026, 12, 18)),
    );
    final line = find.text('Sep 7 – Dec 18, 2026');
    expect(line, findsOneWidget);
    final style = DefaultTextStyle.of(tester.element(line)).style
        .merge(tester.widget<Text>(line).style);
    expect(
      tester.getSize(line).height,
      lessThan(2 * style.fontSize! * (style.height ?? 1.2)),
      reason: 'one line',
    );
  });

  testWidgets('a span across years writes both years', (tester) async {
    await _pump(
      tester,
      BrutalDateRange(start: DateTime(2026, 12, 28), end: DateTime(2027, 1, 3)),
    );
    expect(find.text('Dec 28, 2026 – Jan 3, 2027'), findsOneWidget);
  });
}
