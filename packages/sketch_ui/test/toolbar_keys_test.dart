import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => SketchApp(home: home),
  toolbar: (children) => SketchToolbar(children: children),
  button: (label, onPressed) =>
      SketchButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const SketchSearchField(hintText: 'Search'),
    'a slider': SketchSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': SketchSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        SketchSegment(value: 1, label: 'Day'),
        SketchSegment(value: 2, label: 'Week'),
      ],
      selected: const {1},
      onSelectionChanged: (_) {},
    ),
  },
);
