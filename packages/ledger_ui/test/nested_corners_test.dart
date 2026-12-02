// Rule 8: a fill nested in another stands concentric with it, its corners the
// outer's less the inset, never below 0; only a shape on the nested part's
// own style draws instead.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

Future<void> _show(WidgetTester t, LedgerThemeData theme, Widget child) =>
    t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: LedgerTheme(
          data: theme,
          child: Center(child: child),
        ),
      ),
    );

/// The radius, at its top start, of each box decoration [of] draws in
/// [color].
List<double> _radii(WidgetTester t, Finder of, Color color) => [
  for (final box in t.widgetList<Container>(
    find.descendant(of: of, matching: find.byType(Container)),
  ))
    if (box.decoration
        case BoxDecoration(color: final c, borderRadius: final r?)
        when c == color)
      r.resolve(TextDirection.ltr).topLeft.x,
  for (final box in t.widgetList<DecoratedBox>(
    find.descendant(of: of, matching: find.byType(DecoratedBox)),
  ))
    if (box.decoration
        case BoxDecoration(color: final c, borderRadius: final r?)
        when c == color)
      r.resolve(TextDirection.ltr).topLeft.x,
];

void main() {
  testWidgets(
    "a segmented control's chosen chip stands concentric in a strip shaped "
    'by the theme',
    (t) async {
      final base = LedgerThemeData.light();
      final theme = base.copyWith(
        components: const LedgerComponentThemes(
          segmentedControl: LedgerStyle(
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ),
      );
      await _show(
        t,
        theme,
        LedgerSegmentedControl<String>(
          options: const ['Day', 'Week'],
          value: 'Day',
          onChanged: (_) {},
        ),
      );
      final of = find.byType(LedgerSegmentedControl<String>);
      // The strip's ring takes the shape; the chosen chip, 2 inside it,
      // stands 10 round.
      expect(_radii(t, of, base.surface), contains(12));
      expect(_radii(t, of, base.textPrimary).toSet(), {10});
    },
  );

  test('a nested fill is the outer less the inset, never below 0, unless its '
      'own shape', () {
    BorderRadius r(BorderRadiusGeometry g) => g.resolve(TextDirection.ltr);
    expect(
      r(ledgerNested(BorderRadius.circular(12), 2, TextDirection.ltr)),
      BorderRadius.circular(10),
    );
    expect(
      r(ledgerNested(BorderRadius.circular(1), 3, TextDirection.ltr)),
      BorderRadius.zero,
    );
    expect(
      r(
        ledgerNested(
          BorderRadius.circular(12),
          2,
          TextDirection.ltr,
          own: const StadiumBorder(),
        ),
      ),
      BorderRadius.circular(999),
    );
  });

  testWidgets("a segmented control's own shape draws its chips as given", (
    t,
  ) async {
    final base = LedgerThemeData.light();
    await _show(
      t,
      base,
      LedgerSegmentedControl<String>(
        options: const ['Day', 'Week'],
        value: 'Day',
        onChanged: (_) {},
        style: const LedgerStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
        ),
      ),
    );
    expect(
      _radii(
        t,
        find.byType(LedgerSegmentedControl<String>),
        base.textPrimary,
      ).toSet(),
      {4},
    );
  });

  testWidgets("a radio's dot stands concentric in a ring given corners", (
    t,
  ) async {
    final base = LedgerThemeData.light();
    await _show(
      t,
      base,
      LedgerRadio<int>(
        value: 1,
        groupValue: 1,
        onChanged: (_) {},
        style: const LedgerStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
          ),
        ),
      ),
    );
    // The 20 ring, 6 round; the 10 dot, 5 inside it, 1 round.
    expect(_radii(t, find.byType(LedgerRadio<int>), base.textPrimary).toSet(), {
      1,
    });
  });
}
