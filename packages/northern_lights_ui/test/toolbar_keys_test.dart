import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => AuroraApp(home: home),
  toolbar: (children) => AuroraToolbar(children: children),
  button: (label, onPressed) =>
      AuroraButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const AuroraSearchField(hintText: 'Search'),
    'a slider': AuroraSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': AuroraSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        AuroraSegment(value: 1, label: 'Day'),
        AuroraSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
