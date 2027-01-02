// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  testPageKeepsState(
    app: (home) => NeumorphicApp(home: home),
    pages: {
      'a page': (body) => NeumorphicScaffold(
        topBar: const NeumorphicAppBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => NeumorphicScaffold(
        topBar: const NeumorphicAppBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with a navigator for each destination': (body) =>
          NeumorphicAppShell(
            destinations: [
              for (final label in ['Today', 'Notes'])
                NeumorphicDestination(
                  label: Text(label),
                  icon: const Icon(NeumorphicGlyphs.house),
                ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
