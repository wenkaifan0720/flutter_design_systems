// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<ApplianceDestination> places(List<String> labels) => [
    for (final label in labels)
      ApplianceDestination(
        icon: const Icon(LucideIcons.house),
        label: Text(label),
      ),
  ];

  testPageKeepsState(
    app: (home) => ApplianceApp(home: home),
    pages: {
      'a page': (body) => ApplianceScreen(
        topBar: const ApplianceAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => ApplianceScreen(
        topBar: const ApplianceAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => ApplianceScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          ApplianceScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
