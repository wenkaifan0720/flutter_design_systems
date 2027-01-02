// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<MinimalNavItem> places(List<String> labels) => [
    for (final label in labels)
      MinimalNavItem(const Icon(LucideIcons.house), label),
  ];

  testPageKeepsState(
    app: (home) => MinimalApp(home: home),
    pages: {
      'a page': (body) => MinimalScaffold(
        topBar: const MinimalAppBar(title: 'Today'),
        body: body,
      ),
      'a page that does not scroll': (body) => MinimalScaffold(
        topBar: const MinimalAppBar(title: 'Today'),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => MinimalAppShell(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          MinimalAppShell.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
