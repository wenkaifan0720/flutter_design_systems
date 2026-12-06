// The README names the call that writes a day as the date fields show it,
// so a day elsewhere on the page reads the same: every
// `<Localizations>.of(context).formatMediumDate` it names writes what a
// `ClayDatePicker` shows. It named `MaterialLocalizations`' call, which
// writes "Fri, Oct 2" beside the field's "Oct 2, 2026".
import 'dart:io';

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, MaterialLocalizations;
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets("the README's date call writes what the date field shows", (
    tester,
  ) async {
    final named = RegExp(r'(\w+)\.of\(context\)\.formatMediumDate')
        .allMatches(File('README.md').readAsStringSync())
        .map((m) => m.group(1)!)
        .toSet();
    expect(named, isNotEmpty, reason: 'the README names no date call');
    final day = DateTime(2026, 10, 2);
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) =>
            ClayTheme(data: ClayThemeData.clay(Brightness.light), child: app!),
        home: Builder(
          builder: (context) {
            page = context;
            return ClayScreen(
              body: ClayDatePicker(
                labelText: 'Date started',
                value: day,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: (_) {},
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final calls = <String, String Function(DateTime)>{
      'RawWidgetsLocalizations': RawWidgetsLocalizations.of(page)
          .formatMediumDate,
      'MaterialLocalizations': MaterialLocalizations.of(page).formatMediumDate,
    };
    for (final name in named) {
      final call = calls[name];
      expect(call, isNotNull, reason: 'the README names $name');
      final written = call!(day);
      expect(
        find.descendant(
          of: find.byType(ClayDatePicker),
          matching: find.text(written),
        ),
        findsOneWidget,
        reason:
            'the README\'s $name.of(context).formatMediumDate writes '
            '"$written", which the date field does not show',
      );
    }
  });
}
