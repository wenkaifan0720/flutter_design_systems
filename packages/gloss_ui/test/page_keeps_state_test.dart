// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<GlossDestination> places(List<String> labels) => [
    for (final label in labels)
      GlossDestination(icon: const Icon(LucideIcons.house), label: Text(label)),
  ];

  testPageKeepsState(
    app: (home) => GlossApp(home: home),
    pages: {
      'a page': (body) => GlossScreen(
        topBar: const GlossTopBar(title: Text('Today')),
        body: body,
      ),
      'a page that does not scroll': (body) => GlossScreen(
        topBar: const GlossTopBar(title: Text('Today')),
        scroll: false,
        body: body,
      ),
      'the app with its navigation': (body) => GlossAppShell.router(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
      'the app with a navigator for each destination': (body) => GlossAppShell(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        branches: [(_) => body, (_) => const SizedBox()],
      ),
    },
  );
}
