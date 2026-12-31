// The keys and the tabs of the navigation, alone and in the scaffold.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/navigation_keys.dart';

void main() {
  List<AntTabBarItem> places(List<String> labels) => [
    for (final label in labels)
      AntTabBarItem(icon: const AntIcon(AntIcons.homeOutlined), label: label),
  ];
  Widget alone(Widget navigation, {bool bar = false}) => AntApp(
    home: Align(
      alignment: Alignment.topLeft,
      child: bar
          ? SizedBox(width: 420, child: navigation)
          : SizedBox(height: 600, child: navigation),
    ),
  );

  testNavigationKeys(
    'the bar',
    axis: Axis.horizontal,
    app: (labels, selected, onSelected) => alone(
      AntTabBar(
        items: places(labels),
        selectedIndex: selected,
        onChanged: onSelected,
      ),
      bar: true,
    ),
  );
  testNavigationKeys(
    'the bar of the layout',
    axis: Axis.horizontal,
    size: const Size(420, 800),
    app: (labels, selected, onSelected) => AntApp(
      home: AntLayout.branches(
        items: places(labels),
        selectedIndex: selected,
        onChanged: onSelected,
        branches: [for (final _ in labels) (_) => const SizedBox()],
      ),
    ),
  );
}
