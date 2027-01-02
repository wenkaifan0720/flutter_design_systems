// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<CarbonDestination> places(List<String> labels) => [
    for (final label in labels)
      CarbonDestination(icon: const Icon(CarbonIcons.home), label: label),
  ];

  testPageKeepsState(
    app: (home) => CarbonApp(home: home),
    pages: {
      'a page': (body) => CarbonScreen(
        topBar: const CarbonAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => CarbonScreen(
        topBar: const CarbonAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => CarbonScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          CarbonScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
