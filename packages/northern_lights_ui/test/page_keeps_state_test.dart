// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<AuroraDestination> places(List<String> labels) => [
    for (final label in labels)
      AuroraDestination(icon: const AuroraIcon(AuroraIcons.home), label: label),
  ];

  testPageKeepsState(
    app: (home) => AuroraApp(home: home),
    pages: {
      'the app with its navigation': (body) => AuroraScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          AuroraScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
