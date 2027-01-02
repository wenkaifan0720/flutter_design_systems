// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<ClayDestination> places(List<String> labels) => [
    for (final label in labels)
      ClayDestination(icon: const Icon(LucideIcons.house), label: Text(label)),
  ];

  testPageKeepsState(
    app: (home) => ClayApp(home: home),
    pages: {
      'a page': (body) => ClayScreen(
        topBar: const ClayTopBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => ClayScreen(
        topBar: const ClayTopBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => ClayScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          ClayScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
