// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<HologramDestination> places(List<String> labels) => [
    for (final label in labels)
      HologramDestination(icon: const Icon(LucideIcons.house), label: label),
  ];

  testPageKeepsState(
    app: (home) => HologramApp(home: home),
    pages: {
      'the app with its navigation': (body) => HologramScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          HologramScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
