import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => OneApp(home: home),
  toolbar: (children) => OneToolbar(children: children),
  button: (label, onPressed) =>
      OneButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const OneSearchField(hintText: 'Search'),
    'a slider': OneSlider(value: 0.5, semanticLabel: 'Size', onChanged: (_) {}),
    'segments': OneSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        OneSegment(value: 1, label: 'Day'),
        OneSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
