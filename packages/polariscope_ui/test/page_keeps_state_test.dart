// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<PolariscopeDestination> places(List<String> labels) => [
    for (final label in labels)
      PolariscopeDestination(
        icon: const PolariscopeIcon(PolariscopeIcons.home),
        label: label,
      ),
  ];

  testPageKeepsState(
    app: (home) => PolariscopeApp(home: home),
    pages: {
      'the app with its navigation': (body) => PolariscopeScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          PolariscopeScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
