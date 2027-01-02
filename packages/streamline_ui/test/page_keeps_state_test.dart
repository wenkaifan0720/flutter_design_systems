// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<StreamlineDestination> places(List<String> labels) => [
    for (final label in labels)
      StreamlineDestination(
        icon: const StreamlineIcon(StreamlineIcons.home),
        label: label,
      ),
  ];

  testPageKeepsState(
    app: (home) => StreamlineApp(home: home),
    pages: {
      'the app with its navigation': (body) => StreamlineScaffold(
        destinations: places(['Today', 'Notes']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: body,
      ),
    },
  );
}
