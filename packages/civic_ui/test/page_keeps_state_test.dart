// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<CivicNavigationDestination> places(List<String> labels) => [
    for (final label in labels)
      CivicNavigationDestination(
        icon: const Icon(LucideIcons.house),
        label: label,
      ),
  ];

  testPageKeepsState(
    app: (home) => CivicApp(home: home),
    pages: {
      'a page': (body) => CivicScaffold(
        topBar: const CivicTopBar(title: Text('Today')),
        body: body,
      ),
      'the app with its navigation': (body) => CivicAppShell(
        brand: 'Planner',
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        child: body,
      ),
      'the app with a navigator for each destination': (body) =>
          CivicAppShell.branches(
            brand: 'Planner',
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
