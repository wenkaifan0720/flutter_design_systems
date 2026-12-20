// A date field stands as tall as a select and a text field beside it, at
// every density: its one line keeps inside the field's height rather than
// adding its padding to it.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, density) in [
    ('compact', BrutalDensity.compact),
    ('comfortable', BrutalDensity.comfortable),
  ]) {
    testWidgets('a date field is as tall as a select ($name)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        BrutalApp(
          theme: BrutalThemeData.light(density: density),
          home: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                BrutalSelect<String>(
                  key: const Key('select'),
                  value: 'studio',
                  items: const [
                    BrutalSelectItem(value: 'studio', label: Text('Studio')),
                  ],
                  onChanged: (_) {},
                ),
                BrutalDatePicker(
                  key: const Key('date'),
                  value: DateTime(2026, 11, 20),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027, 12, 31),
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      double height(String key) => tester.getSize(find.byKey(Key(key))).height;
      expect(height('date'), height('select'));
    });
  }
}
