// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<LedgerNavItem> places(List<String> labels) => [
    for (final label in labels)
      LedgerNavItem(const Icon(LucideIcons.house), label),
  ];

  testPageKeepsState(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    pages: {
      'a page': (body) => LedgerScreen(
        topBar: const LedgerTopBar(title: Text('Today')),
        body: body,
      ),
      'the app with its navigation': (body) => LedgerAppShell(
        brand: const Text('Plan'),
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          LedgerAppShell.branches(
            brand: const Text('Plan'),
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
