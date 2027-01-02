// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<OneDestination> places(List<String> labels) => [
    for (final label in labels)
      OneDestination(icon: const OneIcon(OneIcons.home), label: label),
  ];

  testPageKeepsState(
    app: (home) => OneApp(home: home),
    pages: {
      'a page': (body) => OneScreen(
        appBar: const OneSliverAppBar(title: Text('Today')),
        slivers: [SliverToBoxAdapter(child: body)],
      ),
      'the app with its navigation': (body) => OneScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          OneScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
