import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The empty space after each sign, on its grid of 24.
final _blank = {LucideIcons.chevronDown: 5.0, LucideIcons.chevronsUpDown: 6.0};

// Under each other in a form, the signs of a select and a combobox end where the line under them does.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets("a combobox's sign ends under a select's, ${direction.name}", (
      tester,
    ) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LedgerSelect<String>(
                      items: const [
                        LedgerSelectItem(value: 'Ink', label: 'Ink'),
                      ],
                      value: 'Ink',
                      onChanged: (_) {},
                    ),
                    LedgerCombobox<String>(
                      options: const ['Ink'],
                      value: 'Ink',
                      onSelected: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // How far the lines of its sign end from the end of the field.
      double short(Type field) {
        final sign = find.descendant(
          of: find.byType(field),
          matching: find.byType(Icon),
        );
        final icon = tester.widget<Icon>(sign), at = tester.getRect(sign);
        final row = tester.getRect(find.byType(field));
        final rim = direction == TextDirection.ltr
            ? row.right - at.right
            : at.left - row.left;
        return rim + icon.size! * _blank[icon.icon]! / 24;
      }

      expect(short(LedgerSelect<String>), moreOrLessEquals(0, epsilon: 0.5));
      expect(short(LedgerCombobox<String>), moreOrLessEquals(0, epsilon: 0.5));
    });
  }
}
