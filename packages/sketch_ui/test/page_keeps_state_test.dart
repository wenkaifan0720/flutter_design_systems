// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<SketchDestination> places(List<String> labels) => [
    for (final label in labels)
      SketchDestination(
        icon: const SketchIcon(SketchIcons.house),
        label: label,
      ),
  ];

  testPageKeepsState(
    app: (home) => SketchApp(home: home),
    pages: {
      'a page': (body) => SketchScreen(
        topBar: const SketchAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => SketchScreen(
        topBar: const SketchAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => SketchScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          SketchScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
