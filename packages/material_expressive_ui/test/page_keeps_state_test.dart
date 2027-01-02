// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<ExpressiveNavItem> places(List<String> labels) => [
    for (final label in labels)
      ExpressiveNavItem(const Icon(ExpressiveSymbols.home), Text(label)),
  ];

  testPageKeepsState(
    app: (home) => ExpressiveApp(home: home),
    pages: {
      'a page': (body) => ExpressiveScaffold(
        topBar: const ExpressiveAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => ExpressiveScaffold(
        topBar: const ExpressiveAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => ExpressiveAppShell(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          ExpressiveAppShell.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
