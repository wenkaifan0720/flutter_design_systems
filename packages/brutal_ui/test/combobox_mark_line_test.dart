import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:brutal_ui/src/brutal/shared/drop_mark.dart';

// In a form a combobox's mark stands on the centre line of a select's
// mark and a date field's calendar, the middle of their end cells: it
// stood in a 20 box inside the field's padding, off that line.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'combobox, select and date share a mark line (${direction.name})',
      (t) async {
        await t.pumpWidget(
          BrutalApp(
            debugShowCheckedModeBanner: false,
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: SizedBox(
                  width: 320,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BrutalCombobox<String>(
                        labelText: 'Project',
                        value: 'a',
                        options: const ['a', 'b'],
                        displayStringForOption: (v) => v,
                        onSelected: (_) {},
                      ),
                      BrutalSelect<String>(
                        labelText: 'Kind',
                        value: 'a',
                        items: const [
                          BrutalSelectItem(value: 'a', label: Text('a')),
                          BrutalSelectItem(value: 'b', label: Text('b')),
                        ],
                        onChanged: (_) {},
                      ),
                      BrutalDatePicker(
                        labelText: 'Due',
                        value: DateTime(2026, 12, 20),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2040),
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pump();
        final marks = find.byType(BrutalDropMark);
        final combo = t.getCenter(
          find.descendant(
            of: find.byType(BrutalCombobox<String>),
            matching: marks,
          ),
        );
        final select = t.getCenter(
          find.descendant(
            of: find.byType(BrutalSelect<String>),
            matching: marks,
          ),
        );
        final calendar = t.getCenter(
          find
              .descendant(
                of: find.byType(BrutalDatePicker),
                matching: find.byType(Icon),
              )
              .last,
        );
        expect(select.dx, closeTo(calendar.dx, 0.5));
        expect(combo.dx, closeTo(select.dx, 0.5));
        await t.pumpWidget(const SizedBox());
      },
      variant: TargetPlatformVariant.all(),
    );
  }
}
