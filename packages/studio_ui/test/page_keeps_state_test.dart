// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<StudioDestination> places(List<String> labels) => [
    for (final label in labels)
      StudioDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  testPageKeepsState(
    app: (home) => StudioApp(home: home),
    pages: {
      'a page': (body) => StudioScreen(
        topBar: const StudioAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => StudioScreen(
        topBar: const StudioAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => StudioAppShell(
        brand: const Text('Planner'),
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onSelected: (_) {},
        child: body,
      ),
      'the app with a navigator for each destination': (body) =>
          StudioAppShell.branches(
            brand: const Text('Planner'),
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
