// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<ComicNavItem> places(List<String> labels) => [
    for (final label in labels)
      ComicNavItem(
        label: label,
        short: label,
        icon: const Icon(ComicGlyphs.house),
      ),
  ];

  testPageKeepsState(
    app: (home) => ComicApp(home: home),
    pages: {
      'a page': (body) => ComicScaffold(
        topBar: const ComicAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => ComicScaffold(
        topBar: const ComicAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => ComicAppShell(
        brand: 'Planner',
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          ComicAppShell.branches(
            brand: 'Planner',
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
