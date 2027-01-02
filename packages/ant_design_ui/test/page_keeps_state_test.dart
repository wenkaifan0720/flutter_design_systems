// A page keeps what is in it when its window gets wider or narrower, as when a
// tablet is turned.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  List<AntTabBarItem> places(List<String> labels) => [
    for (final label in labels)
      AntTabBarItem(icon: const AntIcon(AntIcons.homeOutlined), label: label),
  ];

  testPageKeepsState(
    app: (home) => AntApp(home: home),
    pages: {
      'a layout with a bar': (body) => AntLayout(
        navBar: const AntNavBar(title: Text('Today')),
        child: body,
      ),
      'the app with a navigator for each destination': (body) =>
          AntLayout.branches(
            items: places(['Today', 'Notes']),
            selectedIndex: 0,
            onChanged: (_) {},
            branches: [(_) => body, (_) => const SizedBox()],
          ),
    },
  );
}
