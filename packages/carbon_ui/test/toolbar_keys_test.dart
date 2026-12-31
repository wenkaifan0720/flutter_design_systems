import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => CarbonApp(home: home),
  toolbar: (children) => CarbonToolbar(children: children),
  button: (label, onPressed) =>
      CarbonButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const CarbonSearchField(hintText: 'Search'),
    'a slider': CarbonSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': CarbonSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        CarbonSegment(value: 1, label: 'Day'),
        CarbonSegment(value: 2, label: 'Week'),
      ],
      selected: const {1},
      onSelectionChanged: (_) {},
    ),
  },
);
