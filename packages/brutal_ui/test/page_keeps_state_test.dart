// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<BrutalDestination> places(List<String> labels) => [
    for (final label in labels)
      BrutalDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  testPageKeepsState(
    app: (home) => BrutalApp(home: home),
    pages: {
      'a page': (body) => BrutalScreen(
        topBar: const BrutalAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => BrutalScreen(
        topBar: const BrutalAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => BrutalAppShell(
        brand: const Text('Planner'),
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        child: body,
      ),
      'the app with a navigator for each destination': (body) =>
          BrutalAppShell.branches(
            brand: const Text('Planner'),
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
