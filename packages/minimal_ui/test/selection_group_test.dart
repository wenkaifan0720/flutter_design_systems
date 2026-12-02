import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/scrolling_host.dart';
import 'support/select_options.dart';

void main() {
  group('MinimalSelectionGroup', () {
    testWidgets('it checks its value and skips a disabled row', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(
        scrollingHost(
          MinimalSelectionGroup<String>(
            value: 'daily',
            onChanged: chosen.add,
            children: [
              for (final option in selectOptions)
                MinimalChoiceRow(
                  value: option.value,
                  title: Text(option.label),
                  enabled: option.enabled,
                ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Custom…'));
      await tester.tap(find.text('Every evening'));
      expect(chosen, ['evening']);
    });

    testWidgets('a null onChanged turns every row off', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        scrollingHost(
          const MinimalSelectionGroup<String>(
            value: 'daily',
            onChanged: null,
            children: [
              MinimalChoiceRow(value: 'daily', title: Text('Every day')),
              MinimalChoiceRow(value: 'weekly', title: Text('Weekly')),
            ],
          ),
        ),
      );
      for (final label in ['Every day', 'Weekly']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(isEnabled: false, isInMutuallyExclusiveGroup: true),
          reason: label,
        );
      }
      handle.dispose();
    });
  });
}
