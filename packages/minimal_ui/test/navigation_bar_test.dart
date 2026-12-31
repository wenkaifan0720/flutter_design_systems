import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/centred_host.dart';

void main() {
  testWidgets('the current tab is announced as selected', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      centredHost(
        MinimalNavigationBar(
          items: [
            const MinimalNavItem(Icon(LucideIcons.calendar), 'Today'),
            const MinimalNavItem(Icon(LucideIcons.list), 'Habits'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Today\nTab 1 of 2')),
      matchesSemantics(
        label: 'Today\nTab 1 of 2',
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Habits\nTab 2 of 2')),
      matchesSemantics(
        label: 'Habits\nTab 2 of 2',
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasSelectedState: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
