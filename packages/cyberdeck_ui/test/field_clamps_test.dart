// Every field wears the text field's corner clamps when the theme draws
// frame brackets: a select, a date field and a time field stand beside a
// text field in one form, and none wears them when the theme draws none.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:cyberdeck_ui/src/cyberdeck/cut.dart'
    show CyberdeckCornerClampsPainter;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTimeOfDay;

Widget _form(CyberdeckEffects effects, Widget field) => CyberdeckApp(
  effects: effects,
  home: Center(child: SizedBox(width: 300, child: field)),
);

final _fields = <String, Widget>{
  'text field': const CyberdeckTextField(labelText: 'Title'),
  'select': CyberdeckSelect<String>(
    labelText: 'Project',
    value: 'a',
    items: const [CyberdeckSelectItem(value: 'a', label: Text('Open studio'))],
    onChanged: (_) {},
  ),
  'date field': CyberdeckDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 11, 20),
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    onChanged: (_) {},
  ),
  'time field': CyberdeckTimePicker(
    value: const RawTimeOfDay(hour: 9, minute: 0),
    onChanged: (_) {},
  ),
};

int _clamps(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .where((p) => p.foregroundPainter is CyberdeckCornerClampsPainter)
    .length;

void main() {
  for (final MapEntry(key: name, value: field) in _fields.entries) {
    testWidgets('a $name wears the clamps', (tester) async {
      await tester.pumpWidget(_form(CyberdeckEffects.full, field));
      expect(_clamps(tester), 1);
    });

    testWidgets('a $name wears none when the theme draws none', (tester) async {
      await tester.pumpWidget(_form(CyberdeckEffects.plain, field));
      expect(_clamps(tester), 0);
    });
  }
}
