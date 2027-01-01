// Every field that opens something from its face says so at its end: the select and
// the combobox with the up-down chevron, a date with a calendar and a time with a
// clock. Nothing stands before the words.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/centred_host.dart';

Finder _glyph(IconData icon) =>
    find.byWidgetPredicate((w) => w is MinimalIcon && w.icon == icon);

void main() {
  final fields = <String, Widget>{
    'select': MinimalSelect<int>(
      labelText: 'Repeats',
      value: 1,
      options: const [MinimalSelectOption(1, 'Every day')],
      onChanged: (_) {},
    ),
    'combobox': MinimalCombobox<String>(
      labelText: 'Habit',
      options: const ['Read', 'Walk'],
      onSelected: (_) {},
    ),
  };
  for (final MapEntry(key: kind, value: field) in fields.entries) {
    testWidgets('a $kind ends in the up-down chevron', (tester) async {
      await tester.pumpWidget(centredHost(SizedBox(width: 360, child: field)));
      expect(_glyph(LucideIcons.chevronsUpDown), findsOneWidget);
      expect(_glyph(LucideIcons.chevronDown), findsNothing);
    });
  }

  final dated = <String, (IconData, Widget)>{
    'date picker': (
      LucideIcons.calendar,
      MinimalDatePicker(
        labelText: 'Starts',
        mode: MinimalDatePickerMode.date,
        presentation: MinimalDatePickerPresentation.field,
        value: null,
        onChanged: (_) {},
      ),
    ),
    'month picker': (
      LucideIcons.calendar,
      MinimalDatePicker(
        labelText: 'Invoice month',
        mode: MinimalDatePickerMode.month,
        presentation: MinimalDatePickerPresentation.field,
        value: null,
        onChanged: (_) {},
      ),
    ),
    'date range picker': (
      LucideIcons.calendar,
      MinimalDateRangePicker(
        labelText: 'Away',
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        onChanged: (_) {},
      ),
    ),
    'time range picker': (
      LucideIcons.clock,
      MinimalTimeRangePicker(
        labelText: 'Quiet hours',
        value: null,
        onChanged: (_) {},
      ),
    ),
  };
  for (final density in [MinimalDensity.standard, MinimalDensity.compact]) {
    testWidgets('dates and times begin and end at the same places in '
        '$density', (tester) async {
      final places = <(double, double, double)>{};
      for (final MapEntry(key: kind, value: (icon, field)) in dated.entries) {
        await tester.pumpWidget(
          MinimalApp(
            light: MinimalThemeData.standard(Brightness.light)
                .copyWith(density: density),
            brightness: Brightness.light,
            home: Center(child: SizedBox(width: 360, child: field)),
          ),
        );
        expect(_glyph(icon), findsOneWidget, reason: kind);
        expect(find.byType(MinimalIcon), findsOneWidget, reason: kind);
        places.add((
          tester.getTopLeft(find.text('Choose')).dx,
          tester.getTopRight(_glyph(icon)).dx,
          tester.getSize(find.byType(MinimalPressable)).height,
        ));
      }
      expect(places, hasLength(1), reason: '$places');
    });
  }
}
