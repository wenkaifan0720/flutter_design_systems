// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<WeDestination> places(List<String> labels) => [
    for (final label in labels)
      WeDestination(icon: const WeIcon(WeIcons.home), label: label),
  ];

  testPageKeepsState(
    app: (home) => WeApp(home: home),
    pages: {
      'the app with its navigation': (body) => WeScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          WeScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
