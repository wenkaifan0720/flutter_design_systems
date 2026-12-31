import 'package:ui_core_test/toolbar_keys.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() => testToolbarKeys(
  app: (home) => WeApp(home: home),
  toolbar: (children) => WeToolbar(children: children),
  button: (label, onPressed) =>
      WeButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const WeSearchField(hintText: 'Search'),
    'a slider': WeSlider(value: 0.5, semanticLabel: 'Size', onChanged: (_) {}),
    'segments': WeSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        WeSegment(value: 1, label: 'Day'),
        WeSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
