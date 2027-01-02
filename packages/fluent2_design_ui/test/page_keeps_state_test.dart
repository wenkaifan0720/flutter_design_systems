// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<Fluent2NavItem> places(List<String> labels) => [
    for (final label in labels)
      Fluent2NavItem(const Icon(Fluent2Icons.home), label),
  ];

  testPageKeepsState(
    app: (home) => Fluent2App(home: home),
    pages: {
      'a page': (body) => Fluent2Scaffold(
        topBar: const Fluent2AppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => Fluent2Scaffold(
        topBar: const Fluent2AppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => Fluent2AppShell(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          Fluent2AppShell.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
