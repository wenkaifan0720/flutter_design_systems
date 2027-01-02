// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<LacquerDestination> places(List<String> labels) => [
    for (final label in labels)
      LacquerDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  testPageKeepsState(
    app: (home) => LacquerApp(home: home),
    pages: {
      'a page': (body) => LacquerScreen(
        topBar: const LacquerAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => LacquerScreen(
        topBar: const LacquerAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => LacquerScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          LacquerScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
