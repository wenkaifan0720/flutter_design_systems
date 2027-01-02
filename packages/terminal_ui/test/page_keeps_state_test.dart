// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<TermNavigationDestination> places(List<String> labels) => [
    for (final label in labels)
      TermNavigationDestination(label: Text(label), glyph: const Text('~')),
  ];

  testPageKeepsState(
    app: (home) => TermApp(home: home),
    pages: {
      'a page': (body) => TermScreen(title: const Text('Today'), body: body),
      'the app with its navigation': (body) => TermScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          TermScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
