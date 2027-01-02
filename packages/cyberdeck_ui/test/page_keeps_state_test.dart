// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<CyberdeckDestination> places(List<String> labels) => [
    for (final label in labels)
      CyberdeckDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  testPageKeepsState(
    app: (home) => CyberdeckApp(home: home),
    pages: {
      'a page': (body) => CyberdeckScreen(
        topBar: const CyberdeckAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => CyberdeckScreen(
        topBar: const CyberdeckAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => CyberdeckScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          CyberdeckScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
