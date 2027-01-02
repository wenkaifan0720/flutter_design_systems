// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<NothingDestination> places(List<String> labels) => [
    for (final label in labels)
      NothingDestination(
        icon: const NothingIcon(NothingIcons.home),
        label: label,
      ),
  ];

  testPageKeepsState(
    app: (home) => NothingApp(home: home),
    pages: {
      'the app with its navigation': (body) => NothingScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          NothingScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
