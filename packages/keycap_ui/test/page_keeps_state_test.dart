// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<KeycapDestination> places(List<String> labels) => [
    for (final label in labels)
      KeycapDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  testPageKeepsState(
    app: (home) => KeycapApp(home: home),
    pages: {
      'a page': (body) => KeycapScreen(
        topBar: const KeycapAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => KeycapScreen(
        topBar: const KeycapAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => KeycapScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          KeycapScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
