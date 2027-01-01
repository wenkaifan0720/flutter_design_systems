// In an open list the yellow row is the one where the pointer or the keys are. The chosen one has a tick, as in a menu: with
// both on yellow two rows were the same.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _sizes = ['A4', 'A5', 'Letter'];

Widget _select({bool own = false}) => CyberdeckSelect<String>(
  labelText: 'Paper size',
  value: 'A4',
  onChanged: (_) {},
  items: [
    for (final size in _sizes)
      CyberdeckSelectItem(value: size, label: Text(size)),
  ],
  itemBuilder: own ? (context, item, states) => item.label : null,
);

Widget _combobox() => CyberdeckCombobox<String>(
  labelText: 'Paper size',
  value: 'A4',
  onSelected: (_) {},
  options: _sizes,
);

void main() {
  for (final theme in [CyberdeckThemeData.light(), CyberdeckThemeData.dark()]) {
    for (final (name, field, ticks) in [
      ('a select', _select(), true),
      ('a select with rows of its own', _select(own: true), false),
      ('a combobox', _combobox(), true),
    ]) {
      testWidgets('$name, ${theme.colors.brightness.name}', (tester) async {
        await tester.pumpWidget(
          CyberdeckApp(
            theme: theme,
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 300, child: field),
            ),
          ),
        );
        // The ground of each row: the nearest one under its words.
        Map<String, Color> grounds() => {
          for (final size in _sizes)
            size: tester
                .widget<ColoredBox>(
                  find
                      .ancestor(
                        of: find.text(size).last,
                        matching: find.byType(ColoredBox),
                      )
                      .first,
                )
                .color,
        };
        final fill = theme.colors.fill;
        final tick = find.byIcon(LucideIcons.check);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        // A select opens on its value; a combobox on no row, until the next key.
        for (var i = 0; i < 3; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          final lit = grounds();
          expect(
            lit.values.where((color) => color == fill).length,
            lessThan(2),
            reason: 'Down ${i + 1}',
          );
          if (lit['A5'] == fill) break;
        }
        expect(grounds()['A5'], fill);
        expect(grounds()['A4'], isNot(fill));
        if (ticks) {
          expect(tick, findsOne);
          expect(
            tester.getCenter(tick).dy,
            moreOrLessEquals(
              tester.getCenter(find.text('A4').last).dy,
              epsilon: 2,
            ),
          );
        } else {
          expect(tick, findsNothing);
          expect(grounds()['A4'], isNot(grounds()['Letter']));
        }
      });
    }
  }
}
