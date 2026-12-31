import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => ExpressiveApp(home: home),
  toolbar: (children) => ExpressiveFloatingToolbar(children: children),
  button: (label, onPressed) =>
      ExpressiveFilledButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const ExpressiveSearchField(hintText: 'Search'),
    'a slider': ExpressiveSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': ExpressiveSegmentedButton<int>(
      segments: const [
        ExpressiveButtonSegment(1, Text('Day')),
        ExpressiveButtonSegment(2, Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
