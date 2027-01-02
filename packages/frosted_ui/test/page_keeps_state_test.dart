// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<FrostedNavItem> places(List<String> labels) => [
    for (final label in labels)
      FrostedNavItem(const Icon(FrostedGlyphs.house), Text(label)),
  ];

  testPageKeepsState(
    app: (home) => FrostedApp(home: home),
    pages: {
      'a page': (body) => FrostedScaffold(
        topBar: const FrostedAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => FrostedScaffold(
        topBar: const FrostedAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          FrostedAppShell(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
