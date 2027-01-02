// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<PixelDestination> places(List<String> labels) => [
    for (final label in labels)
      PixelDestination(icon: const PixelIcon(PixelIcons.home), label: label),
  ];

  testPageKeepsState(
    app: (home) => PixelApp(home: home),
    pages: {
      'the app with its navigation': (body) => PixelScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          PixelScaffold.branches(
            destinations: places(['Today', 'Notes']),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
