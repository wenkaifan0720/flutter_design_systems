// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<RetroDesktopNavItem> places(List<String> labels) => [
    for (final label in labels)
      RetroDesktopNavItem(
        label: label,
        short: label,
        icon: const Icon(RetroDesktopGlyphs.folder),
      ),
  ];

  testPageKeepsState(
    app: (home) => RetroDesktopApp(home: home),
    pages: {
      'a page': (body) => RetroDesktopScaffold(
        appBar: const RetroDesktopAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => RetroDesktopScaffold(
        appBar: const RetroDesktopAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => RetroDesktopAppShell(
        brand: 'Planner',
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          RetroDesktopAppShell.branches(
            brand: 'Planner',
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
